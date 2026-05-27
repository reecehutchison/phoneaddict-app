//
//  OnboardingHeader.swift
//  Elmsprout
//
//  Top bar combining back button + progress indicator.
//  Drop into a step's VStack as the first child.
//

import SwiftUI

struct OnboardingHeader: View {
    let progressIndex: Int?
    let total: Int
    let onBack: () -> Void
    var showBack: Bool = true

    var body: some View {
        HStack(spacing: 12) {
            if showBack {
                StepNavButton(kind: .back, action: onBack)
            } else {
                // Keep spacing consistent on the welcome step
                Color.clear.frame(width: 36, height: 36)
            }

            if let progressIndex {
                OnboardingProgressBar(currentIndex: progressIndex, total: total)
            } else {
                Color.clear.frame(height: 6)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }
}

#Preview {
    OnboardingHeader(
        progressIndex: 5,
        total: OnboardingFlowModel.Step.visibleStepCount,
        onBack: {}
    )
}
