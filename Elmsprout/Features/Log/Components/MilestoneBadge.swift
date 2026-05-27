//
//  MilestoneBadge.swift
//  Elmsprout
//

import SwiftUI

struct MilestoneBadge: View {
    let day: Int
    let emoji: String
    let currentStreak: Int

    private var unlocked: Bool { currentStreak >= day }

    /// Highlight the badge that the user most recently passed (within last 3 streak days).
    private var isMostRecent: Bool {
        unlocked && currentStreak - day < 3
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(unlocked ? Color.brandSprout.opacity(0.15) : Color.primary.opacity(0.05))
                    .frame(width: 64, height: 64)
                Text(emoji)
                    .font(.system(size: 30))
                    .opacity(unlocked ? 1 : 0.3)
            }
            .overlay(
                Circle()
                    .stroke(isMostRecent ? Color.brandSprout : .clear, lineWidth: 2.5)
            )
            .shadow(color: isMostRecent ? Color.brandSprout.opacity(0.5) : .clear, radius: 8)

            Text("Day \(day)")
                .font(.elmCaption)
                .foregroundStyle(unlocked ? .primary : .secondary)
                .fontWeight(unlocked ? .semibold : .regular)
        }
        .frame(maxWidth: .infinity)
        .accessibilityLabel("Day \(day) milestone \(unlocked ? "unlocked" : "locked")")
    }
}

#Preview {
    HStack {
        MilestoneBadge(day: 7, emoji: "🪴", currentStreak: 8)
        MilestoneBadge(day: 30, emoji: "🌳", currentStreak: 8)
        MilestoneBadge(day: 90, emoji: "🏆", currentStreak: 8)
    }
    .padding()
}
