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
    /// v1 ships two stages by design: PlantStage1 (sprout, days 1–6) and
    /// PlantStage2 (leafy, day 7+). A third "mighty" stage for day 30+ is
    /// planned for a later release; until then day 30+ holds at PlantStage2.
    static func image(for streakDay: Int) -> String {
        if streakDay < 7 { return "PlantStage1" }
        return "PlantStage2"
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
