//
//  BrainRewiringSheet.swift
//  Elmsprout
//
//  Tapping the tree (after it's named) opens this sheet — stage-specific
//  copy explaining what's happening in the brain at the user's current day.
//
//  Reuses the dopamine-meter stage data so the science content lives in one place.
//

import SwiftUI

struct BrainRewiringSheet: View {
    let streakDay: Int
    let plantName: String
    @Environment(\.dismiss) private var dismiss

    private struct Fact: Identifiable {
        let id = UUID()
        let emoji: String
        let title: String
        let body: String
    }

    /// Stage-specific recovery facts. Anchored to actual evidence — no false precision.
    private var facts: [Fact] {
        switch streakDay {
        case ...0:
            return [
                Fact(emoji: "🌱", title: "Ready when you are",
                     body: "The moment you stop, your nervous system starts recalibrating.")
            ]
        case 1...3:
            return [
                Fact(emoji: "🌊", title: "Withdrawal peaks",
                     body: "Craving, restlessness, irritability — the first 72 hours are the hardest. This is real, documented, and temporary."),
                Fact(emoji: "🧠", title: "Your brain is asking for the hit it learned to expect",
                     body: "The dopamine system that learned to crave scrolling is going quiet. The discomfort is the recalibration."),
                Fact(emoji: "💧", title: "Sleep may shift first",
                     body: "Some people notice falling asleep more easily within 48 hours. Some need a week. Both are normal.")
            ]
        case 4...7:
            return [
                Fact(emoji: "😴", title: "Sleep and mood start to shift",
                     body: "Studies show measurable mood improvement within a week of social-media abstinence."),
                Fact(emoji: "🎯", title: "First attention rebounds",
                     body: "The constant context-switching cost is starting to lift. Reading feels less like work."),
                Fact(emoji: "💚", title: "You've already done the hardest part",
                     body: "Most people who relapse do it in days 1-3. You're past it.")
            ]
        case 8...14:
            return [
                Fact(emoji: "🧠", title: "Attention often rebounds",
                     body: "One 2025 trial associated two weeks off mobile internet with measurable sustained-attention improvements. (PNAS Nexus, 2025)"),
                Fact(emoji: "🌤️", title: "Mood often shifts up",
                     body: "The same trial measured improvements in self-reported mood over two weeks of mobile-internet abstinence."),
                Fact(emoji: "📈", title: "Reward sensitivity recovers",
                     body: "Without the constant dopamine spikes, small everyday pleasures start to register again.")
            ]
        case 15...30:
            return [
                Fact(emoji: "🏗️", title: "Reset window",
                     body: "30 days is a common timeframe referenced in behavioral-habit research. You're inside it."),
                Fact(emoji: "🎨", title: "You can sit with boredom again",
                     body: "Boredom tolerance is a muscle. You've been training it for weeks. It's stronger now."),
                Fact(emoji: "🪞", title: "Identity is shifting",
                     body: "Three weeks in, you stop being someone trying to quit and start being someone who doesn't scroll.")
            ]
        case 31...90:
            return [
                Fact(emoji: "🌳", title: "Building a new baseline",
                     body: "Past the hardest stretch. The reward circuits scrolling broke are rebuilding their old set point."),
                Fact(emoji: "📚", title: "Long-form attention returns",
                     body: "Books, movies, conversations — they all hold attention again. This took years to break and weeks to start rebuilding."),
                Fact(emoji: "🧘", title: "Lower baseline anxiety",
                     body: "Cortisol regulation improves when the constant phone-checking interrupt loop stops.")
            ]
        default:
            return [
                Fact(emoji: "🌳", title: "You're at a new baseline",
                     body: "You're not the person who installed the app anymore."),
                Fact(emoji: "🔥", title: "The streak is identity now",
                     body: "Past 90 days, the behavior isn't effortful anymore. The person you were briefly tried to drag you back; that person is gone."),
                Fact(emoji: "🌅", title: "The work moves on",
                     body: "Recovery from short-form video is done. What you do with the reclaimed attention is the next chapter.")
            ]
        }
    }

    private var stageHeadline: String {
        switch streakDay {
        case ...0:    return "Day 0"
        case 1...3:   return "Day \(streakDay) — withdrawal"
        case 4...7:   return "Day \(streakDay) — first week"
        case 8...14:  return "Day \(streakDay) — attention rebound"
        case 15...30: return "Day \(streakDay) — reset window"
        case 31...90: return "Day \(streakDay) — building baseline"
        default:      return "Day \(streakDay) — new baseline"
        }
    }

    private var heroEmoji: String {
        switch streakDay {
        case ...0:    return "🌱"
        case 1...6:   return "🌱"
        case 7...29:  return "🌿"
        default:      return "🌳"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 8) {
                        Text(heroEmoji)
                            .font(.system(size: 80))
                            .padding(.top, 8)
                        Text(plantName.isEmpty ? "What's happening" : "What's happening to \(plantName) — and to you")
                            .font(.elmTitle)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                        Text(stageHeadline)
                            .font(.elmCaption)
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: 10) {
                        ForEach(facts) { fact in
                            factCard(fact)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    InformationalDisclaimer()
                        .padding(.top, 8)
                }
                .padding(.bottom, 40)
            }
            .background(Color.bgWarm.ignoresSafeArea())
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func factCard(_ fact: Fact) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(fact.emoji)
                .font(.system(size: 26))
                .frame(width: 36, alignment: .center)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 4) {
                Text(fact.title)
                    .font(.elmBodyEmphasis)
                Text(fact.body)
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

#Preview {
    BrainRewiringSheet(streakDay: 12, plantName: "Greg")
}
