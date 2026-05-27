//
//  ReadReasonsStep.swift
//  Elmsprout
//

import SwiftUI

struct ReadReasonsStep: View {
    let model: PanicFlowModel

    private let fallbackReasons = [
        "I want my attention span back.",
        "I'm tired of feeling like a zombie at the end of the day.",
        "I want to be present for the people I love."
    ]

    private var reasons: [String] {
        let saved = OnboardingStore.load()?.reasons ?? []
        return saved.isEmpty ? fallbackReasons : saved
    }

    var body: some View {
        VStack(spacing: 24) {
            StepNavBar(kind: .back) { model.currentStep = .tools }

            Text("💭")
                .font(.system(size: 64))
                .accessibilityHidden(true)

            Text("Read your reasons")
                .font(.elmSubtitle)
                .accessibilityAddTraits(.isHeader)

            Text("Remember why you started.")
                .font(.elmBody)
                .foregroundStyle(.secondary)

            Spacer()

            VStack(spacing: 14) {
                ForEach(Array(reasons.enumerated()), id: \.offset) { _, reason in
                    Text(reason)
                        .font(.elmQuote)
                        .italic()
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 14)
                        .padding(.horizontal, 18)
                        .background(.thinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            Button {
                model.finish()
            } label: {
                Text("I'm ready")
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
}

#Preview {
    ReadReasonsStep(model: PanicFlowModel())
}
