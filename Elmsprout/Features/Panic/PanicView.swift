//
//  PanicView.swift
//  Elmsprout
//

import SwiftUI

struct PanicView: View {
    @State private var model = PanicFlowModel()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("urgesResisted") private var urgesResisted: Int = 0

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
                case .affectLabel: AffectLabelStep(model: model)
                case .breathing:   BreathingStep(model: model)
                case .halt:        HALTStep(model: model)
                case .tools:       ToolPickerStep(model: model)
                case .urgeSurf:    UrgeSurfStep(model: model)
                case .moveBody:    MoveBodyStep(model: model)
                case .coldWater:   ColdWaterStep(model: model)
                case .reachOut:    ReachOutStep(model: model)
                case .grounding:   GroundingStep(model: model)
                case .readReasons: ReadReasonsStep(model: model)
                case .wallPush:    WallPushStep(model: model)
                case .resolution:
                    ResolutionStep(model: model) {
                        urgesResisted += 1
                        let event = UrgeEvent(
                            halt: model.haltSelection?.rawValue,
                            tool: model.toolChosen?.rawValue,
                            rating: model.postRating
                        )
                        EventStore.appendUrge(event)

                        // Sync: log the urge + bump quit_state counter.
                        let newCount = urgesResisted
                        Task {
                            await SyncService.shared.logUrgeEvent(event)
                            await SyncService.shared.patchQuitState(
                                UrgesResistedPatch(urges_resisted: newCount)
                            )
                        }
                        dismiss()
                    }
                }
            }
            .transition(.opacity)
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: model.currentStep)
    }
}

#Preview {
    PanicView()
}
