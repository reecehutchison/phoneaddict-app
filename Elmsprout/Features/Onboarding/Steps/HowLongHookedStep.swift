//
//  HowLongHookedStep.swift
//  Elmsprout
//

import SwiftUI

struct HowLongHookedStep: View {
    let model: OnboardingFlowModel

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("How long have you been hooked?")
                    .font(.elmSubtitle)
                    .multilineTextAlignment(.center)
                Text("No judgment — most people lose track.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 24)
            .padding(.horizontal, 24)

            VStack(spacing: 12) {
                ForEach(HookedDuration.allCases) { option in
                    OnboardingChoiceCard(
                        emoji: "⏰",
                        title: option.label,
                        isSelected: model.answers.howLongHooked == option
                    ) {
                        model.answers.howLongHooked = option
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)

            Spacer()

            OnboardingPrimaryButton(
                title: "Continue",
                isEnabled: model.answers.howLongHooked != nil,
                hint: "Pick one to continue."
            ) {
                model.next()
            }
        }
    }
}

#Preview {
    HowLongHookedStep(model: OnboardingFlowModel())
}
