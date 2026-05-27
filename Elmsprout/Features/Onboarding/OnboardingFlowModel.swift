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
        case chooseGoal           // 15
        case defineLine           // 16
        case reasons              // 17  (writes OnboardingAnswers.reasons — anchors pledge + paywall)
        case pledge               // 18  (sunk-cost device, references reasons)
        case plantName            // 19  (endowment effect — naming the plant locks attachment)
        case planSummary          // 20  (final personalized recap, now backed by real reasons + plantName)

        // Hand off to paywall
        case paywall              // 21

        /// Position in the visible flow (gender → planSummary). Used by the progress bar.
        /// Returns nil for steps that sit outside the bar (welcome and paywall).
        var progressIndex: Int? {
            switch self {
            case .welcome, .paywall: return nil
            default: return rawValue
            }
        }

        /// Number of user-visible progress-bar steps. From gender (1) through planSummary (20)
        /// inclusive = 20 steps. Welcome and paywall are intentionally outside the bar.
        static var visibleStepCount: Int { 20 }
    }

    // MARK: - State

    var currentStep: Step = .welcome
    var answers = OnboardingAnswers()

    /// History stack for back navigation. We push before transitions so back can pop.
    private var history: [Step] = []

    // MARK: - Navigation

    func advance(to step: Step) {
        history.append(currentStep)
        currentStep = step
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
    }

    // MARK: - Persistence

    func complete() {
        OnboardingStore.save(answers)
    }
}
