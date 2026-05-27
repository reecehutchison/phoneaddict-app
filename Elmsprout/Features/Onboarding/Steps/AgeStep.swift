//
//  AgeStep.swift
//  Elmsprout
//

import SwiftUI

struct AgeStep: View {
    let model: OnboardingFlowModel
    @State private var ageSelection: Int = 22

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("How old are you?")
                    .font(.elmSubtitle)
                Text("We'll use this to show how much of your life is on the line.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            .padding(.top, 24)

            Spacer()

            Text("🎂")
                .font(.system(size: 80))

            Text("\(ageSelection)")
                .font(.elmHero)
                .contentTransition(.numericText())
                .animation(.smooth(duration: 0.2), value: ageSelection)
                .padding(.top, 8)

            Picker("Age", selection: $ageSelection) {
                ForEach(13...80, id: \.self) { age in
                    Text("\(age)").tag(age)
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 160)
            .padding(.horizontal, 24)

            Spacer()

            OnboardingPrimaryButton(title: "Continue") {
                model.answers.age = ageSelection
                model.next()
            }
        }
        .onAppear {
            if let saved = model.answers.age { ageSelection = saved }
        }
    }
}

#Preview {
    AgeStep(model: OnboardingFlowModel())
}
