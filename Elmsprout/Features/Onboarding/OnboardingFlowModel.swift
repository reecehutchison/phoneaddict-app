//
//  OnboardingFlowModel.swift
//  Elmsprout
//

import Foundation

@Observable
final class OnboardingFlowModel {
    enum Step: Int, CaseIterable, Equatable {
        // Phase 1 — Hook & Diagnose
        case welcome              // 0
        case gender               // 1
        case age                  // 2
        case platforms            // 3
        case timeSpent            // 4
        case howLongHooked        // 5
        case whyScroll            // 6
        case clinicalCriteria     // 7   (6-item BSMAS checklist)

        // Phase 2 — Mirror & Motivate
        case calculating          // 8
        case analysisComplete     // 9   (verdict — uses criteria count + Alter framing)
        case addictionFraming     // 10  (3 narrative cards: mechanism + engineering + diagnosis)
        case numericShock         // 11
        case education            // 12  (cited facts carousel — trimmed to 3)
        case pathToRecovery       // 13
        case recoveryGraph        // 14

        // Phase 3 — Commit & Convert
        // Plant naming + reasons capture intentionally NOT in onboarding —
        // they live in the home-screen NamePlantSheet (post-paywall) and
        // the Reasons tab respectively, to keep onboarding lean.
        case chooseGoal           // 15
        case defineLine           // 16
        case pledge               // 17  (sunk-cost commitment — climax before summary)
        case planSummary          // 18  (final personalized recap into paywall)

        // Hand off to paywall
        case paywall              // 19

        /// Position in the visible flow (gender → planSummary). Used by the progress bar.
        /// Returns nil for steps that sit outside the bar (welcome and paywall).
        var progressIndex: Int? {
            switch self {
            case .welcome, .paywall: return nil
            default: return rawValue
            }
        }

        /// Number of user-visible progress-bar steps. From gender (1) through planSummary (18)
        /// inclusive = 18 steps. Welcome and paywall are intentionally outside the bar.
        static var visibleStepCount: Int { 18 }
    }

    // MARK: - State

    var currentStep: Step
    var answers: OnboardingAnswers

    /// History stack for back navigation. We push before transitions so back can pop.
    /// Intentionally NOT persisted — back stack rebuilds on resume from currentStep.
    private var history: [Step] = []

    // MARK: - Resume key

    private static let stepKey = "onboardingCurrentStepRaw"

    // MARK: - Init

    /// Resume the user where they left off if they backgrounded or force-quit mid-flow.
    /// A 20-step onboarding with zero resume = the biggest single retention leak in the
    /// app, so we persist on every advance/back and rehydrate on init.
    ///
    /// Paywall exception: if a previous session reached the paywall but the user never
    /// tapped "complete", we land them on `planSummary` (one softening screen, all their
    /// real answers still hydrated) instead of dumping them straight back onto the
    /// hardest screen in the flow. Better than `welcome` (which would force a 20-step
    /// re-do) AND better than `paywall` (which feels punishing on re-entry).
    init() {
        let savedRaw = UserDefaults.standard.integer(forKey: Self.stepKey)
        let restored = Step(rawValue: savedRaw) ?? .welcome
        self.currentStep = (restored == .paywall) ? .planSummary : restored
        self.answers = OnboardingStore.load() ?? OnboardingAnswers()

        // Rebuild a synthetic linear history on resume so the back button isn't a dead
        // no-op on the first interaction. If the user resumes at step 12 they expect
        // back to take them to step 11, not silently nothing.
        //
        // Filter out .calculating and .analysisComplete — both have no back button and
        // calculating re-runs its 12-second timer on every appearance, so popping back
        // into them would trap the user in the loader with no escape.
        let all = Step.allCases
        if let resumedIdx = all.firstIndex(of: self.currentStep), resumedIdx > 0 {
            self.history = all.prefix(resumedIdx).filter {
                $0 != .calculating && $0 != .analysisComplete
            }
        }
    }

    // MARK: - Navigation

    func advance(to step: Step) {
        history.append(currentStep)
        currentStep = step
        persistProgress()
    }

    func next() {
        let all = Step.allCases
        guard let idx = all.firstIndex(of: currentStep),
              idx + 1 < all.count else { return }
        advance(to: all[idx + 1])
    }

    func back() {
        guard let previous = history.popLast() else { return }
        currentStep = previous
        persistProgress()
    }

    // MARK: - Persistence

    func complete() {
        OnboardingStore.save(answers)
        // Clear the in-progress pointer so a fresh re-onboard (e.g., from Profile's
        // Reset Journey) starts at welcome instead of resuming the just-completed run.
        UserDefaults.standard.removeObject(forKey: Self.stepKey)
    }

    /// Saves the current step + answers JSON after every transition. Each step writes
    /// its captured value into `answers` on Continue, so this runs *after* that write
    /// and the persisted snapshot reflects everything up to the current screen.
    private func persistProgress() {
        UserDefaults.standard.set(currentStep.rawValue, forKey: Self.stepKey)
        OnboardingStore.save(answers)
    }
}
