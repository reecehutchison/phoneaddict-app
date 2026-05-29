//
//  WelcomeStep.swift
//  Elmsprout
//

import SwiftUI

struct WelcomeStep: View {
    let model: OnboardingFlowModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("🌱")
                .font(.system(size: 140))
                .accessibilityHidden(true)

            Text("Elmsprout")
                .font(.elmTitle)
                .padding(.top, 16)

            Text("Quit short-form video.\nGrow your plant.")
                .font(.elmSubtitle)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.top, 8)
                .padding(.horizontal, 32)

            Spacer()

            VStack(spacing: 12) {
                Button {
                    model.next()
                } label: {
                    Text("Get started")
                        .font(.elmButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }
}

#Preview {
    WelcomeStep(model: OnboardingFlowModel())
}
