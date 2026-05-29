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
                        let now = Date()
                        UserDefaults.standard.set(now.timeIntervalSince1970, forKey: "quitStartDate")
                        UserDefaults.standard.set(now.timeIntervalSince1970, forKey: "lastPledgeDate")
                        SharedDefaults.mirror(
                            quitStartDate: now,
                            plantName: model.answers.plantName,
                            dailyScrollMinutes: model.answers.scrollMinutesPerDay
                        )
                        NotificationScheduler.requestPermissionAndSchedule()

                        // Push to Supabase: full onboarding answers + initial quit_state row.
                        let answers = model.answers
                        Task {
                            await SyncService.shared.pushOnboarding(answers)
                            await SyncService.shared.upsertQuitState(QuitStateRecord(
                                quitStartDate: now,
                                lineMode: answers.lineMode?.rawValue ?? "hard",
                                goal: GoalSchemaValue.from(answers.goal),
                                dailyLimitMinutes: answers.lineMode == .limit ? answers.limitMinutes : nil,
                                dailyScrollMinutes: answers.scrollMinutesPerDay,
                                urgesResisted: 0,
                                relapseCount: 0,
                                lastRelapseDate: nil,
                                lastRelapseStreakDays: nil,
                                lastPledgeDate: now,
                                pledgeSignedDate: now,
                                pledgeStreakDays: 1,
                                trialStartedAt: nil
                            ))
                        }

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
