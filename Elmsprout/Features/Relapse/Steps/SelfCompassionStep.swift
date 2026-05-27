//
//  SelfCompassionStep.swift
//  Elmsprout
//
//  3-prompt self-compassion break (Neff/Germer pattern) before the streak resets.
//  Witkiewitz (2014) RCT: catastrophizing on relapse predicts full collapse.
//  This step interrupts the "screw it, I already lost, might as well binge" spiral.
//
//  Each tap acknowledges one of: mindfulness → common humanity → kindness.
//  Then continue to confirm.
//

import SwiftUI

struct SelfCompassionStep: View {
    let model: RelapseFlowModel

    private struct Prompt {
        let emoji: String
        let line: String
    }

    private let prompts: [Prompt] = [
        Prompt(emoji: "🫧", line: "This is hard."),
        Prompt(emoji: "🫂", line: "Lots of people struggle here."),
        Prompt(emoji: "💚", line: "Be kind to yourself.")
    ]

    @State private var stepIndex: Int = 0
    @State private var fadeIn: Bool = false

    private var current: Prompt { prompts[stepIndex] }
    private var isLast: Bool { stepIndex == prompts.count - 1 }

    var body: some View {
        VStack(spacing: 20) {
            StepNavBar(kind: .back) { model.currentStep = .reflection }

            Spacer()

            Text(current.emoji)
                .font(.system(size: 80))
                .id("emoji-\(stepIndex)")
                .transition(.scale.combined(with: .opacity))

            Text(current.line)
                .font(.elmTitle)
                .multilineTextAlignment(.center)
                .id("line-\(stepIndex)")
                .transition(.opacity)
                .padding(.horizontal, 32)
                .padding(.top, 8)

            Text("\(stepIndex + 1) of \(prompts.count)")
                .font(.elmCaption)
                .foregroundStyle(.secondary)
                .padding(.top, 8)

            Spacer()

            Button {
                if isLast {
                    model.currentStep = .confirm
                } else {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        stepIndex += 1
                    }
                }
            } label: {
                Text("Continue")
                    .font(.elmButton)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
            .sensoryFeedback(.selection, trigger: stepIndex)
        }
    }
}

#Preview {
    SelfCompassionStep(model: RelapseFlowModel())
}
