//
//  EventStore.swift
//  Elmsprout
//
//  Event-level history for the Log tab. Three streams:
//    - RelapseEvent: written when the user confirms "I slipped"
//    - UrgeEvent:    written when the user completes a Panic flow resolution
//    - MoodEvent:    written when the user logs daily mood
//
//  Storage: protected files in Application Support — NOT UserDefaults.
//  Rationale: relapse reflections and urge notes are free-text recovery data,
//  which warrants FileProtectionType.complete (encrypted at rest while device
//  is locked) and excludeFromBackup (keep out of iCloud). UserDefaults .plist
//  has weaker data protection class and lands in backups by default.
//
//  Public API is unchanged from the previous UserDefaults-backed version, so
//  feature code (RelapseSheet, PanicView, HomeView, LogView) doesn't change.
//  First read on launch migrates any legacy UserDefaults JSON automatically.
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
    let halt: String?
    let tool: String?
    let rating: Int?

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
    let rating: Int
    let streakDay: Int

    init(id: UUID = UUID(), date: Date = .now, rating: Int, streakDay: Int) {
        self.id = id
        self.date = date
        self.rating = rating
        self.streakDay = streakDay
    }
}

// MARK: - Store

enum EventStore {
    private static let queue = DispatchQueue(label: "co.elmsprout.eventstore")

    // Legacy UserDefaults keys — only read for one-time migration into the protected file.
    private enum LegacyKey {
        static let relapses = "relapseEventsJSON"
        static let urges    = "urgeEventsJSON"
        static let moods    = "moodEventsJSON"
    }

    private enum Filename {
        static let relapses = "relapse_events.json"
        static let urges    = "urge_events.json"
        static let moods    = "mood_events.json"
    }

    // MARK: Relapses

    static func appendRelapse(_ event: RelapseEvent) {
        queue.sync {
            var all = loadRelapsesUnsafe()
            all.append(event)
            persistFile(all, filename: Filename.relapses)
        }
    }

    static func loadRelapses() -> [RelapseEvent] {
        queue.sync { loadRelapsesUnsafe() }
    }

    static func replaceRelapses(_ events: [RelapseEvent]) {
        queue.sync { persistFile(events, filename: Filename.relapses) }
    }

    private static func loadRelapsesUnsafe() -> [RelapseEvent] {
        if let fromFile: [RelapseEvent] = loadFile(filename: Filename.relapses) {
            return fromFile
        }
        // One-time migration from the old UserDefaults JSON, if present.
        if let legacy = loadLegacy(LegacyKey.relapses, as: [RelapseEvent].self) {
            persistFile(legacy, filename: Filename.relapses)
            UserDefaults.standard.removeObject(forKey: LegacyKey.relapses)
            return legacy
        }
        return []
    }

    // MARK: Urges

    static func appendUrge(_ event: UrgeEvent) {
        queue.sync {
            var all = loadUrgesUnsafe()
            all.append(event)
            persistFile(all, filename: Filename.urges)
        }
    }

    static func loadUrges() -> [UrgeEvent] {
        queue.sync { loadUrgesUnsafe() }
    }

    static func replaceUrges(_ events: [UrgeEvent]) {
        queue.sync { persistFile(events, filename: Filename.urges) }
    }

    private static func loadUrgesUnsafe() -> [UrgeEvent] {
        if let fromFile: [UrgeEvent] = loadFile(filename: Filename.urges) {
            return fromFile
        }
        if let legacy = loadLegacy(LegacyKey.urges, as: [UrgeEvent].self) {
            persistFile(legacy, filename: Filename.urges)
            UserDefaults.standard.removeObject(forKey: LegacyKey.urges)
            return legacy
        }
        return []
    }

    // MARK: Moods

    static func appendMood(_ event: MoodEvent) {
        queue.sync {
            var all = loadMoodsUnsafe()
            all.append(event)
            persistFile(all, filename: Filename.moods)
        }
    }

    static func loadMoods() -> [MoodEvent] {
        queue.sync { loadMoodsUnsafe() }
    }

    static func replaceMoods(_ events: [MoodEvent]) {
        queue.sync { persistFile(events, filename: Filename.moods) }
    }

    private static func loadMoodsUnsafe() -> [MoodEvent] {
        if let fromFile: [MoodEvent] = loadFile(filename: Filename.moods) {
            return fromFile
        }
        if let legacy = loadLegacy(LegacyKey.moods, as: [MoodEvent].self) {
            persistFile(legacy, filename: Filename.moods)
            UserDefaults.standard.removeObject(forKey: LegacyKey.moods)
            return legacy
        }
        return []
    }

    static func hasLoggedMoodToday() -> Bool {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        return loadMoods().contains { cal.startOfDay(for: $0.date) == today }
    }

    // MARK: Reset

    static func clear() {
        queue.sync {
            for name in [Filename.relapses, Filename.urges, Filename.moods] {
                if let url = fileURL(filename: name) {
                    try? FileManager.default.removeItem(at: url)
                }
            }
            for key in [LegacyKey.relapses, LegacyKey.urges, LegacyKey.moods] {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
    }

    // MARK: - File helpers

    private static func fileURL(filename: String) -> URL? {
        let fm = FileManager.default
        guard let dir = try? fm.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        ) else { return nil }
        return dir.appendingPathComponent(filename)
    }

    private static func loadFile<T: Decodable>(filename: String) -> [T]? {
        guard let url = fileURL(filename: filename),
              FileManager.default.fileExists(atPath: url.path),
              let data = try? Data(contentsOf: url),
              let arr = try? JSONDecoder().decode([T].self, from: data) else {
            return nil
        }
        return arr
    }

    private static func persistFile<T: Encodable>(_ value: [T], filename: String) {
        guard let url = fileURL(filename: filename),
              let data = try? JSONEncoder().encode(value) else { return }
        do {
            try data.write(to: url, options: [.atomic, .completeFileProtection])
            var mutable = url
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try? mutable.setResourceValues(values)
        } catch {
            print("EventStore persist failed: \(error)")
        }
    }

    private static func loadLegacy<T: Decodable>(_ key: String, as type: [T].Type) -> [T]? {
        guard let json = UserDefaults.standard.string(forKey: key),
              let data = json.data(using: .utf8),
              let arr = try? JSONDecoder().decode([T].self, from: data) else {
            return nil
        }
        return arr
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
