//
//  LogView.swift
//  Elmsprout
//

import SwiftUI

struct LogView: View {
    @AppStorage("quitStartDate") private var quitStartDate: Double = 0
    @AppStorage("urgesResisted") private var urgesResisted: Int = 0
    @AppStorage("relapseCount") private var relapseCount: Int = 0
    @AppStorage("lastRelapseStreakDays") private var lastRelapseStreakDays: Int = 0

    @State private var relapses: [RelapseEvent] = []
    @State private var urges: [UrgeEvent] = []
    @State private var moods: [MoodEvent] = []
    @State private var dailyScrollMinutes: Int = 120
    @State private var activityFilter: ActivityFilter = .all

    enum ActivityFilter: String, CaseIterable, Identifiable {
        case all, slips, urges, moods
        var id: String { rawValue }
        var label: String {
            switch self {
            case .all:    "All"
            case .slips:  "Slips"
            case .urges:  "Urges"
            case .moods:  "Moods"
            }
        }
    }

    private struct Milestone {
        let day: Int
        let emoji: String
    }

    private let milestones: [Milestone] = [
        .init(day: 1, emoji: "🌱"),
        .init(day: 3, emoji: "🌿"),
        .init(day: 7, emoji: "🪴"),
        .init(day: 14, emoji: "🌳"),
        .init(day: 30, emoji: "🌲"),
        .init(day: 60, emoji: "🎍"),
        .init(day: 90, emoji: "🏆"),
        .init(day: 180, emoji: "🌟"),
        .init(day: 365, emoji: "👑")
    ]

    private var streakDay: Int { StreakStage.streakDay(quitStartDateRaw: quitStartDate) }

    /// Longest streak ever — current streak vs. every past relapse's broken streak.
    /// Reads the full relapse history (not just the most-recent event) so streaks
    /// further back aren't lost when newer, shorter relapses overwrite the
    /// `lastRelapseStreakDays` @AppStorage key.
    private var longestStreak: Int {
        let pastBest = relapses.map(\.streakDaysBroken).max() ?? 0
        return max(streakDay, pastBest)
    }

    private var reclaimedMinutes: Int {
        StreakStage.reclaimedMinutes(streakDay: streakDay, dailyScrollMinutes: dailyScrollMinutes)
    }

    private var reclaimedDisplay: String {
        let h = reclaimedMinutes / 60
        let m = reclaimedMinutes % 60
        if h == 0 { return "\(m) min" }
        if m == 0 { return "\(h) hr" }
        return "\(h)h \(m)m"
    }

    private var reclaimedComparison: String {
        let h = reclaimedMinutes / 60
        switch h {
        case 0: return "Day one — already not scrolling."
        case 1..<3: return "About a movie's worth of your life back."
        case 3..<10: return "Like a whole novel you could have read."
        case 10..<24: return "A full workday returned to you."
        case 24..<72: return "A weekend you got back."
        case 72..<168: return "An entire week of waking hours."
        default: return "Weeks of life reclaimed."
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                header
                DopamineRecoveryMeter(streakDay: streakDay)
                statsGrid
                reclaimedCard
                moodSection
                milestonesSection
                activitySection
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 40)
        }
        .background(
            LinearGradient(
                colors: [Color.softSky.opacity(0.35), Color.bgWarm],
                startPoint: .top,
                endPoint: .center
            )
            .ignoresSafeArea()
        )
        .onAppear(perform: reload)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Your log")
                    .font(.elmTitle)
                Text("The numbers behind the streak.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            StatTile(emoji: "🔥", value: "\(streakDay)", label: "Current streak")
            StatTile(emoji: "🏆", value: "\(longestStreak)", label: "Longest streak")
            StatTile(emoji: "🛡️", value: "\(urgesResisted)", label: "Urges resisted")
            StatTile(emoji: "🪓", value: "\(relapseCount)", label: "Relapses")
        }
    }

    private var reclaimedCard: some View {
        HStack(alignment: .center, spacing: 14) {
            Text("⏳")
                .font(.system(size: 44))
            VStack(alignment: .leading, spacing: 4) {
                Text(reclaimedDisplay)
                    .font(.elmCardTitle)
                    .foregroundStyle(.primary)
                Text("reclaimed from scrolling")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                Text(reclaimedComparison)
                    .font(.elmCaption)
                    .foregroundStyle(Color.brandSprout)
                    .padding(.top, 2)
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.brandSprout.opacity(0.2), lineWidth: 1)
        )
    }

    private var moodSection: some View {
        VStack(spacing: 12) {
            MoodLogCard(streakDay: streakDay) {
                moods = EventStore.loadMoods()
            }
            if moods.count >= 3 {
                MoodCorrelationChart(moods: moods)
            } else if !moods.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .foregroundStyle(.secondary)
                    Text("Log \(3 - moods.count) more mood\(3 - moods.count == 1 ? "" : "s") to see your trend.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(14)
                .background(Color.surfaceWarm)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var milestonesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Milestones")
                        .font(.elmCardTitle)
                    Text("Unlocks as your streak grows.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
                spacing: 18
            ) {
                ForEach(milestones, id: \.day) { m in
                    MilestoneBadge(day: m.day, emoji: m.emoji, currentStreak: streakDay)
                }
            }
            .padding(20)
            .background(Color.surfaceWarm)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    // MARK: - Activity timeline

    private var allEvents: [TimelineEntry] {
        let r = relapses.map { TimelineEntry.relapse($0) }
        let u = urges.map { TimelineEntry.urge($0) }
        let m = moods.map { TimelineEntry.mood($0) }
        return (r + u + m).sorted { $0.date > $1.date }
    }

    private var filteredEvents: [TimelineEntry] {
        switch activityFilter {
        case .all:    return allEvents
        case .slips:  return allEvents.filter { if case .relapse = $0 { return true } else { return false } }
        case .urges:  return allEvents.filter { if case .urge = $0 { return true } else { return false } }
        case .moods:  return allEvents.filter { if case .mood = $0 { return true } else { return false } }
        }
    }

    @ViewBuilder
    private var activitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Activity")
                        .font(.elmCardTitle)
                    Text("Every urge resisted. Every slip. The honest record.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            Picker("Filter", selection: $activityFilter) {
                ForEach(ActivityFilter.allCases) { f in
                    Text(f.label).tag(f)
                }
            }
            .pickerStyle(.segmented)

            if filteredEvents.isEmpty {
                activityEmptyState
            } else {
                VStack(spacing: 10) {
                    ForEach(filteredEvents) { entry in
                        timelineRow(entry)
                    }
                }
            }
        }
    }

    private var activityEmptyState: some View {
        HStack(spacing: 14) {
            Text("📓")
                .font(.system(size: 36))
            VStack(alignment: .leading, spacing: 4) {
                Text("No activity yet")
                    .font(.elmBodyEmphasis)
                Text("Resist an urge or log a slip — events show up here.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder
    private func timelineRow(_ entry: TimelineEntry) -> some View {
        switch entry {
        case .urge(let u):
            urgeRow(u)
        case .relapse(let r):
            relapseRow(r)
        case .mood(let m):
            moodRow(m)
        }
    }

    private func moodRow(_ m: MoodEvent) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.softSky.opacity(0.5))
                    .frame(width: 40, height: 40)
                Text(ratingEmoji(m.rating))
                    .font(.system(size: 20))
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Mood logged")
                        .font(.elmBodyEmphasis)
                    Spacer()
                    Text(formattedRelative(m.date))
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }

                Text("\(moodLabel(m.rating)) · Day \(m.streakDay)")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func moodLabel(_ rating: Int) -> String {
        switch rating {
        case 1: "Rough"
        case 2: "Low"
        case 3: "Okay"
        case 4: "Good"
        case 5: "Great"
        default: "Logged"
        }
    }

    private func urgeRow(_ u: UrgeEvent) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.brandSprout.opacity(0.18))
                    .frame(width: 40, height: 40)
                Text("🛡️")
                    .font(.system(size: 20))
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Urge resisted")
                        .font(.elmBodyEmphasis)
                    Spacer()
                    Text(formattedRelative(u.date))
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }

                let parts = urgeDetailParts(u)
                if !parts.isEmpty {
                    Text(parts.joined(separator: " · "))
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }

                if let rating = u.rating {
                    Text("Felt \(ratingEmoji(rating)) after")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary.opacity(0.85))
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func relapseRow(_ r: RelapseEvent) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.warmPeach.opacity(0.30))
                    .frame(width: 40, height: 40)
                Text("🪓")
                    .font(.system(size: 20))
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Slipped")
                        .font(.elmBodyEmphasis)
                    Spacer()
                    Text(formattedRelative(r.date))
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }

                Text("\(r.triggerEmoji) \(r.triggerDisplay) · \(r.streakDaysBroken)-day streak ended")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)

                if let reflection = r.reflectionDisplay {
                    Text("Plan: \(reflection)")
                        .font(.elmCaption)
                        .italic()
                        .foregroundStyle(.secondary.opacity(0.85))
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Helpers

    private func urgeDetailParts(_ u: UrgeEvent) -> [String] {
        var parts: [String] = []
        if let halt = u.haltDisplay, let emoji = u.haltEmoji {
            parts.append("\(emoji) \(halt)")
        }
        if let tool = u.toolDisplay {
            parts.append(tool)
        }
        return parts
    }

    private func ratingEmoji(_ value: Int) -> String {
        switch value {
        case 1: "😣"
        case 2: "😟"
        case 3: "😐"
        case 4: "🙂"
        case 5: "😌"
        default: "·"
        }
    }

    private func formattedRelative(_ date: Date) -> String {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .short
        return f.localizedString(for: date, relativeTo: .now)
    }

    private func reload() {
        relapses = EventStore.loadRelapses()
        urges = EventStore.loadUrges()
        moods = EventStore.loadMoods()
        dailyScrollMinutes = OnboardingStore.load()?.scrollMinutesPerDay ?? 120
    }

    // MARK: - Timeline entry

    private enum TimelineEntry: Identifiable {
        case urge(UrgeEvent)
        case relapse(RelapseEvent)
        case mood(MoodEvent)

        var id: UUID {
            switch self {
            case .urge(let u): u.id
            case .relapse(let r): r.id
            case .mood(let m): m.id
            }
        }

        var date: Date {
            switch self {
            case .urge(let u): u.date
            case .relapse(let r): r.date
            case .mood(let m): m.date
            }
        }
    }
}

#Preview {
    LogView()
}
