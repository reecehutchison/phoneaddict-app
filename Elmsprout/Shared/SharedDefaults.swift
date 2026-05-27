//
//  SharedDefaults.swift
//  Elmsprout
//
//  App Group UserDefaults wrapper so the widget extension can read streak state.
//  The app remains the source of truth via @AppStorage in the standard suite;
//  these writes are a thin mirror layer the widget reads from.
//
//  Pairs with the App Group capability the user adds in Xcode:
//      group.co.elmsprout.shared
//

import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

enum SharedDefaults {
    /// App Group identifier — must match what the user configures in Xcode
    /// (both the main app target and the widget extension target).
    static let appGroupID = "group.co.elmsprout.shared"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }

    // MARK: - Keys

    private enum Key {
        static let quitStartDate = "quitStartDate"
        static let plantName = "plantName"
        static let dailyScrollMinutes = "dailyScrollMinutes"
    }

    // MARK: - Snapshot (everything the widget needs)

    struct Snapshot {
        var quitStartDate: Date
        var plantName: String
        var dailyScrollMinutes: Int

        var streakDay: Int {
            let cal = Calendar.current
            let startDay = cal.startOfDay(for: quitStartDate)
            let today = cal.startOfDay(for: .now)
            let elapsed = cal.dateComponents([.day], from: startDay, to: today).day ?? 0
            return elapsed + 1
        }
    }

    static func loadSnapshot() -> Snapshot {
        let d = defaults
        let timestamp = d?.double(forKey: Key.quitStartDate) ?? 0
        let quitStart = timestamp > 0 ? Date(timeIntervalSince1970: timestamp) : .now
        return Snapshot(
            quitStartDate: quitStart,
            plantName: d?.string(forKey: Key.plantName) ?? "",
            dailyScrollMinutes: d?.integer(forKey: Key.dailyScrollMinutes) ?? 120
        )
    }

    // MARK: - Mirrored writes (called from app side)

    static func setQuitStartDate(_ date: Date) {
        defaults?.set(date.timeIntervalSince1970, forKey: Key.quitStartDate)
        reloadWidgets()
    }

    static func setPlantName(_ name: String) {
        defaults?.set(name, forKey: Key.plantName)
        reloadWidgets()
    }

    static func setDailyScrollMinutes(_ minutes: Int) {
        defaults?.set(minutes, forKey: Key.dailyScrollMinutes)
        reloadWidgets()
    }

    /// Bulk mirror — call on app entry + after onboarding to sync everything.
    static func mirror(quitStartDate: Date?, plantName: String?, dailyScrollMinutes: Int?) {
        if let d = quitStartDate {
            defaults?.set(d.timeIntervalSince1970, forKey: Key.quitStartDate)
        }
        if let n = plantName {
            defaults?.set(n, forKey: Key.plantName)
        }
        if let m = dailyScrollMinutes {
            defaults?.set(m, forKey: Key.dailyScrollMinutes)
        }
        reloadWidgets()
    }

    static func clear() {
        defaults?.removeObject(forKey: Key.quitStartDate)
        defaults?.removeObject(forKey: Key.plantName)
        defaults?.removeObject(forKey: Key.dailyScrollMinutes)
        reloadWidgets()
    }

    // MARK: - Widget reload trigger

    static func reloadWidgets() {
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }
}
