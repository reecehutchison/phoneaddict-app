//
//  PlatformsStep.swift
//  Elmsprout
//

import SwiftUI

struct PlatformsStep: View {
    let model: OnboardingFlowModel

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("Which platforms hook you?")
                    .font(.elmSubtitle)
                    .multilineTextAlignment(.center)
                Text("Pick all that apply.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 24)
            .padding(.horizontal, 24)

            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                spacing: 12
            ) {
                ForEach(Platform.allCases) { option in
                    platformButton(option)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)

            Spacer(minLength: 0)

            OnboardingPrimaryButton(
                title: "Continue",
                isEnabled: !model.answers.platforms.isEmpty,
                hint: "Pick at least one."
            ) {
                model.next()
            }
        }
    }

    private func platformButton(_ option: Platform) -> some View {
        let isSelected = model.answers.platforms.contains(option)
        return Button {
            if isSelected {
                model.answers.platforms.remove(option)
            } else {
                model.answers.platforms.insert(option)
            }
        } label: {
            VStack(spacing: 6) {
                Text(option.emoji)
                    .font(.system(size: 28))
                Text(option.label)
                    .font(.elmBodyEmphasis)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                ZStack {
                    if isSelected {
                        Color.accentColor.opacity(0.12)
                    } else {
                        Rectangle().fill(.thinMaterial)
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? Color.accentColor : Color.primary.opacity(0.08),
                            lineWidth: isSelected ? 2 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.03), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityLabel(option.label)
    }
}

#Preview {
    PlatformsStep(model: OnboardingFlowModel())
}
