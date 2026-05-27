//
//  OnboardingProgressBar.swift
//  Elmsprout
//

import SwiftUI

struct OnboardingProgressBar: View {
    /// 1-indexed position in the visible flow (e.g., step 5 of 22).
    let currentIndex: Int
    let total: Int

    private var progress: Double {
        guard total > 0 else { return 0 }
        return min(1, max(0, Double(currentIndex) / Double(total)))
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.primary.opacity(0.08))

                Capsule()
                    .fill(Color.brandSprout)
                    .frame(width: geo.size.width * progress)
                    .animation(.easeInOut(duration: 0.35), value: progress)
            }
        }
        .frame(height: 6)
        .accessibilityElement()
        .accessibilityLabel("Onboarding progress")
        .accessibilityValue("Step \(currentIndex) of \(total)")
    }
}

#Preview {
    OnboardingProgressBar(currentIndex: 7, total: 22)
        .padding()
}
