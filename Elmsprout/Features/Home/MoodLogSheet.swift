//
//  MoodLogSheet.swift
//  Elmsprout
//
//  Daily mood capture popup. Fires once per day on first home open
//  (after the AM pledge, if both are needed). Same daily-ritual pattern
//  as DailyPledgeSheet — quick tap, dismisses.
//

import SwiftUI

struct MoodLogSheet: View {
    let streakDay: Int
    let onLogged: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var picked: Int?

    private let options: [(rating: Int, emoji: String, label: String)] = [
        (1, "😣", "Rough"),
        (2, "😟", "Low"),
        (3, "😐", "Okay"),
        (4, "🙂", "Good"),
        (5, "😌", "Great")
    ]

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("🌤️")
                .font(.system(size: 64))
                .padding(.bottom, 12)

            Text("How are you feeling?")
                .font(.elmTitle)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            Text("One tap. We'll chart it against your clean days.")
                .font(.elmCaption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 10)

            HStack(spacing: 8) {
                ForEach(options, id: \.rating) { opt in
                    Button {
                        picked = opt.rating
                    } label: {
                        VStack(spacing: 6) {
                            Text(opt.emoji)
                                .font(.system(size: 38))
                                .opacity(picked == nil || picked == opt.rating ? 1.0 : 0.35)
                            Text(opt.label)
                                .font(.elmCaption)
                                .foregroundStyle(picked == opt.rating ? Color.accentColor : .secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            picked == opt.rating
                                ? Color.accentColor.opacity(0.10)
                                : Color.clear
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 32)
            .sensoryFeedback(.selection, trigger: picked)

            Spacer()

            VStack(spacing: 10) {
                Button {
                    commit()
                } label: {
                    Text("Log it")
                        .font(.elmButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(picked == nil ? Color.gray.opacity(0.4) : Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(picked == nil)

                Button {
                    dismiss()
                } label: {
                    Text("Skip for today")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 6)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
            .animation(.easeInOut(duration: 0.2), value: picked)
        }
        .background(
            LinearGradient(
                colors: [Color.softSky.opacity(0.4), Color.bgWarm],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }

    private func commit() {
        guard let rating = picked else { return }
        let event = MoodEvent(rating: rating, streakDay: streakDay)
        EventStore.appendMood(event)
        Task { await SyncService.shared.logMoodEvent(event) }
        onLogged()
        dismiss()
    }
}

#Preview {
    MoodLogSheet(streakDay: 12, onLogged: {})
}
