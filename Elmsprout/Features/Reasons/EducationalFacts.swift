//
//  EducationalFacts.swift
//  Elmsprout
//
//  Curated, citation-verified facts about short-form video harms.
//  Every cite was sanity-checked via web search before shipping.
//

import Foundation

struct EducationalFact: Identifiable {
    let id = UUID()
    let emoji: String
    let body: String
    let citation: String
}

enum EducationalFacts {
    static let all: [EducationalFact] = [
        EducationalFact(
            emoji: "🧠",
            body: "\"Brain rot\" was Oxford's 2024 Word of the Year. Usage rose 230% as short-form video took over.",
            citation: "Oxford University Press, 2024"
        ),
        EducationalFact(
            emoji: "🎰",
            body: "The variable-reward feed is the same mechanism slot machines use. Both hijack the dopamine system.",
            citation: "Brown University Public Health Journal, 2021"
        ),
        EducationalFact(
            emoji: "📉",
            body: "In a controlled experiment, TikTok specifically impaired prospective memory. Twitter and YouTube didn't.",
            citation: "Chiossi et al., ACM CHI 2023"
        ),
        EducationalFact(
            emoji: "🔬",
            body: "MRI scans show enlarged volume in the orbitofrontal cortex and cerebellum of heavy short-video users.",
            citation: "Tianjin Normal University, NeuroImage 2025"
        ),
        EducationalFact(
            emoji: "⏪",
            body: "Two weeks off the mobile internet improved attention and mood more than antidepressants typically do.",
            citation: "Castro et al., PNAS Nexus 2025"
        ),
        EducationalFact(
            emoji: "🌤️",
            body: "Just one week off social media measurably improved well-being, depression, and anxiety in a controlled trial.",
            citation: "University of Bath, Cyberpsychology 2022"
        ),
        EducationalFact(
            emoji: "😴",
            body: "Short-video addiction directly accounted for 62% of the hit to sleep quality in a study of 1,629 adolescents.",
            citation: "Zhang et al., BMC Psychology 2024"
        ),
        EducationalFact(
            emoji: "⚡",
            body: "EEG shows reduced frontal theta in heavy short-video users — the brain region behind impulse control.",
            citation: "Frontiers in Human Neuroscience, 2024"
        ),
        EducationalFact(
            emoji: "⏳",
            body: "Average TikTok user spends ~58 min/day. Over a year that's ~15 full days of waking life — gone.",
            citation: "DataReportal, Digital 2024"
        )
    ]

    /// Strongest 3 facts for the onboarding carousel — trimmed from 5 to reduce drop-off
    /// (long carousels are conversion black holes). Picked the most quotable:
    /// cultural anchor → mechanism → hope.
    static let carouselSelection: [EducationalFact] = [
        all[0], // Oxford brain rot
        all[1], // Brown slot machine
        all[4], // PNAS Nexus recovery
    ]
}
