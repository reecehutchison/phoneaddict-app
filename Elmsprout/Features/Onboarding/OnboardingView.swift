//
//  OnboardingView.swift
//  Elmsprout
//

import SwiftUI

struct OnboardingView: View {
    @State private var model = OnboardingFlowModel()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.softSky.opacity(0.3),
                    Color.bgWarm,
                    Color.warmPeach.opacity(0.15)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            Group {
                switch model.currentStep {
                case .welcome:                  WelcomeStep(model: model)
                case .gender:                   GenderStep(model: model)
                case .age:                      AgeStep(model: model)
                case .platforms:                PlatformsStep(model: model)
                case .timeSpent:                TimeSpentStep(model: model)
                case .howLongHooked:            HowLongHookedStep(model: model)
                case .whyScroll:                WhyScrollStep(model: model)
                case .clinicalCriteria:         ClinicalCriteriaStep(model: model)
                case .calculating:              CalculatingStep(model: model)
                case .analysisComplete:         AnalysisCompleteStep(model: model)
                case .addictionFraming:         AddictionFramingStep(model: model)
                case .numericShock:             NumericShockStep(model: model)
                case .education:                EducationStep(model: model)
                case .pathToRecovery:           PathToRecoveryStep(model: model)
                case .recoveryGraph:            RecoveryGraphStep(model: model)
                case .chooseGoal:               ChooseGoalStep(model: model)
                case .defineLine:               DefineLineStep(model: model)
                case .pledge:                   PledgeStep(model: model)
                case .planSummary:              PlanSummaryStep(model: model)
                case .paywall:
                    OnboardingPaywallStep {
                        model.complete()
                        // Explicitly write quitStartDate so it doesn't rely on
                        // each view's @AppStorage default (which is per-view init time).
                        let now = Date()
                        UserDefaults.standard.set(now.timeIntervalSince1970, forKey: "quitStartDate")
                        // Mark today's pledge as done so the home screen doesn't
                        // immediately pop the daily-pledge sheet on first open —
                        // the user JUST signed the onboarding pledge, that counts.
                        UserDefaults.standard.set(now.timeIntervalSince1970, forKey: "lastPledgeDate")
                        // Mirror onboarding-captured values to App Group for the widget.
                        SharedDefaults.mirror(
                            quitStartDate: now,
                            plantName: model.answers.plantName,
                            dailyScrollMinutes: model.answers.scrollMinutesPerDay
                        )
                        NotificationScheduler.requestPermissionAndSchedule()
                        hasCompletedOnboarding = true
                    }
                }
            }
            .transition(.opacity)
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: model.currentStep)
    }
}

#Preview {
    OnboardingView()
}
