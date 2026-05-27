//
//  StreakStage.swift
//  Elmsprout
//
//  Single source of truth for streak-derived display values: tree emoji, stage label,
//  reclaimed-time math. Used by HomeView, LogView, BrainRewiringSheet, and the widget.
//

import Foundation

enum StreakStage {

    // MARK: - Stage emoji (3-stage v1 — matches HomeView)

    /// Tree emoji shown at the user's current streak day.
    /// Three stages until the real art ships: seed → sprout → sapling.
    static func emoji(for streakDay: Int) -> String {
        if streakDay < 7 { return "🌱" }
        if streakDay < 30 { return "🌿" }
        return "🌳"
    }

    /// Plain-text stage label that pairs with the plant's name ("Greg the sprout").
    static func label(for streakDay: Int) -> String {
        if streakDay < 7 { return "seed" }
        if streakDay < 30 { return "sprout" }
        return "sapling"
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
