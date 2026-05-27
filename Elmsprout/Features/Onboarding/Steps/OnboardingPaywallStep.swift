//
//  OnboardingPaywallStep.swift
//  Elmsprout
//
//  Temporary placeholder until the real RevenueCat-backed paywall is wired in.
//  The two CTAs both call onComplete() so we can walk the full flow end-to-end.
//

import SwiftUI

struct OnboardingPaywallStep: View {
    let onComplete: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("💳")
                .font(.system(size: 90))
                .padding(.bottom, 12)

            Text("Paywall placeholder")
                .font(.elmTitle)
                .multilineTextAlignment(.center)

            Text("The real RevenueCat paywall lands here.\nFor now, continue to the app.")
                .font(.elmBody)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 12)

            Spacer()

            VStack(spacing: 10) {
                Button {
                    onComplete()
                } label: {
                    Text("Start free trial — $79.99/yr")
                        .font(.elmButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Button {
                    onComplete()
                } label: {
                    Text("Continue without subscribing (dev)")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }
}

#Preview {
    OnboardingPaywallStep(onComplete: {})
}
