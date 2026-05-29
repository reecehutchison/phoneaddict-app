//
//  OnboardingAnswersRecord.swift
//  Elmsprout
//
//  Codable mirror of `onboarding_answers`. JSONB columns are encoded as
//  arrays/objects — PostgREST passes them through as-is.
//

import Foundation

struct OnboardingAnswersRecord: Codable {
    var gender: String?
    var age: Int?
    var platforms: [String]
    var howLongHooked: String?
    var motivations: [String]
    var clinicalCriteria: [String]
    var reasons: [String]
    var implementationIntentions: [IntentionPayload]
    var pledgeAccepted: Bool

    struct IntentionPayload: Codable {
        var id: UUID
        var trigger: String
        var action: String
    }

    enum CodingKeys: String, CodingKey {
        case gender
        case age
        case platforms
        case howLongHooked = "how_long_hooked"
        case motivations
        case clinicalCriteria = "clinical_criteria"
        case reasons
        case implementationIntentions = "implementation_intentions"
        case pledgeAccepted = "pledge_accepted"
    }

    init(from answers: OnboardingAnswers) {
        self.gender = answers.gender?.rawValue
        self.age = answers.age
        self.platforms = answers.platforms.map(\.rawValue).sorted()
        self.howLongHooked = answers.howLongHooked?.rawValue
        self.motivations = answers.motivations.map(\.rawValue).sorted()
        self.clinicalCriteria = answers.clinicalCriteria.map(\.rawValue).sorted()
        self.reasons = answers.reasons
        self.implementationIntentions = answers.implementationIntentions.map {
            IntentionPayload(id: $0.id, trigger: $0.trigger, action: $0.action)
        }
        self.pledgeAccepted = answers.pledgeAccepted
    }

    /// Reconstruct a local OnboardingAnswers from a fetched record.
    /// Fields not stored remotely (plantName, pledgeName, scrollMinutesPerDay,
    /// limitMinutes, goal, lineMode) come from the matching QuitStateRecord
    /// or ProfileRecord — caller wires them in.
    func toOnboardingAnswers() -> OnboardingAnswers {
        var a = OnboardingAnswers()
        a.gender = gender.flatMap(Gender.init(rawValue:))
        a.age = age
        a.platforms = Set(platforms.compactMap(Platform.init(rawValue:)))
        a.howLongHooked = howLongHooked.flatMap(HookedDuration.init(rawValue:))
        a.motivations = Set(motivations.compactMap(Motivation.init(rawValue:)))
        a.clinicalCriteria = Set(clinicalCriteria.compactMap(ClinicalCriterion.init(rawValue:)))
        a.reasons = reasons
        a.implementationIntentions = implementationIntentions.map {
            ImplementationIntention(id: $0.id, trigger: $0.trigger, action: $0.action)
        }
        a.pledgeAccepted = pledgeAccepted
        return a
    }
}
