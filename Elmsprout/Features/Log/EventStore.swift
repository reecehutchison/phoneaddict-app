//
//  EventStore.swift
//  Elmsprout
//
//  Event-level history for the Log tab. Two streams:
//    - RelapseEvent: written when the user confirms "I slipped"
//    - UrgeEvent:    written when the user completes a Panic flow resolution
//
//  Persisted as JSON arrays in UserDefaults. v1.1 may migrate to SwiftData.
//

import Foundation

// MARK: - Event types

struct RelapseEvent: Codable, Identifiable {
    let id: UUID
    let date: Date
    let trigger: String      // RelapseFlowModel.Trigger.rawValue (or "" if none picked)
    let reflection: String   // RelapseFlowModel.Reflection.rawValue (or "")
    let streakDaysBroken: Int

    init(id: UUID = UUID(), date: Date = .now, trigger: String, reflection: String, streakDaysBroken: Int) {
        self.id = id
        self.date = date
        self.trigger = trigger
        self.reflection = reflection
        self.streakDaysBroken = streakDaysBroken
    }
}

struct UrgeEvent: Codable, Identifiable {
    let id: UUID
    let date: Date
    let halt: String?        // PanicFlowModel.HALT.rawValue
    let tool: String?        // PanicFlowModel.Tool.rawValue
    let rating: Int?         // 1-5 post-resolution rating

    init(id: UUID = UUID(), date: Date = .now, halt: String?, tool: String?, rating: Int?) {
        self.id = id
        self.date = date
        self.halt = halt
        self.tool = tool
        self.rating = rating
    }
}

struct MoodEvent: Codable, Identifiable {
    let id: UUID
    let date: Date
    let rating: Int          // 1-5 (😣 😟 😐 🙂 😌)
    let streakDay: Int       // captured at log time so we can correlate later

    init(id: UUID = UUID(), date: Date = .now, rating: Int, streakDay: Int) {
        self.id = id
        self.date = date
        self.rating = rating
        self.streakDay = streakDay
    }
}

// MARK: - Store

enum EventStore {
    private static let relapsesKey = "relapseEventsJSON"
    private static let urgesKey = "urgeEventsJSON"
    private static let moodsKey = "moodEventsJSON"

    /// Serial queue so concurrent appends don't lose events.
    /// (Read-modify-write into UserDefaults is otherwise a classic lost-update.)
    private static let queue = DispatchQueue(label: "co.elmsprout.eventstore")

    // MARK: Relapses

    static func appendRelapse(_ event: RelapseEvent) {
        queue.sync {
            var all = loadRelapsesUnsafe()
            all.append(event)
            persist(all, key: relapsesKey)
        }
    }

    static func loadRelapses() -> [RelapseEvent] {
        queue.sync { loadRelapsesUnsafe() }
    }

    private static func loadRelapsesUnsafe() -> [RelapseEvent] {
        load(key: relapsesKey, as: [RelapseEvent].self) ?? []
    }

    // MARK: Urges

    static func appendUrge(_ event: UrgeEvent) {
        queue.sync {
            var all = loadUrgesUnsafe()
            all.append(event)
            persist(all, key: urgesKey)
        }
    }

    static func loadUrges() -> [UrgeEvent] {
        queue.sync { loadUrgesUnsafe() }
    }

    private static func loadUrgesUnsafe() -> [UrgeEvent] {
        load(key: urgesKey, as: [UrgeEvent].self) ?? []
    }

    // MARK: Moods

    static func appendMood(_ event: MoodEvent) {
        queue.sync {
            var all = loadMoodsUnsafe()
            all.append(event)
            persist(all, key: moodsKey)
        }
    }

    static func loadMoods() -> [MoodEvent] {
        queue.sync { loadMoodsUnsafe() }
    }

    private static func loadMoodsUnsafe() -> [MoodEvent] {
        load(key: moodsKey, as: [MoodEvent].self) ?? []
    }

    /// True if the user has already logged a mood today (calendar day, not 24h).
    static func hasLoggedMoodToday() -> Bool {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        return loadMoods().contains { cal.startOfDay(for: $0.date) == today }
    }

    // MARK: Reset

    static func clear() {
        UserDefaults.standard.removeObject(forKey: relapsesKey)
        UserDefaults.standard.removeObject(forKey: urgesKey)
        UserDefaults.standard.removeObject(forKey: moodsKey)
    }

    // MARK: Internals

    private static func persist<T: Codable>(_ value: T, key: String) {
        guard let data = try? JSONEncoder().encode(value),
              let json = String(data: data, encoding: .utf8) else { return }
        UserDefaults.standard.set(json, forKey: key)
    }

    private static func load<T: Codable>(key: String, as type: T.Type) -> T? {
        guard let json = UserDefaults.standard.string(forKey: key),
              let data = json.data(using: .utf8),
              let value = try? JSONDecoder().decode(T.self, from: data) else {
            return nil
        }
        return value
    }
}

// MARK: - Display helpers

extension RelapseEvent {
    var triggerDisplay: String {
        guard !trigger.isEmpty, let t = RelapseFlowModel.Trigger(rawValue: trigger) else { return "Unspecified" }
        return t.label
    }

    var triggerEmoji: String {
        guard !trigger.isEmpty, let t = RelapseFlowModel.Trigger(rawValue: trigger) else { return "🪓" }
        return t.emoji
    }

    var reflectionDisplay: String? {
        guard !reflection.isEmpty, let r = RelapseFlowModel.Reflection(rawValue: reflection) else { return nil }
        return r.label
    }
}

extension UrgeEvent {
    var haltDisplay: String? {
        guard let halt, let h = PanicFlowModel.HALT(rawValue: halt) else { return nil }
        return h.label
    }

    var haltEmoji: String? {
        guard let halt, let h = PanicFlowModel.HALT(rawValue: halt) else { return nil }
        return h.emoji
    }

    var toolDisplay: String? {
        guard let tool, let t = PanicFlowModel.Tool(rawValue: tool) else { return nil }
        switch t {
        case .urgeSurf:    return "Urge surf"
        case .moveBody:    return "Move body"
        case .coldWater:   return "Cold water"
        case .reachOut:    return "Reach out"
        case .grounding:   return "Grounding"
        case .readReasons: return "Read reasons"
        case .wallPush:    return "Wall push"
        }
    }
}
