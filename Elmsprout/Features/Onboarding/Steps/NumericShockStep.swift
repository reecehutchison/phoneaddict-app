//
//  NumericShockStep.swift
//  Elmsprout
//
//  Opal's signature move: a single big number that re-frames the cost of the habit.
//

import SwiftUI

struct NumericShockStep: View {
    let model: OnboardingFlowModel

    private var hours: Int { model.answers.hoursLostPerYear }
    private var days: Int { model.answers.daysOfLifePerYear }
    private var lifetime: Int { model.answers.hoursLostSoFar }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            Spacer()

            Text("📉")
                .font(.system(size: 80))
                .padding(.bottom, 16)

            Text("At your current rate")
                .font(.elmBody)
                .foregroundStyle(.secondary)

            Text("\(hours)")
                .font(.elmHero)
                .foregroundStyle(Color.warmPeach)
                .contentTransition(.numericText())

            Text("hours / year")
                .font(.elmSubtitle)
                .foregroundStyle(.secondary)

            Text("That's about **\(days) days** of your life — gone.\nEvery year. For as long as you keep scrolling.")
                .font(.elmBody)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 24)

            if lifetime > 200 {
                Text("≈ \(lifetime) hours already lost to this habit so far.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.top, 18)
                    .padding(.horizontal, 32)
            }

            Spacer()
            Spacer()

            OnboardingPrimaryButton(title: "I want that time back") {
                model.next()
            }
        }
    }
}

#Preview {
    let m = OnboardingFlowModel()
    m.answers.scrollMinutesPerDay = 252
    m.answers.howLongHooked = .threeToFive
    return NumericShockStep(model: m)
}
