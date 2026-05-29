//
//  MoodLogCard.swift
//  Elmsprout
//
//  One-tap daily mood capture. Emoji row, no typing. Once tapped, the card
//  collapses into a "Logged ✓" state for the rest of the day.
//
//  Powers the mood/clean-day correlation chart in the Log tab.
//

import SwiftUI

struct MoodLogCard: View {
    let streakDay: Int
    let onLogged: () -> Void

    @State private var alreadyLoggedToday: Bool = false
    @State private var justLoggedRating: Int?
    @State private var animateChecked: Bool = false

    private let options: [(rating: Int, emoji: String)] = [
        (1, "😣"),
        (2, "😟"),
        (3, "😐"),
        (4, "🙂"),
        (5, "😌")
    ]

    var body: some View {
        VStack(spacing: 10) {
            if alreadyLoggedToday {
                loggedState
            } else {
                pickerState
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.primary.opacity(0.05), lineWidth: 0.5)
        )
        .onAppear {
            alreadyLoggedToday = EventStore.hasLoggedMoodToday()
        }
    }

    private var pickerState: some View {
        VStack(spacing: 8) {
            HStack {
                Text("How are you feeling today?")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            HStack(spacing: 12) {
                ForEach(options, id: \.rating) { opt in
                    Button {
                        logMood(opt.rating)
                    } label: {
                        Text(opt.emoji)
                            .font(.system(size: 32))
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)
                }
            }
            .sensoryFeedback(.selection, trigger: justLoggedRating)
        }
    }

    private var loggedState: some View {
        HStack(spacing: 10) {
            Text(emojiForLastLog())
                .font(.system(size: 24))
            Text("Logged for today")
                .font(.elmCaption)
                .foregroundStyle(.secondary)
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color.brandSprout)
                .symbolEffect(.bounce, value: animateChecked)
        }
    }

    private func logMood(_ rating: Int) {
        let event = MoodEvent(rating: rating, streakDay: streakDay)
        EventStore.appendMood(event)
        Task { await SyncService.shared.logMoodEvent(event) }
        justLoggedRating = rating
        alreadyLoggedToday = true
        animateChecked.toggle()
        onLogged()
    }

    private func emojiForLastLog() -> String {
        let today = Calendar.current.startOfDay(for: .now)
        if let last = EventStore.loadMoods()
            .filter({ Calendar.current.startOfDay(for: $0.date) == today })
            .last,
           let match = options.first(where: { $0.rating == last.rating }) {
            return match.emoji
        }
        return "✅"
    }
}

#Preview {
    MoodLogCard(streakDay: 12, onLogged: {})
}
