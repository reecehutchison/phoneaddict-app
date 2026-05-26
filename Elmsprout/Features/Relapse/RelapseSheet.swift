//
//  RelapseSheet.swift
//  Elmsprout
//

import SwiftUI

struct RelapseSheet: View {
    @State private var model = RelapseFlowModel()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Mutated only by commitReset(). Read once to snapshot the broken streak length.
    @AppStorage("quitStartDate") private var quitStartDate: Double = Date().timeIntervalSince1970

    // Future-Log placeholders (most-recent-event only; SwiftData history comes with Log tab).
    @AppStorage("relapseCount") private var relapseCount: Int = 0
    @AppStorage("lastRelapseTriggerRaw") private var lastRelapseTriggerRaw: String = ""
    @AppStorage("lastRelapseReflectionRaw") private var lastRelapseReflectionRaw: String = ""
    @AppStorage("lastRelapseStreakDays") private var lastRelapseStreakDays: Int = 0
    @AppStorage("lastRelapseDate") private var lastRelapseDate: Double = 0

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
                case .acknowledge: RelapseAcknowledgeStep(model: model)
                case .trigger:     RelapseTriggerStep(model: model)
                case .reflection:  RelapseReflectionStep(model: model)
                case .confirm:     RelapseConfirmStep(
                                        model: model,
                                        onReset: commitReset,
                                        onCancel: { dismiss() }
                                    )
                }
            }
            .transition(.opacity)
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: model.currentStep)
    }

    private func commitReset() {
        // Snapshot streak length before resetting (needed for future Log + the
        // death-step's stage-aware emoji)
        let oldStreakDays = Calendar.current.dateComponents(
            [.day],
            from: Date(timeIntervalSince1970: quitStartDate),
            to: .now
        ).day ?? 0

        // Persist event metadata for the future Log tab
        relapseCount += 1
        lastRelapseTriggerRaw = model.selectedTrigger?.rawValue ?? ""
        lastRelapseReflectionRaw = model.selectedReflection?.rawValue ?? ""
        lastRelapseStreakDays = oldStreakDays
        lastRelapseDate = Date().timeIntervalSince1970

        // Commit the reset itself
        quitStartDate = Date().timeIntervalSince1970

        // Dismiss back to home. Death animation will live on home screen (future work).
        dismiss()
    }
}

#Preview {
    RelapseSheet()
}
