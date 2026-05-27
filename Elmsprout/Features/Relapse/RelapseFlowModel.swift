//
//  RelapseFlowModel.swift
//  Elmsprout
//

import Foundation

@Observable
final class RelapseFlowModel {
    enum Step: Equatable {
        case acknowledge
        case takeAPause        // 30s forced timer (Marlatt's urge-passes-in-90s research)
        case trigger
        case reflection
        case selfCompassion    // Neff/Germer 3-prompt break (Witkiewitz RCT: prevents catastrophizing → full collapse)
        case confirm
    }

    enum Trigger: String, CaseIterable, Identifiable {
        case bored, stressed, tired, transition, lonely, fomo

        var id: String { rawValue }

        var label: String {
            switch self {
            case .bored:      "Bored"
            case .stressed:   "Stressed"
            case .tired:      "Tired"
            case .transition: "In-between"
            case .lonely:     "Lonely"
            case .fomo:       "FOMO"
            }
        }

        var emoji: String {
            switch self {
            case .bored:      "😐"
            case .stressed:   "😰"
            case .tired:      "😪"
            case .transition: "🕐"
            case .lonely:     "😔"
            case .fomo:       "🚀"
            }
        }
    }

    enum Reflection: String, CaseIterable, Identifiable {
        case pauseFiveMin, reachOut, tryPanic, deleteApp, tellSomeone, other

        var id: String { rawValue }

        var label: String {
            switch self {
            case .pauseFiveMin: "Pause 5 min when I feel it"
            case .reachOut:     "Reach out to someone"
            case .tryPanic:     "Try the panic flow first"
            case .deleteApp:    "Delete app from my home screen"
            case .tellSomeone:  "Tell someone right now"
            case .other:        "Something else"
            }
        }
    }

    var currentStep: Step = .acknowledge
    var selectedTrigger: Trigger?
    var selectedReflection: Reflection?
}
