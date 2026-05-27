//
//  ChooseGoalStep.swift
//  Elmsprout
//

import SwiftUI

struct ChooseGoalStep: View {
    let model: OnboardingFlowModel

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("What's your goal?")
                    .font(.elmSubtitle)
                Text("You can change this later.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 24)

            VStack(spacing: 12) {
                ForEach(Goal.allCases) { option in
                    OnboardingChoiceCard(
                        emoji: option.emoji,
                        title: option.label,
                        subtitle: option.subtitle,
                        isSelected: model.answers.goal == option
                    ) {
                        model.answers.goal = option
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)

            Spacer()

            OnboardingPrimaryButton(
                title: "Continue",
                isEnabled: model.answers.goal != nil,
                hint: "Pick one to continue."
            ) {
                model.next()
            }
        }
    }
}

#Preview {
    ChooseGoalStep(model: OnboardingFlowModel())
}
