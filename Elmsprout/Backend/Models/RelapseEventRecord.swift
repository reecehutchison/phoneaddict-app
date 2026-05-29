//
//  RelapseEventRecord.swift
//  Elmsprout
//
//  Codable mirror of `relapse_events`. Client supplies the UUID `id` so retries
//  are idempotent (ON CONFLICT (id) DO NOTHING on the server side).
//

import Foundation

struct RelapseEventRecord: Codable {
    let id: UUID
    let occurredAt: Date
    var trigger: String?
    var reflection: String?
    var streakDaysBroken: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case occurredAt = "occurred_at"
        case trigger
        case reflection
        case streakDaysBroken = "streak_days_broken"
    }

    init(from event: RelapseEvent) {
        self.id = event.id
        self.occurredAt = event.date
        self.trigger = event.trigger.isEmpty ? nil : event.trigger
        self.reflection = event.reflection.isEmpty ? nil : event.reflection
        self.streakDaysBroken = event.streakDaysBroken
    }

    func toRelapseEvent() -> RelapseEvent {
        RelapseEvent(
            id: id,
            date: occurredAt,
            trigger: trigger ?? "",
            reflection: reflection ?? "",
            streakDaysBroken: streakDaysBroken ?? 0
        )
    }
}
