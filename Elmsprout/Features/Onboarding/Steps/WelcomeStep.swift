//
//  WelcomeStep.swift
//  Elmsprout
//

import SwiftUI

struct WelcomeStep: View {
    let model: OnboardingFlowModel
    @State private var showingSignInPlaceholder = false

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

                Button {
                    showingSignInPlaceholder = true
                } label: {
                    HStack(spacing: 4) {
                        Text("Already have an account?")
                            .foregroundStyle(.secondary)
                        Text("Sign in")
                            .foregroundStyle(Color.accentColor)
                            .fontWeight(.semibold)
                    }
                    .font(.elmCaption)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .alert("Sign in coming soon", isPresented: $showingSignInPlaceholder) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Account sign-in will be wired up once Apple Developer Program activates. For now, continue with onboarding.")
        }
    }
}

#Preview {
    WelcomeStep(model: OnboardingFlowModel())
}
