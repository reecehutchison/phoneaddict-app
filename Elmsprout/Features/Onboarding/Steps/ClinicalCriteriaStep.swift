//
//  ClinicalCriteriaStep.swift
//  Elmsprout
//
//  Replaces the old soft "Symptoms" screen with a clinical-style checklist.
//  Items are adapted from Griffiths' components model + DSM-5 IGD high-signal items.
//  Threshold rule (applied on AnalysisComplete): 4+ checked = behavioral addiction.
//
//  The whole point is that the user convicts themselves against a clinical standard —
//  no preaching from the app, just check what's true.
//

import SwiftUI

struct ClinicalCriteriaStep: View {
    let model: OnboardingFlowModel

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("The 6 signs of behavioral addiction")
                    .font(.elmSubtitle)
                    .multilineTextAlignment(.center)
                Text("Bergen Social Media Addiction Scale. Check every one you've felt this past year.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            .padding(.top, 16)
            .padding(.horizontal, 24)

            VStack(spacing: 10) {
                ForEach(ClinicalCriterion.allCases) { criterion in
                    criterionRow(criterion)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 22)

            Spacer(minLength: 0)

            OnboardingPrimaryButton(title: "See what this means") {
                model.next()
            }
        }
    }

    private func criterionRow(_ criterion: ClinicalCriterion) -> some View {
        let isChecked = model.answers.clinicalCriteria.contains(criterion)
        return Button {
            if isChecked {
                model.answers.clinicalCriteria.remove(criterion)
            } else {
                model.answers.clinicalCriteria.insert(criterion)
            }
        } label: {
            HStack(alignment: .top, spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.primary.opacity(isChecked ? 0 : 0.25), lineWidth: 1.5)
                        .frame(width: 22, height: 22)
                    if isChecked {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.accentColor)
                            .frame(width: 22, height: 22)
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                .padding(.top, 2)

                Text(criterion.label)
                    .font(.elmBody)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                ZStack {
                    if isChecked {
                        Color.accentColor.opacity(0.08)
                    } else {
                        Rectangle().fill(.thinMaterial)
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isChecked ? Color.accentColor : Color.primary.opacity(0.08), lineWidth: isChecked ? 1.5 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isChecked)
    }
}

#Preview {
    ClinicalCriteriaStep(model: OnboardingFlowModel())
}
