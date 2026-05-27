//
//  RatingPromptStep.swift
//  Elmsprout
//
//  Mid-flow App Store rating prompt — fired right after the pledge while
//  emotional commitment is peaking. Apple's SKStoreReviewController throttles
//  this internally; we just request and continue regardless.
//

import SwiftUI
import StoreKit

struct RatingPromptStep: View {
    let model: OnboardingFlowModel
    @Environment(\.requestReview) private var requestReview
    @State private var requested = false

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            Spacer()

            Text("⭐️")
                .font(.system(size: 90))
                .padding(.bottom, 12)

            Text("Help others find Elmsprout")
                .font(.elmTitle)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            Text("If this app could help a friend, a quick rating goes a long way.")
                .font(.elmBody)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 12)

            HStack(spacing: 6) {
                ForEach(0..<5) { _ in
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                        .font(.system(size: 28))
                }
            }
            .padding(.top, 24)

            Spacer()
            Spacer()

            VStack(spacing: 10) {
                Button {
                    if !requested {
                        requested = true
                        requestReview()
                    }
                    // Continue regardless of whether the system prompt actually showed.
                    // Apple throttles this — we don't gate the flow on it.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        model.next()
                    }
                } label: {
                    Text("Rate Elmsprout")
                        .font(.elmButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Button {
                    model.next()
                } label: {
                    Text("Maybe later")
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
    RatingPromptStep(model: OnboardingFlowModel())
}
