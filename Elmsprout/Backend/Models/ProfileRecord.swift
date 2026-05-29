//
//  ProfileRecord.swift
//  Elmsprout
//
//  Codable mirror of the `profiles` table. Server-side `id` defaults to auth.uid()
//  so we never send it on insert. `created_at` / `updated_at` are server-managed.
//

import Foundation

struct ProfileRecord: Codable {
    let id: UUID?
    var appleEmail: String?
    var displayName: String?
    var pledgeName: String?
    var plantName: String?
    var plantSpecies: String?
    var timezone: String?
    var onboardingCompletedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case appleEmail = "apple_email"
        case displayName = "display_name"
        case pledgeName = "pledge_name"
        case plantName = "plant_name"
        case plantSpecies = "plant_species"
        case timezone
        case onboardingCompletedAt = "onboarding_completed_at"
    }
}
