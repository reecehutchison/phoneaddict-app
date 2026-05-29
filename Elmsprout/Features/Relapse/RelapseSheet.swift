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

    // Most-recent-event summary cache. The full history with the same values
    // lives in EventStore (file-protected). These @AppStorage copies are enum
    // raw values ("stressed", "boredom") not free-text — sensitivity is low
    // enough to accept the iCloud-backup exposure trade-off vs. round-tripping
    // through EventStore on every render. Migrate to file-protected if v1.1
    // adds free-text triggers/reflections.
    @AppStorage("relapseCount") private var relapseCount: Int = 0
    @AppStorage("lastRelapseTriggerRaw") private var lastRelapseTriggerRaw: String = ""
    @AppStorage("lastRelapseReflectionRaw") private var lastRelapseReflectionRaw: String = ""
    @AppStorage("lastRelapseStreakDays") private var lastRelapseStreakDays: Int = 0
    @AppStorage("lastRelapseDate") private var lastRelapseDate: Double = 0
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
        // Snapshot the streak day shown to the user right before reset. We use the
        // same 1-indexed helper as the rest of the app so the log entry matches
        // what the relapse-confirm screen displayed ("Day 5 happened" → logged 5,
        // not 4). Guard against unset quitStartDate (0) so a pre-onboarding
        // relapse edge-case logs 0 instead of garbage.
        let oldStreakDays: Int = {
            guard quitStartDate > 0 else { return 0 }
            return StreakStage.streakDay(quitStartDateRaw: quitStartDate)
        }()

        // Persist event metadata for the Log tab (summary view)
        relapseCount += 1
        lastRelapseTriggerRaw = model.selectedTrigger?.rawValue ?? ""
        lastRelapseReflectionRaw = model.selectedReflection?.rawValue ?? ""
        lastRelapseStreakDays = oldStreakDays
        lastRelapseDate = Date().timeIntervalSince1970

        // Build event once so the same UUID is used locally and remotely.
        let event = RelapseEvent(
            trigger: model.selectedTrigger?.rawValue ?? "",
            reflection: model.selectedReflection?.rawValue ?? "",
            streakDaysBroken: oldStreakDays
        )
        EventStore.appendRelapse(event)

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

        // Sync to Supabase: log the event + patch quit_state + clear plant name.
        // Reset to 0 on relapse — urges_resisted and pledge_streak follow the tree.
        urgesResisted = 0
        let newRelapseCount = relapseCount
        let newStart = Date(timeIntervalSince1970: quitStartDate)
        let recordedAt = Date(timeIntervalSince1970: lastRelapseDate)
        Task {
            await SyncService.shared.logRelapseEvent(event)
            await SyncService.shared.patchQuitState(RelapsePatch(
                quit_start_date: newStart,
                relapse_count: newRelapseCount,
                last_relapse_date: recordedAt,
                last_relapse_streak_days: oldStreakDays,
                urges_resisted: 0,
                pledge_streak_days: 0
            ))
            await SyncService.shared.updatePlantName("")
        }

        // Dismiss back to home. Death animation will live on home screen (future work).
        dismiss()
    }
}

#Preview {
    RelapseSheet()
}
