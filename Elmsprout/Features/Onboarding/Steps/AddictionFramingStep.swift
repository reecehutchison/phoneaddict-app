//
//  AddictionFramingStep.swift
//  Elmsprout
//
//  Comes right after the verdict. Three narrative cards that explain WHY this is
//  an addiction in the modern era — mechanism, engineering, diagnosis.
//

import SwiftUI

struct AddictionFramingStep: View {
    let model: OnboardingFlowModel

    private struct FramingPoint: Identifiable {
        let id = UUID()
        let emoji: String
        let title: String
        let body: String
    }

    private let points: [FramingPoint] = [
        FramingPoint(
            emoji: "🎰",
            title: "Variable reward. Every swipe.",
            body: "Each scroll is a slot-machine pull. Your brain learns to crave the unpredictability — not the content. Same wiring as gambling, same hook."
        ),
        FramingPoint(
            emoji: "🤖",
            title: "You vs. a trillion-dollar algorithm.",
            body: "The recommender is the most advanced behavior-modification system ever built. It learns your weaknesses faster than you can build defenses."
        ),
        FramingPoint(
            emoji: "🩺",
            title: "Same clinical criteria as gambling.",
            body: "Tolerance. Withdrawal. Loss of control. There's no separate medical language for what you do for hours a day. We're calling it what it is."
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("Why we're calling it an addiction")
                    .font(.elmTitle)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                Text("Three things make this different from a bad habit.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            .padding(.top, 12)

            VStack(spacing: 12) {
                ForEach(points) { point in
                    pointCard(point)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 22)

            Spacer(minLength: 0)

            OnboardingPrimaryButton(title: "Show me the cost") {
                model.next()
            }
        }
    }

    private func pointCard(_ point: FramingPoint) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(point.emoji)
                .font(.system(size: 30))
                .frame(width: 40, alignment: .center)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(point.title)
                    .font(.elmBodyEmphasis)
                Text(point.body)
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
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
    AddictionFramingStep(model: OnboardingFlowModel())
}
