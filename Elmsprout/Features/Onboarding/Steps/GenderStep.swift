//
//  GenderStep.swift
//  Elmsprout
//

import SwiftUI

struct GenderStep: View {
    let model: OnboardingFlowModel

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("Tell us about you")
                    .font(.elmSubtitle)
                Text("This helps us tune the copy and visuals.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 24)

            VStack(spacing: 12) {
                ForEach(Gender.allCases) { option in
                    OnboardingChoiceCard(
                        emoji: option.emoji,
                        title: option.label,
                        isSelected: model.answers.gender == option
                    ) {
                        model.answers.gender = option
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)

            Spacer()

            OnboardingPrimaryButton(
                title: "Continue",
                isEnabled: model.answers.gender != nil,
                hint: "Pick one to continue."
            ) {
                model.next()
            }
        }
    }
}

#Preview {
    GenderStep(model: OnboardingFlowModel())
}
