//
//  GroundingStep.swift
//  Elmsprout
//

import SwiftUI

struct GroundingStep: View {
    let model: PanicFlowModel

    private struct Sense {
        let count: Int
        let prompt: String
        let emoji: String
    }

    private let senses: [Sense] = [
        .init(count: 5, prompt: "things you can see", emoji: "👀"),
        .init(count: 4, prompt: "things you can hear", emoji: "👂"),
        .init(count: 3, prompt: "things you can touch", emoji: "✋"),
        .init(count: 2, prompt: "things you can smell", emoji: "👃"),
        .init(count: 1, prompt: "thing you can taste", emoji: "👅")
    ]

    @State private var index: Int = 0

    private var current: Sense { senses[index] }
    private var isLast: Bool { index == senses.count - 1 }

    var body: some View {
        VStack(spacing: 24) {
            StepNavBar(kind: .back) { model.currentStep = .tools }

            Spacer()

            Text(current.emoji)
                .font(.system(size: 80))
                .accessibilityHidden(true)

            Text("Grounding")
                .font(.elmSubtitle)
                .accessibilityAddTraits(.isHeader)

            Text("Name **\(current.count)** \(current.prompt).")
                .font(.elmBody)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)

            Spacer()

            Button {
                advance()
            } label: {
                Text(isLast ? "Done" : "Next")
                    .font(.elmButton)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }

    private func advance() {
        if isLast {
            model.finish()
        } else {
            withAnimation(.easeInOut(duration: 0.25)) {
                index += 1
            }
        }
    }
}

#Preview {
    GroundingStep(model: PanicFlowModel())
}
