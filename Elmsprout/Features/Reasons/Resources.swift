//
//  Resources.swift
//  Elmsprout
//
//  Curated finite list of FREE external content for short-form video quitters.
//  No paid books, no Amazon. Only podcasts, talks, articles, communities.
//
//  Opens via SFSafariViewController so YouTube/Reddit never launches the native app
//  (which would expose the user back to the algorithms they're quitting).
//

import Foundation

enum ResourceKind: String, Codable {
    case podcast, video, article, community

    var emoji: String {
        switch self {
        case .podcast:   "🎧"
        case .video:     "📺"
        case .article:   "📰"
        case .community: "👥"
        }
    }
}

struct Resource: Identifiable {
    let id = UUID()
    let kind: ResourceKind
    let title: String
    let author: String
    let why: String
    let timeCost: String
    let url: String
}

enum Resources {
    /// Free resources only. Stable homepage URLs — no fragile deep links.
    static let all: [Resource] = [
        Resource(
            kind: .video,
            title: "How a handful of tech companies control billions of minds",
            author: "Tristan Harris — TED",
            why: "The foundational lecture on attention hijacking. Short and devastating.",
            timeCost: "17 min watch",
            url: "https://www.ted.com/search?q=tristan+harris+handful+of+tech+companies"
        ),
        Resource(
            kind: .video,
            title: "Why our screens make us less happy",
            author: "Adam Alter — TED",
            why: "A 9-minute primer on what screens actually do to mood.",
            timeCost: "9 min watch",
            url: "https://www.ted.com/search?q=adam+alter+screens+less+happy"
        ),
        Resource(
            kind: .podcast,
            title: "Huberman Lab",
            author: "Andrew Huberman",
            why: "The dopamine + focus episodes are foundational neuroscience for anyone rebuilding attention.",
            timeCost: "Free podcast",
            url: "https://www.hubermanlab.com"
        ),
        Resource(
            kind: .podcast,
            title: "Deep Questions",
            author: "Cal Newport",
            why: "Calm, practical, no hype. The Digital Minimalism Q&A episodes especially.",
            timeCost: "Free podcast",
            url: "https://www.calnewport.com/podcast"
        ),
        Resource(
            kind: .video,
            title: "HealthyGamerGG",
            author: "Dr. K",
            why: "A psychiatrist who speaks the language of people stuck in tech-induced compulsion.",
            timeCost: "Free YouTube channel",
            url: "https://www.youtube.com/results?search_query=healthygamergg+short+form+content"
        ),
        Resource(
            kind: .article,
            title: "Cal Newport's blog",
            author: "Cal Newport",
            why: "Free essays on digital minimalism, deep work, and attention. Best free writing on this topic.",
            timeCost: "Free essays",
            url: "https://www.calnewport.com/blog"
        ),
        Resource(
            kind: .article,
            title: "Center for Humane Technology",
            author: "Tristan Harris, Aza Raskin",
            why: "Free articles and tools from the people who first named the attention crisis.",
            timeCost: "Free articles",
            url: "https://www.humanetech.com"
        ),
        Resource(
            kind: .community,
            title: "r/nosurf",
            author: "Reddit",
            why: "Read the wiki, not the feed. Honest stories from people quitting infinite scroll.",
            timeCost: "Read wiki only",
            url: "https://www.reddit.com/r/nosurf/wiki/index"
        )
    ]
}
