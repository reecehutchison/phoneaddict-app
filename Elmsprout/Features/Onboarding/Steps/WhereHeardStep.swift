//
//  WhereHeardStep.swift
//  Elmsprout
//

import SwiftUI

struct WhereHeardStep: View {
    let model: OnboardingFlowModel

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("Where did you hear about us?")
                    .font(.elmSubtitle)
                    .multilineTextAlignment(.center)
                Text("Helps us know what's working.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 24)
            .padding(.horizontal, 24)

            VStack(spacing: 12) {
                ForEach(WhereHeard.allCases) { option in
                    OnboardingChoiceCard(
                        emoji: option.emoji,
                        title: option.label,
                        isSelected: model.answers.whereHeard == option
                    ) {
                        model.answers.whereHeard = option
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)

            Spacer(minLength: 0)

            OnboardingPrimaryButton(
                title: "Continue",
                isEnabled: model.answers.whereHeard != nil,
                hint: "Pick one to continue."
            ) {
                model.next()
            }
        }
    }
}

#Preview {
    WhereHeardStep(model: OnboardingFlowModel())
}
