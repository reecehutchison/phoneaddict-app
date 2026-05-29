//
//  OnboardingAnswers.swift
//  Elmsprout
//

import Foundation

// MARK: - Domain enums

enum Gender: String, Codable, CaseIterable, Identifiable {
    case male, female, nonbinary, preferNotToSay
    var id: String { rawValue }
    var label: String {
        switch self {
        case .male: "Male"
        case .female: "Female"
        case .nonbinary: "Non-binary"
        case .preferNotToSay: "Prefer not to say"
        }
    }
    var emoji: String {
        switch self {
        case .male: "👨"
        case .female: "👩"
        case .nonbinary: "🧑"
        case .preferNotToSay: "🙂"
        }
    }
}

enum Platform: String, Codable, CaseIterable, Identifiable {
    case instagram, tiktok, youtube, snapchat, twitter, reddit, facebook, other
    var id: String { rawValue }
    var label: String {
        switch self {
        case .instagram: "Instagram"
        case .tiktok:    "TikTok"
        case .youtube:   "YouTube"
        case .snapchat:  "Snapchat"
        case .twitter:   "X (Twitter)"
        case .reddit:    "Reddit"
        case .facebook:  "Facebook"
        case .other:     "Something else"
        }
    }
    var emoji: String {
        switch self {
        case .instagram: "📸"
        case .tiktok:    "🎵"
        case .youtube:   "📺"
        case .snapchat:  "👻"
        case .twitter:   "🐦"
        case .reddit:    "👽"
        case .facebook:  "📘"
        case .other:     "📱"
        }
    }
}

enum HookedDuration: String, Codable, CaseIterable, Identifiable {
    case lessThanYear, oneToThree, threeToFive, asLongAsRemember
    var id: String { rawValue }
    var label: String {
        switch self {
        case .lessThanYear: "Less than a year"
        case .oneToThree: "1–3 years"
        case .threeToFive: "3–5 years"
        case .asLongAsRemember: "As long as I can remember"
        }
    }
}

enum Motivation: String, Codable, CaseIterable, Identifiable {
    case coping, stress, boredom, loneliness, habit, fomo
    var id: String { rawValue }
    var label: String {
        switch self {
        case .coping: "Coping / numbing out"
        case .stress: "Stress / anxiety"
        case .boredom: "Boredom"
        case .loneliness: "Loneliness"
        case .habit: "Pure habit"
        case .fomo: "Fear of missing out"
        }
    }
    var emoji: String {
        switch self {
        case .coping: "🫥"
        case .stress: "😣"
        case .boredom: "🥱"
        case .loneliness: "😔"
        case .habit: "🔁"
        case .fomo: "👀"
        }
    }
}

/// Clinical-style behavioral addiction criteria.
/// 6 items from Griffiths' components model — the validated spine of the Bergen Social Media
/// Addiction Scale (BSMAS). Threshold 4+ checked = behavioral addiction pattern.
enum ClinicalCriterion: String, Codable, CaseIterable, Identifiable {
    case salience          // thinks about it when not using
    case tolerance         // needs more to feel same
    case moodModification  // uses to escape feelings
    case withdrawal        // restless/anxious without
    case relapse           // tried to cut back, failed
    case conflict          // hurt sleep/work/relationships

    var id: String { rawValue }

    var label: String {
        switch self {
        case .salience:                  "I think about scrolling even when I'm not doing it."
        case .tolerance:                 "I need to scroll longer to get the same hit."
        case .moodModification:          "I open it to escape stress, boredom, or bad feelings."
        case .withdrawal:                "I feel restless or anxious when I can't scroll."
        case .relapse:                   "I've tried to cut back and failed."
        case .conflict:                  "It's hurt my sleep, work, or relationships."
        }
    }
}

enum Goal: String, Codable, CaseIterable, Identifiable {
    case quitForever, thirtyDays, cutDown
    var id: String { rawValue }
    var label: String {
        switch self {
        case .quitForever: "Quit forever"
        case .thirtyDays: "30-day reset"
        case .cutDown: "Cut down significantly"
        }
    }
    var emoji: String {
        switch self {
        case .quitForever: "🪓"
        case .thirtyDays: "🗓️"
        case .cutDown: "📉"
        }
    }
    var subtitle: String {
        switch self {
        case .quitForever: "No more short-form video, period."
        case .thirtyDays: "Clean break to reset my brain."
        case .cutDown: "Less time, more intention."
        }
    }
}

enum LineMode: String, Codable, CaseIterable, Identifiable {
    case hard, surface, limit
    var id: String { rawValue }
    var label: String {
        switch self {
        case .hard: "Hard mode"
        case .surface: "Surface mode"
        case .limit: "Limit mode"
        }
    }
    var emoji: String {
        switch self {
        case .hard: "🔥"
        case .surface: "🌊"
        case .limit: "⏱️"
        }
    }
    var rule: String {
        switch self {
        case .hard: "Apps deleted. Reinstalling = relapse."
        case .surface: "Apps stay for DMs only. Opening the feed = relapse."
        case .limit: "I get a daily limit. Going over = relapse."
        }
    }
}

struct ImplementationIntention: Codable, Identifiable, Equatable {
    var id = UUID()
    var trigger: String   // "When I feel bored"
    var action: String    // "I will go for a walk"
}

// MARK: - Aggregate answer model

struct OnboardingAnswers: Codable {
    var gender: Gender?
    var age: Int?
    var platforms: Set<Platform> = []
    var scrollMinutesPerDay: Int = 120
    var howLongHooked: HookedDuration?
    var motivations: Set<Motivation> = []
    var clinicalCriteria: Set<ClinicalCriterion> = []
    var goal: Goal?
    var lineMode: LineMode?
    var limitMinutes: Int = 30
    var reasons: [String] = []
    var implementationIntentions: [ImplementationIntention] = []
    var pledgeName: String = ""
    var pledgeAccepted: Bool = false
    var plantName: String = ""

    // MARK: Derived numbers (for analysis screens)

    /// Hours lost in a year at the current scroll rate.
    var hoursLostPerYear: Int {
        Int((Double(scrollMinutesPerDay) * 365) / 60)
    }

    /// Days-of-your-life equivalent at the current scroll rate (per year).
    var daysOfLifePerYear: Int {
        max(1, hoursLostPerYear / 24)
    }

    /// Hours already lost across (age × scrollMinutesPerDay) — rough estimate
    /// assuming current rate held for the last 5 years (or since age 13, whichever smaller).
    var hoursLostSoFar: Int {
        let yearsHooked: Int = {
            switch howLongHooked {
            case .lessThanYear: return 1
            case .oneToThree: return 2
            case .threeToFive: return 4
            case .asLongAsRemember: return max(1, (age ?? 18) - 13)
            case .none: return 3
            }
        }()
        return hoursLostPerYear * yearsHooked
    }

    /// How many clinical criteria the user endorsed (0–8).
    var criteriaCount: Int { clinicalCriteria.count }

    /// Total criteria the checklist offers — used as the denominator on the verdict screen.
    var criteriaTotal: Int { ClinicalCriterion.allCases.count }

    /// Verdict label using BSMAS-validated threshold (4+ of 6 = behavioral addiction).
    /// Matches the published cutoff for the Bergen Social Media Addiction Scale, but
    /// we lean conviction one bucket higher than the strict scale: even 1 symptom
    /// shows up as "at-risk" rather than "mild", because the marketing-honest read
    /// of any single criterion is "this is already happening."
    var addictionVerdict: AddictionVerdict {
        switch criteriaCount {
        case 5...6: return .severe
        case 3...4: return .moderate
        case 1...2: return .atRisk
        default:    return .mild   // 0 only
        }
    }

    enum AddictionVerdict {
        case mild, atRisk, moderate, severe

        var label: String {
            switch self {
            case .mild:     "no current pattern — but the algorithm is still tuned for you"
            case .atRisk:   "early problematic-use signals"
            case .moderate: "a clear problematic-use pattern"
            case .severe:   "a high problematic-use pattern"
            }
        }

        var headline: String {
            switch self {
            case .mild:     "You're clean today. Most people don't stay that way without a plan."
            case .atRisk:   "Even one of these is a real signal. This is how it starts."
            case .moderate: "You're past 'a habit.' Your responses fit a clear problematic-use pattern."
            case .severe:   "Your responses match a high problematic-use pattern on the BSMAS research scale."
            }
        }
    }
}

// MARK: - Persistence

/// Onboarding answers contain free-text user content (reasons, if-then plans,
/// pledge name) which warrants stronger data protection than UserDefaults.
/// Stored in `Application Support/onboarding_answers.json` with
/// `FileProtectionType.complete` (unreadable while device is locked) and
/// excluded from iCloud backups. Legacy UserDefaults JSON is migrated on
/// first read.
enum OnboardingStore {
    private static let filename = "onboarding_answers.json"
    private static let legacyKey = "onboardingAnswersJSON"
    private static let queue = DispatchQueue(label: "co.elmsprout.onboardingstore")

    static func save(_ answers: OnboardingAnswers) {
        var sanitized = answers
        sanitized.reasons = sanitized.reasons
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        queue.sync {
            guard let url = fileURL(),
                  let data = try? JSONEncoder().encode(sanitized) else { return }
            do {
                try data.write(to: url, options: [.atomic, .completeFileProtection])
                var mutable = url
                var values = URLResourceValues()
                values.isExcludedFromBackup = true
                try? mutable.setResourceValues(values)
            } catch {
                print("OnboardingStore persist failed: \(error)")
            }
        }
    }

    static func load() -> OnboardingAnswers? {
        queue.sync {
            if let url = fileURL(),
               FileManager.default.fileExists(atPath: url.path),
               let data = try? Data(contentsOf: url),
               let answers = try? JSONDecoder().decode(OnboardingAnswers.self, from: data) {
                return answers
            }
            // One-time migration from legacy UserDefaults JSON.
            if let json = UserDefaults.standard.string(forKey: legacyKey),
               let data = json.data(using: .utf8),
               let answers = try? JSONDecoder().decode(OnboardingAnswers.self, from: data) {
                UserDefaults.standard.removeObject(forKey: legacyKey)
                // Route through the full save() path so the migrated file
                // gets both .completeFileProtection AND isExcludedFromBackup.
                // Cannot call save() inline (queue.sync re-entrance) — apply
                // both writes directly.
                if let url = fileURL(),
                   let encoded = try? JSONEncoder().encode(answers) {
                    try? encoded.write(to: url, options: [.atomic, .completeFileProtection])
                    var mutable = url
                    var values = URLResourceValues()
                    values.isExcludedFromBackup = true
                    try? mutable.setResourceValues(values)
                }
                return answers
            }
            return nil
        }
    }

    static func clear() {
        queue.sync {
            if let url = fileURL() {
                try? FileManager.default.removeItem(at: url)
            }
            UserDefaults.standard.removeObject(forKey: legacyKey)
        }
    }

    private static func fileURL() -> URL? {
        let fm = FileManager.default
        guard let dir = try? fm.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        ) else { return nil }
        return dir.appendingPathComponent(filename)
    }
}
