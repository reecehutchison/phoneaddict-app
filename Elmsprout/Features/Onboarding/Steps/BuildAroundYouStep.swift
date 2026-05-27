//
//  BuildAroundYouStep.swift
//  Elmsprout
//

import SwiftUI

struct BuildAroundYouStep: View {
    let model: OnboardingFlowModel

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            Spacer()

            Text("🛠️")
                .font(.system(size: 100))
                .padding(.bottom, 24)

            Text("Let's build the app around you.")
                .font(.elmTitle)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            Text("A few quick questions so your plan actually fits your habits.")
                .font(.elmBody)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 12)
                .padding(.horizontal, 32)

            Spacer()
            Spacer()

            OnboardingPrimaryButton(title: "Continue") {
                model.next()
            }
        }
    }
}

#Preview {
    BuildAroundYouStep(model: OnboardingFlowModel())
}
