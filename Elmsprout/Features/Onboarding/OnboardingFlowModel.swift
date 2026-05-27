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
        case buildAroundYou       // 1
        case gender               // 2
        case age                  // 3
        case platforms            // 4
        case timeSpent            // 5
        case howLongHooked        // 6
        case whyScroll            // 7
        case clinicalCriteria     // 8   (8-item DSM/BSMAS checklist)
        case whereHeard           // 9

        // Phase 2 — Mirror & Motivate
        case calculating          // 10
        case analysisComplete     // 11  (verdict — uses criteria count + Alter framing)
        case addictionFraming     // 12  (3 narrative cards: mechanism + engineering + diagnosis)
        case numericShock         // 13
        case education            // 14  (cited facts carousel)
        case pathToRecovery       // 15
        case recoveryGraph        // 16

        // Phase 3 — Commit & Convert
        case chooseGoal           // 17
        case defineLine           // 18
        case pledge               // 19
        case ratingPrompt         // 20
        case planSummary          // 21

        // Hand off to paywall
        case paywall              // 22

        /// Position in the 21-step user-visible flow (welcome → planSummary).
        /// Used by the progress bar. Returns nil for steps that shouldn't show progress
        /// (welcome and paywall sit outside the bar).
        var progressIndex: Int? {
            switch self {
            case .welcome, .paywall: return nil
            default: return rawValue
            }
        }

        static var visibleStepCount: Int {
            // From buildAroundYou (1) through planSummary (21) inclusive = 21 visible steps.
            21
        }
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
