//
//  StreakStage.swift
//  Elmsprout
//
//  Single source of truth for streak-derived display values: tree emoji, stage label,
//  reclaimed-time math. Used by HomeView, LogView, BrainRewiringSheet, and the widget.
//

import Foundation

enum StreakStage {

    // MARK: - Streak day

    /// Current streak day (1-indexed) computed from the persisted UNIX timestamp.
    /// Treats `0` as "unset" → returns 1, so views never spuriously advance the
    /// quit date on first init before onboarding writes it.
    static func streakDay(quitStartDateRaw: Double) -> Int {
        guard quitStartDateRaw > 0 else { return 1 }
        let calendar = Calendar.current
        let startDay = calendar.startOfDay(for: Date(timeIntervalSince1970: quitStartDateRaw))
        let today = calendar.startOfDay(for: .now)
        let elapsed = calendar.dateComponents([.day], from: startDay, to: today).day ?? 0
        return elapsed + 1
    }

    // MARK: - Stage label + image

    /// Plain-text stage label that pairs with the plant's name ("Greg the sprout").
    /// v1 MVP: 3 stages. More stages added post-release as art ships.
    static func label(for streakDay: Int) -> String {
        if streakDay < 7 { return "sprout" }
        if streakDay < 30 { return "leafy" }
        return "mighty"
    }

    /// Asset name for the plant illustration at this streak day.
    /// Day 30+ falls back to PlantStage2 (leafy) until stage 3 art ships — better
    /// than regressing to PlantStage1 (sprout), which would visually punish users
    /// for crossing the day-30 milestone.
    static func image(for streakDay: Int) -> String {
        if streakDay < 7  { return "PlantStage1" }
        if streakDay < 30 { return "PlantStage2" }
        return "PlantStage2"                       // TODO: swap to "PlantStage3" when mighty art is drawn
    }

    // MARK: - Reclaimed time

    /// Minutes reclaimed from scrolling at the user's current rate.
    ///
    /// Counts COMPLETED clean days only — `(streakDay - 1)` — so Day 1
    /// shows 0 reclaimed (you haven't finished a day yet). Reclaim
    /// increments at midnight when the day rolls over.
    static func reclaimedMinutes(streakDay: Int, dailyScrollMinutes: Int) -> Int {
        max(0, streakDay - 1) * dailyScrollMinutes
    }

    /// Human display: "0 min" / "47m" / "3h" / "5h 12m".
    static func reclaimedDisplay(streakDay: Int, dailyScrollMinutes: Int) -> String {
        let mins = reclaimedMinutes(streakDay: streakDay, dailyScrollMinutes: dailyScrollMinutes)
        let h = mins / 60
        let m = mins % 60
        if h == 0 { return "\(m)m reclaimed" }
        if m == 0 { return "\(h)h reclaimed" }
        return "\(h)h \(m)m reclaimed"
    }
}
