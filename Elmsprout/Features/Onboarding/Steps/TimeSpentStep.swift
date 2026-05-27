//
//  TimeSpentStep.swift
//  Elmsprout
//

import SwiftUI

struct TimeSpentStep: View {
    let model: OnboardingFlowModel
    @State private var minutes: Double = 120

    private var displayString: String {
        let h = Int(minutes) / 60
        let m = Int(minutes) % 60
        if h == 0 { return "\(m) min/day" }
        if m == 0 { return "\(h) hr/day" }
        return "\(h)h \(m)m/day"
    }

    private var copy: String {
        switch minutes {
        case ..<60: "Light — but it still adds up."
        case 60..<150: "Around the national average."
        case 150..<240: "Above average. Worth a closer look."
        case 240..<360: "Heavy. This is eating real hours."
        default: "Severe. We need to talk."
        }
    }

    /// Discrete severity bucket used as a haptic trigger so a tick fires only when
    /// the user crosses a category boundary, not continuously while dragging.
    private var severityBucket: Int {
        switch minutes {
        case ..<60: 0
        case 60..<150: 1
        case 150..<240: 2
        case 240..<360: 3
        default: 4
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("How much do you scroll each day?")
                    .font(.elmSubtitle)
                    .multilineTextAlignment(.center)
                Text("Best honest guess.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 24)
            .padding(.horizontal, 24)

            Spacer()

            Text("⏳")
                .font(.system(size: 70))

            Text(displayString)
                .font(.elmHero)
                .padding(.top, 8)
                .contentTransition(.numericText())
                .animation(.smooth(duration: 0.2), value: minutes)

            Text(copy)
                .font(.elmBody)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 4)
                .padding(.horizontal, 32)
                .animation(.easeInOut(duration: 0.2), value: copy)

            Spacer()

            Slider(value: $minutes, in: 0...480, step: 5)
                .tint(Color.brandSprout)
                .padding(.horizontal, 24)

            HStack {
                Text("0 min")
                Spacer()
                Text("8+ hrs")
            }
            .font(.elmCaption)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 24)
            .padding(.top, 4)
            .padding(.bottom, 24)

            OnboardingPrimaryButton(title: "Continue") {
                model.answers.scrollMinutesPerDay = Int(minutes)
                model.next()
            }
        }
        .onAppear {
            minutes = Double(model.answers.scrollMinutesPerDay)
        }
        .sensoryFeedback(.selection, trigger: severityBucket)
    }
}

#Preview {
    TimeSpentStep(model: OnboardingFlowModel())
}
