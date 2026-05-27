//
//  ProfileSection.swift
//  Elmsprout
//
//  Section card wrapper: title at top, custom content below.
//

import SwiftUI

struct ProfileSection<Content: View>: View {
    let title: String
    var subtitle: String? = nil
    var trailingAction: (() -> Void)? = nil
    var trailingLabel: String? = nil
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.elmCardTitle)
                    if let subtitle {
                        Text(subtitle)
                            .font(.elmCaption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if let action = trailingAction, let label = trailingLabel {
                    Button(label, action: action)
                        .font(.elmCaption)
                        .foregroundStyle(Color.accentColor)
                }
            }

            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.primary.opacity(0.05), lineWidth: 0.5)
        )
    }
}

#Preview {
    ProfileSection(title: "My Why", subtitle: "Tap to edit") {
        Text("Sample content")
    }
    .padding()
}
