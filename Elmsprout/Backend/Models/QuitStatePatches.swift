//
//  QuitStatePatches.swift
//  Elmsprout
//
//  Small Encodable payloads for partial updates to `quit_state`. Each struct
//  uses snake_case property names so the synthesized Codable matches the
//  column names directly — keeps the JSON sent over the wire tiny.
//

import Foundation

struct UrgesResistedPatch: Codable {
    let urges_resisted: Int
}

struct LastPledgePatch: Codable {
    let last_pledge_date: Date
    let pledge_streak_days: Int
}

struct RelapsePatch: Codable {
    let quit_start_date: Date
    let relapse_count: Int
    let last_relapse_date: Date
    let last_relapse_streak_days: Int
    let urges_resisted: Int      // reset to 0 on relapse — tree died
    let pledge_streak_days: Int  // reset to 0 on relapse
}

struct LineModeLimitPatch: Codable {
    let line_mode: String
    let daily_limit_minutes: Int?
}
