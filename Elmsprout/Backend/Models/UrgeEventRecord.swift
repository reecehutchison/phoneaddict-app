//
//  UrgeEventRecord.swift
//  Elmsprout
//

import Foundation

struct UrgeEventRecord: Codable {
    let id: UUID
    let loggedAt: Date
    var halt: String?
    var tool: String?
    var rating: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case loggedAt = "logged_at"
        case halt
        case tool
        case rating
    }

    init(from event: UrgeEvent) {
        self.id = event.id
        self.loggedAt = event.date
        self.halt = event.halt
        self.tool = event.tool
        self.rating = event.rating
    }

    func toUrgeEvent() -> UrgeEvent {
        UrgeEvent(id: id, date: loggedAt, halt: halt, tool: tool, rating: rating)
    }
}
