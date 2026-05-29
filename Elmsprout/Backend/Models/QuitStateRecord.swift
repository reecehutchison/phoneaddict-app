//
//  QuitStateRecord.swift
//  Elmsprout
//
//  Codable mirror of the `quit_state` table — one row per user, current snapshot.
//

import Foundation

struct QuitStateRecord: Codable {
    var quitStartDate: Date
    var lineMode: String                 // matches LineMode.rawValue
    var goal: String?                    // matches Goal.rawValue mapped to schema enum
    var dailyLimitMinutes: Int?
    var dailyScrollMinutes: Int?
    var urgesResisted: Int
    var relapseCount: Int
    var lastRelapseDate: Date?
    var lastRelapseStreakDays: Int?
    var lastPledgeDate: Date?
    var pledgeSignedDate: Date?
    var pledgeStreakDays: Int
    var trialStartedAt: Date?

    enum CodingKeys: String, CodingKey {
        case quitStartDate = "quit_start_date"
        case lineMode = "line_mode"
        case goal
        case dailyLimitMinutes = "daily_limit_minutes"
        case dailyScrollMinutes = "daily_scroll_minutes"
        case urgesResisted = "urges_resisted"
        case relapseCount = "relapse_count"
        case lastRelapseDate = "last_relapse_date"
        case lastRelapseStreakDays = "last_relapse_streak_days"
        case lastPledgeDate = "last_pledge_date"
        case pledgeSignedDate = "pledge_signed_date"
        case pledgeStreakDays = "pledge_streak_days"
        case trialStartedAt = "trial_started_at"
    }
}

/// Maps the Swift `Goal` enum (quitForever / thirtyDays / cutDown) to the
/// snake_case enum the Postgres CHECK constraint expects.
enum GoalSchemaValue {
    static func from(_ goal: Goal?) -> String? {
        switch goal {
        case .quitForever: "quit_forever"
        case .thirtyDays:  "thirty_days"
        case .cutDown:     "cut_down"
        case .none:        nil
        }
    }

    static func toGoal(_ raw: String?) -> Goal? {
        switch raw {
        case "quit_forever": .quitForever
        case "thirty_days":  .thirtyDays
        case "cut_down":     .cutDown
        default:             nil
        }
    }
}
