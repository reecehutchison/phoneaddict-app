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
    @AppStorage("quitStartDate") private var quitStartDate: Double = 0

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
                case .acknowledge:    RelapseAcknowledgeStep(model: model)
                case .takeAPause:     TakeAPauseStep(model: model)
                case .trigger:        RelapseTriggerStep(model: model)
                case .reflection:     RelapseReflectionStep(model: model)
                case .selfCompassion: SelfCompassionStep(model: model)
                case .confirm:        RelapseConfirmStep(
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
        // death-step's stage-aware emoji). Guard against unset quitStartDate (0)
        // so a pre-onboarding relapse edge-case logs 0 instead of ~57 years.
        let oldStreakDays: Int = {
            guard quitStartDate > 0 else { return 0 }
            return Calendar.current.dateComponents(
                [.day],
                from: Date(timeIntervalSince1970: quitStartDate),
                to: .now
            ).day ?? 0
        }()

        // Persist event metadata for the Log tab (summary view)
        relapseCount += 1
        lastRelapseTriggerRaw = model.selectedTrigger?.rawValue ?? ""
        lastRelapseReflectionRaw = model.selectedReflection?.rawValue ?? ""
        lastRelapseStreakDays = oldStreakDays
        lastRelapseDate = Date().timeIntervalSince1970

        // Append to event history (Log tab timeline)
        EventStore.appendRelapse(RelapseEvent(
            trigger: model.selectedTrigger?.rawValue ?? "",
            reflection: model.selectedReflection?.rawValue ?? "",
            streakDaysBroken: oldStreakDays
        ))

        // Commit the reset itself
        quitStartDate = Date().timeIntervalSince1970

        // The old plant died with the streak. Clear its name so the next plant
        // can be named fresh on the home screen.
        if var answers = OnboardingStore.load() {
            answers.plantName = ""
            OnboardingStore.save(answers)
        }

        // Mirror to App Group so the widget reflects Day 1 + empty plant name.
        SharedDefaults.mirror(
            quitStartDate: Date(timeIntervalSince1970: quitStartDate),
            plantName: "",
            dailyScrollMinutes: nil
        )

        // Refresh notifications — streak just changed
        NotificationScheduler.schedule()

        // Dismiss back to home. Death animation will live on home screen (future work).
        dismiss()
    }
}

#Preview {
    RelapseSheet()
}
