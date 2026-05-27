//
//  EducationStep.swift
//  Elmsprout
//
//  Swipeable carousel of the strongest cited facts. Finite (5 cards), not a feed.
//  Each card: emoji + body + citation.
//

import SwiftUI

struct EducationStep: View {
    let model: OnboardingFlowModel
    @State private var page: Int = 0

    private var facts: [EducationalFact] { EducationalFacts.carouselSelection }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("This isn't just a bad habit.")
                    .font(.elmTitle)
                    .multilineTextAlignment(.center)
                Text("Here's what the research actually says.")
                    .font(.elmSubtitle)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            .padding(.top, 16)
            .padding(.horizontal, 24)

            TabView(selection: $page) {
                ForEach(Array(facts.enumerated()), id: \.offset) { idx, fact in
                    factCard(fact)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                        .tag(idx)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .padding(.top, 24)

            OnboardingPrimaryButton(
                title: page == facts.count - 1 ? "Okay, I get it" : "Continue"
            ) {
                if page == facts.count - 1 {
                    model.next()
                } else {
                    withAnimation { page += 1 }
                }
            }
            .animation(.easeInOut(duration: 0.2), value: page)
        }
    }

    private func factCard(_ fact: EducationalFact) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(fact.emoji)
                .font(.system(size: 56))

            Text(fact.body)
                .font(.elmSubtitle)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()

            Text(fact.citation)
                .font(.elmCaption)
                .italic()
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.primary.opacity(0.05), lineWidth: 0.5)
        )
    }
}

#Preview {
    EducationStep(model: OnboardingFlowModel())
}
