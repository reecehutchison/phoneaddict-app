//
//  BreathingStep.swift
//  Elmsprout
//

import SwiftUI

struct BreathingStep: View {
    let model: PanicFlowModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var scale: CGFloat = 0.6
    @State private var instruction: String = "Get ready…"
    @State private var rep: Int = 0
    @State private var showSkip: Bool = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Text("Breathe with us")
                .font(.elmSubtitle)
                .accessibilityAddTraits(.isHeader)

            Circle()
                .fill(Color.accentColor.opacity(0.15))
                .frame(width: 240, height: 240)
                .scaleEffect(reduceMotion ? 1 : scale)
                .overlay {
                    Text(instruction)
                        .font(.elmBodyEmphasis)
                }
                .accessibilityLabel("Breathing guide. Current instruction: \(instruction)")

            Text("Breath \(min(rep + 1, 6)) of 6")
                .font(.elmCaption)
                .foregroundStyle(.secondary)

            Spacer()

            Group {
                if showSkip {
                    Button("Skip") {
                        model.currentStep = .halt
                    }
                    .font(.elmBodyEmphasis)
                    .foregroundStyle(.secondary)
                } else {
                    Color.clear.frame(height: 24)
                }
            }
            .padding(.bottom, 40)
        }
        .task {
            await runBreathingCycle()
        }
    }

    private func runBreathingCycle() async {
        do {
            try await Task.sleep(for: .seconds(1))

            for r in 0..<6 {
                rep = r
                if r == 1 {
                    withAnimation { showSkip = true }
                }

                instruction = "Breathe in"
                withAnimation(.easeInOut(duration: 5)) { scale = 1.0 }
                try await Task.sleep(for: .seconds(5))

                instruction = "Breathe out"
                withAnimation(.easeInOut(duration: 5)) { scale = 0.6 }
                try await Task.sleep(for: .seconds(5))
            }

            instruction = "Nice."
            try await Task.sleep(for: .seconds(1))
            model.currentStep = .halt
        } catch {
            // task cancelled — view is gone
        }
    }
}

#Preview {
    BreathingStep(model: PanicFlowModel())
}
