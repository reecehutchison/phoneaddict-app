//
//  CalculatingStep.swift
//  Elmsprout
//
//  The 12-second "calculating your plan" loader.
//  Rotating bullets are pulled from the user's own inputs so it feels personal.
//

import SwiftUI

struct CalculatingStep: View {
    let model: OnboardingFlowModel
    @State private var progress: Double = 0
    @State private var bulletIndex: Int = 0
    @State private var advanced = false
    @State private var completed: Bool = false

    private let duration: Double = 12

    /// Quartile of progress (0–4). Used as a haptic trigger so impacts fire only at
    /// 25/50/75/100% boundaries, not on every tick. Float comparison on Double has
    /// rounding noise; bucketing into an Int gives a clean discrete signal.
    private var progressMilestone: Int { Int(progress * 4) }

    private var bullets: [String] {
        var out: [String] = []
        let hrs = Double(model.answers.scrollMinutesPerDay) / 60
        let hrsStr = String(format: "%.1f", hrs)
        out.append("Analyzing your \(hrsStr) hrs/day…")
        if let primary = model.answers.platforms.first {
            out.append("Modeling \(primary.label) habit loops…")
        }
        if let top = model.answers.motivations.first {
            out.append("Mapping triggers: \(top.label.lowercased())…")
        }
        out.append("Estimating dopamine recovery curve…")
        out.append("Building your tree growth timeline…")
        out.append("Tuning panic-button tools to your patterns…")
        out.append("Finalizing your plan…")
        return out
    }

    var body: some View {
        VStack(spacing: 0) {
            // No back button on this screen — flow is automated.
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: {},
                showBack: false
            )

            Spacer()

            Text("🧪")
                .font(.system(size: 90))
                .padding(.bottom, 24)
                .symbolEffect(.pulse)

            Text("Building your plan")
                .font(.elmTitle)
                .multilineTextAlignment(.center)

            Text("Just a moment.")
                .font(.elmBody)
                .foregroundStyle(.secondary)
                .padding(.top, 6)

            // Animated progress ring
            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.08), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.brandSprout, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.1), value: progress)
                Text("\(Int(progress * 100))%")
                    .font(.elmCardTitle)
                    .contentTransition(.numericText())
            }
            .frame(width: 140, height: 140)
            .padding(.top, 32)

            // Rotating bullet
            Text(bullets[bulletIndex % bullets.count])
                .font(.elmBody)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, 32)
                .padding(.top, 28)
                .id(bulletIndex) // forces transition on change
                .transition(.opacity)
                .animation(.easeInOut(duration: 0.3), value: bulletIndex)

            Spacer()
            Spacer()
        }
        .task {
            await runLoader()
        }
        // Haptic moments — make the 12-second wait feel intentional under the thumb:
        //  • light selection on each bullet rotation (~7 ticks total)
        //  • light impact at 25/50/75/100% progress milestones
        //  • success haptic the moment progress hits 100% (the payoff before auto-advance)
        .sensoryFeedback(.selection, trigger: bulletIndex)
        .sensoryFeedback(.impact(weight: .light), trigger: progressMilestone)
        .sensoryFeedback(.success, trigger: completed)
    }

    private func runLoader() async {
        let bulletInterval: Double = duration / Double(bullets.count)
        let progressTicks = 100
        let progressInterval = duration / Double(progressTicks)

        // Run two concurrent tasks: progress ticker + bullet rotator.
        async let _ = rotateBullets(interval: bulletInterval)
        async let _ = tickProgress(steps: progressTicks, interval: progressInterval)

        try? await Task.sleep(for: .seconds(duration))
        await MainActor.run {
            if !advanced {
                advanced = true
                completed = true   // fires the success haptic
                model.next()
            }
        }
    }

    private func tickProgress(steps: Int, interval: Double) async {
        for i in 1...steps {
            try? await Task.sleep(for: .seconds(interval))
            await MainActor.run {
                progress = Double(i) / Double(steps)
            }
        }
    }

    private func rotateBullets(interval: Double) async {
        for _ in 0..<bullets.count {
            try? await Task.sleep(for: .seconds(interval))
            await MainActor.run {
                bulletIndex += 1
            }
        }
    }
}

#Preview {
    CalculatingStep(model: OnboardingFlowModel())
}
