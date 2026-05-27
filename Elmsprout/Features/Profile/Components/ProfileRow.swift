//
//  ProfileRow.swift
//  Elmsprout
//
//  Reusable settings-style row: icon + label + optional value + optional chevron.
//

import SwiftUI

struct ProfileRow: View {
    let icon: String
    let label: String
    var value: String? = nil
    var showsChevron: Bool = true
    var destructive: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Text(icon)
                    .font(.system(size: 20))
                    .frame(width: 28)
                Text(label)
                    .font(.elmBody)
                    .foregroundStyle(destructive ? Color.red : .primary)
                Spacer()
                if let value {
                    Text(value)
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }
                if showsChevron {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary.opacity(0.6))
                }
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(Color.surfaceWarm)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    VStack(spacing: 8) {
        ProfileRow(icon: "📜", label: "Privacy policy", action: {})
        ProfileRow(icon: "🪓", label: "Reset my journey", destructive: true, action: {})
    }
    .padding()
}
