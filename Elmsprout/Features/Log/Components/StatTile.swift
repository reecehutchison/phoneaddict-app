//
//  StatTile.swift
//  Elmsprout
//

import SwiftUI

struct StatTile: View {
    let emoji: String
    let value: String
    let label: String
    var accent: Color = .accentColor

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(emoji)
                .font(.system(size: 26))
            Text(value)
                .font(.elmCardTitle)
                .foregroundStyle(.primary)
                .contentTransition(.numericText())
            Text(label)
                .font(.elmCaption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.primary.opacity(0.05), lineWidth: 0.5)
        )
    }
}

#Preview {
    HStack {
        StatTile(emoji: "🔥", value: "12", label: "Current streak")
        StatTile(emoji: "🏆", value: "47", label: "Longest streak")
    }
    .padding()
}
