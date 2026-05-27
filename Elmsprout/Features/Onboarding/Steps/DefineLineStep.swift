//
//  DefineLineStep.swift
//  Elmsprout
//
//  THE conceptual heart per the Elmsprout spec.
//  Defines what counts as a "relapse" — feeds the Relapse flow.
//

import SwiftUI

struct DefineLineStep: View {
    let model: OnboardingFlowModel
    @State private var limitMinutes: Double = 30

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("Where's your line?")
                    .font(.elmSubtitle)
                Text("Define what counts as a relapse. This is the rule you sign up to.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            .padding(.top, 24)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(LineMode.allCases) { option in
                        OnboardingChoiceCard(
                            emoji: option.emoji,
                            title: option.label,
                            subtitle: option.rule,
                            isSelected: model.answers.lineMode == option
                        ) {
                            model.answers.lineMode = option
                        }
                    }

                    if model.answers.lineMode == .limit {
                        limitSlider
                            .padding(.top, 12)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .animation(.easeInOut(duration: 0.25), value: model.answers.lineMode)
            }

            OnboardingPrimaryButton(
                title: "I commit to this line",
                isEnabled: model.answers.lineMode != nil,
                hint: "Pick a mode to continue."
            ) {
                if model.answers.lineMode == .limit {
                    model.answers.limitMinutes = Int(limitMinutes)
                }
                model.next()
            }
        }
        .onAppear {
            limitMinutes = Double(model.answers.limitMinutes)
        }
    }

    private var limitSlider: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Daily limit")
                    .font(.elmBodyEmphasis)
                Spacer()
                Text("\(Int(limitMinutes)) min")
                    .font(.elmBodyEmphasis)
                    .foregroundStyle(Color.accentColor)
                    .contentTransition(.numericText())
            }
            Slider(value: $limitMinutes, in: 5...120, step: 5)
                .tint(Color.brandSprout)
        }
        .padding(16)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

#Preview {
    DefineLineStep(model: OnboardingFlowModel())
}
