//
//  PanicFlowModel.swift
//  Elmsprout
//

import Foundation

@Observable
final class PanicFlowModel {
    enum Step: Equatable {
        case affectLabel
        case breathing
        case halt
        case tools
        case urgeSurf
        case moveBody
        case coldWater
        case reachOut
        case grounding
        case readReasons
        case wallPush
        case resolution
    }

    enum HALT: String, CaseIterable, Identifiable {
        case hungry, angry, lonely, tired, other

        var id: String { rawValue }

        var label: String {
            switch self {
            case .hungry: "Hungry"
            case .angry:  "Angry"
            case .lonely: "Lonely"
            case .tired:  "Tired"
            case .other:  "None of these"
            }
        }

        var emoji: String {
            switch self {
            case .hungry: "😋"
            case .angry:  "😡"
            case .lonely: "😔"
            case .tired:  "😴"
            case .other:  "✨"
            }
        }
    }

    enum Tool: String {
        case urgeSurf, moveBody, coldWater, reachOut
        case grounding, readReasons, wallPush
    }

    var currentStep: Step = .affectLabel
    var haltSelection: HALT?
    var toolChosen: Tool?
    var postRating: Int?

    func chooseTool(_ tool: Tool) {
        toolChosen = tool
        currentStep = switch tool {
        case .urgeSurf:    .urgeSurf
        case .moveBody:    .moveBody
        case .coldWater:   .coldWater
        case .reachOut:    .reachOut
        case .grounding:   .grounding
        case .readReasons: .readReasons
        case .wallPush:    .wallPush
        }
    }

    func finish() {
        currentStep = .resolution
    }
}
