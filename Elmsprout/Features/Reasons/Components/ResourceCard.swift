//
//  ResourceCard.swift
//  Elmsprout
//

import SwiftUI

struct ResourceCard: View {
    let resource: Resource
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 14) {
                Text(resource.kind.emoji)
                    .font(.system(size: 28))
                    .frame(width: 36, alignment: .center)
                    .padding(.top, 2)

                VStack(alignment: .leading, spacing: 4) {
                    Text(resource.title)
                        .font(.elmBodyEmphasis)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)

                    Text(resource.author)
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)

                    Text(resource.why)
                        .font(.elmCaption)
                        .foregroundStyle(.primary.opacity(0.75))
                        .multilineTextAlignment(.leading)
                        .padding(.top, 4)

                    Text(resource.timeCost)
                        .font(.elmCaption)
                        .foregroundStyle(Color.brandSprout)
                        .padding(.top, 4)
                }

                Spacer(minLength: 0)

                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary.opacity(0.6))
                    .padding(.top, 6)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.surfaceWarm)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.primary.opacity(0.05), lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ResourceCard(resource: Resources.all[0], onTap: {})
        .padding()
}
