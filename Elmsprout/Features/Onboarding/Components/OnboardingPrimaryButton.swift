//
//  OnboardingPrimaryButton.swift
//  Elmsprout
//
//  The big bottom CTA used on nearly every onboarding screen.
//  Pass isEnabled = false to show the disabled visual and a "pick one" hint underneath.
//

import SwiftUI

struct OnboardingPrimaryButton: View {
    let title: String
    var isEnabled: Bool = true
    var hint: String? = nil
    let action: () -> Void

    @State private var shakeTrigger: Int = 0
    @State private var tapCount: Int = 0

    var body: some View {
        VStack(spacing: 8) {
            Button {
                if isEnabled {
                    tapCount += 1   // fires the success haptic via .sensoryFeedback below
                    action()
                } else {
                    shakeTrigger += 1
                }
            } label: {
                Text(title)
                    .font(.elmButton)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(isEnabled ? Color.accentColor : Color.gray.opacity(0.4))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .phaseAnimator([0, -8, 8, -6, 6, -3, 3, 0], trigger: shakeTrigger) { content, offset in
                content.offset(x: offset)
            } animation: { _ in
                .easeInOut(duration: 0.06)
            }

            if let hint, !isEnabled {
                Text(hint)
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
        }
        .sensoryFeedback(.warning, trigger: shakeTrigger)
        // Medium impact on every successful Continue tap — cascades across all 18
        // onboarding screens that use this button, giving the flow a tactile rhythm.
        .sensoryFeedback(.impact(weight: .medium), trigger: tapCount)
        .animation(.easeInOut(duration: 0.2), value: isEnabled)
        .padding(.horizontal, 24)
        .padding(.bottom, 40)
    }
}

#Preview {
    VStack {
        Spacer()
        OnboardingPrimaryButton(title: "Continue", isEnabled: true, action: {})
        OnboardingPrimaryButton(title: "Continue", isEnabled: false, hint: "Pick one to continue.", action: {})
    }
}
