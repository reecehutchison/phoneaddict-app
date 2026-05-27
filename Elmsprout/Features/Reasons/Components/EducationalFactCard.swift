//
//  EducationalFactCard.swift
//  Elmsprout
//

import SwiftUI

struct EducationalFactCard: View {
    let fact: EducationalFact

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Text(fact.emoji)
                .font(.system(size: 26))
                .frame(width: 36, alignment: .center)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 8) {
                Text(fact.body)
                    .font(.elmBody)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Text(fact.citation)
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .italic()
            }

            Spacer(minLength: 0)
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
}

#Preview {
    EducationalFactCard(fact: EducationalFacts.all[0])
        .padding()
}
