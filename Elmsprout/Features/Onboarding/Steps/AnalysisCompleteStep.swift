//
//  AnalysisCompleteStep.swift
//  Elmsprout
//
//  Verdict screen. Drives the addiction frame using the clinical-checklist count
//  the user just generated. The label "addiction" appears AFTER the user has
//  checked the criteria themselves — no preaching.
//

import SwiftUI

struct AnalysisCompleteStep: View {
    let model: OnboardingFlowModel
    @State private var verdictRevealed: Bool = false

    private var verdict: OnboardingAnswers.AddictionVerdict { model.answers.addictionVerdict }
    private var count: Int { model.answers.criteriaCount }
    private var total: Int { model.answers.criteriaTotal }

    private var verdictColor: Color {
        switch verdict {
        case .mild: .green
        case .atRisk: .yellow
        case .moderate: .orange
        case .severe: .red
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() },
                showBack: false
            )

            ScrollView {
                VStack(spacing: 0) {
                    Text("📊")
                        .font(.system(size: 70))
                        .padding(.top, 32)

                    Text("Your scroll profile")
                        .font(.elmSubtitle)
                        .foregroundStyle(.secondary)
                        .padding(.top, 12)

                    Text(verdict.headline)
                        .font(.elmTitle)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.top, 12)

                    criteriaCard
                        .padding(.horizontal, 24)
                        .padding(.top, 32)

                    framingCard
                        .padding(.horizontal, 24)
                        .padding(.top, 14)
                }
                .padding(.bottom, 32)
            }

            OnboardingPrimaryButton(title: "Show me what I'm dealing with") {
                model.next()
            }
        }
        .onAppear {
            // Heavy thump as the verdict lands — emotional weight of the diagnosis.
            verdictRevealed = true
        }
        .sensoryFeedback(.impact(weight: .heavy), trigger: verdictRevealed)
    }

    private var criteriaCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(count)")
                    .font(.elmHero)
                    .foregroundStyle(verdictColor)
                    .contentTransition(.numericText())
                Text("of \(total)")
                    .font(.elmCardTitle)
                    .foregroundStyle(.secondary)
                Spacer()
            }

            Text("clinical criteria checked")
                .font(.elmCaption)
                .foregroundStyle(.secondary)

            Divider().padding(.vertical, 4)

            Text("On the BSMAS research scale, scores of **4 or more** are commonly described as a problematic-use pattern. **All 6** indicates a high pattern match.")
                .font(.elmBody)
                .foregroundStyle(.primary)

            HStack(spacing: 6) {
                Text("Your verdict:")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                Text(verdict.label)
                    .font(.elmBodyEmphasis)
                    .foregroundStyle(verdictColor)
            }
            .padding(.top, 4)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var framingCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("⚙️")
                .font(.system(size: 24))
            VStack(alignment: .leading, spacing: 6) {
                Text("It's not your fault.")
                    .font(.elmBodyEmphasis)
                Text("The product was engineered to do this to you. But it's now your problem to solve.")
                    .font(.elmBody)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.brandSprout.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.brandSprout.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    let m = OnboardingFlowModel()
    m.answers.clinicalCriteria = [.salience, .tolerance, .moodModification, .withdrawal, .relapse]
    return AnalysisCompleteStep(model: m)
}
