//
//  WhyScrollStep.swift
//  Elmsprout
//

import SwiftUI

struct WhyScrollStep: View {
    let model: OnboardingFlowModel

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("Why do you reach for it?")
                    .font(.elmSubtitle)
                    .multilineTextAlignment(.center)
                Text("Pick all that ring true.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 24)
            .padding(.horizontal, 24)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(Motivation.allCases) { option in
                        OnboardingChoiceCard(
                            emoji: option.emoji,
                            title: option.label,
                            isSelected: model.answers.motivations.contains(option)
                        ) {
                            if model.answers.motivations.contains(option) {
                                model.answers.motivations.remove(option)
                            } else {
                                model.answers.motivations.insert(option)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 12)
            }
            .scrollIndicators(.visible)

            OnboardingPrimaryButton(
                title: "Continue",
                isEnabled: !model.answers.motivations.isEmpty,
                hint: "Pick at least one."
            ) {
                model.next()
            }
        }
    }
}

#Preview {
    WhyScrollStep(model: OnboardingFlowModel())
}
