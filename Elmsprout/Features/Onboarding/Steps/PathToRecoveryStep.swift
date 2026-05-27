//
//  PathToRecoveryStep.swift
//  Elmsprout
//
//  The pivot: from problem to solution.
//

import SwiftUI

struct PathToRecoveryStep: View {
    let model: OnboardingFlowModel

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            Spacer()

            Text("🌱")
                .font(.system(size: 140))
                .padding(.bottom, 12)

            Text("Recovery is possible.")
                .font(.elmTitle)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            Text("Welcome to Elmsprout.")
                .font(.elmSubtitle)
                .foregroundStyle(.secondary)
                .padding(.top, 12)

            Text("Conquer yourself. Level up your life.")
                .font(.elmQuote)
                .italic()
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 18)

            Spacer()
            Spacer()

            OnboardingPrimaryButton(title: "Show me the path") {
                model.next()
            }
        }
    }
}

#Preview {
    PathToRecoveryStep(model: OnboardingFlowModel())
}
