//
//  MoodEventRecord.swift
//  Elmsprout
//

import Foundation

struct MoodEventRecord: Codable {
    let id: UUID
    let loggedAt: Date
    var rating: Int
    var streakDay: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case loggedAt = "logged_at"
        case rating
        case streakDay = "streak_day"
    }

    init(from event: MoodEvent) {
        self.id = event.id
        self.loggedAt = event.date
        self.rating = event.rating
        self.streakDay = event.streakDay
    }

    func toMoodEvent() -> MoodEvent {
        MoodEvent(id: id, date: loggedAt, rating: rating, streakDay: streakDay ?? 0)
    }
}
