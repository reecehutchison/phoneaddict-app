//
//  OnboardingChoiceCard.swift
//  Elmsprout
//
//  Reusable selectable card for onboarding questions.
//  Used for single-select (gender, goal, line mode) and multi-select (platforms, motivations, symptoms).
//

import SwiftUI

struct OnboardingChoiceCard: View {
    let emoji: String
    let title: String
    var subtitle: String? = nil
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Text(emoji)
                    .font(.system(size: 28))
                    .frame(width: 40)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.elmBodyEmphasis)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                    if let subtitle {
                        Text(subtitle)
                            .font(.elmCaption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                }

                Spacer()

                ZStack {
                    Circle()
                        .stroke(Color.primary.opacity(isSelected ? 0 : 0.2), lineWidth: 1.5)
                        .frame(width: 22, height: 22)
                    if isSelected {
                        Circle()
                            .fill(Color.accentColor)
                            .frame(width: 22, height: 22)
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(
                ZStack {
                    if isSelected {
                        Color.accentColor.opacity(0.10)
                    } else {
                        Rectangle().fill(.thinMaterial)
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? Color.accentColor : Color.primary.opacity(0.08), lineWidth: isSelected ? 2 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.03), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isSelected)
    }
}

#Preview {
    VStack(spacing: 12) {
        OnboardingChoiceCard(emoji: "🎵", title: "TikTok", isSelected: true, action: {})
        OnboardingChoiceCard(emoji: "📸", title: "Instagram Reels", subtitle: "The endless feed", isSelected: false, action: {})
    }
    .padding()
}
