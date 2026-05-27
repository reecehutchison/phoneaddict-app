//
//  DailyPledgeSheet.swift
//  Elmsprout
//
//  First app open of the day. The daily-ritual surface that gives users
//  a reason to open Elmsprout on Day 12 when nothing's wrong.
//
//  One-tap recommit ritual borrowed from I Am Sober's pledge mechanic —
//  but tied to the user's specific line (Hard/Surface/Limit), their pledge name,
//  and their plant. So it's an Elmsprout-flavored version, not a copy.
//

import SwiftUI

struct DailyPledgeSheet: View {
    let streakDay: Int
    let plantName: String
    let onCommit: () -> Void

    @Environment(\.dismiss) private var dismiss

    // Loaded once in .onAppear instead of recomputed on every body render
    // (OnboardingStore.load() JSON-decodes UserDefaults — way too expensive
    // to call from a computed property hit by every animation frame).
    @State private var answers: OnboardingAnswers = OnboardingAnswers()

    private var lineRule: String {
        answers.lineMode?.rule ?? "I won't scroll today."
    }

    private var lineEmoji: String {
        answers.lineMode?.emoji ?? "🔥"
    }

    private var pledgeName: String {
        let name = answers.pledgeName.trimmingCharacters(in: .whitespaces)
        return name.isEmpty ? "" : name
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("☀️")
                .font(.system(size: 64))
                .padding(.bottom, 12)

            Text("Day \(streakDay)")
                .font(.elmHero)
                .padding(.bottom, 4)

            Text(pledgeName.isEmpty ? "Today's pledge" : "Today's pledge, \(pledgeName).")
                .font(.elmSubtitle)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    Text(lineEmoji)
                        .font(.system(size: 26))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("I hold my line today")
                            .font(.elmBodyEmphasis)
                        Text(lineRule)
                            .font(.elmCaption)
                            .foregroundStyle(.secondary)
                    }
                }

                Divider()

                if !plantName.isEmpty {
                    HStack(alignment: .top, spacing: 12) {
                        Text("🌱")
                            .font(.system(size: 26))
                        VStack(alignment: .leading, spacing: 4) {
                            Text("I grow \(plantName) one more day")
                                .font(.elmBodyEmphasis)
                            Text("The streak only matters because the days add up.")
                                .font(.elmCaption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Divider()
                }

                HStack(alignment: .top, spacing: 12) {
                    Text("🛡️")
                        .font(.system(size: 26))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("If the urge comes, I open the panic button")
                            .font(.elmBodyEmphasis)
                        Text("Not the feed. The button.")
                            .font(.elmCaption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.surfaceWarm)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 24)
            .padding(.top, 28)

            Spacer()

            Button {
                onCommit()
                dismiss()
            } label: {
                Text("I commit")
                    .font(.elmButton)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(
            LinearGradient(
                colors: [Color.softSky.opacity(0.4), Color.bgWarm, Color.warmPeach.opacity(0.1)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .onAppear {
            answers = OnboardingStore.load() ?? OnboardingAnswers()
        }
    }
}

#Preview {
    DailyPledgeSheet(streakDay: 12, plantName: "Greg", onCommit: {})
}
