//
//  DopamineRecoveryMeter.swift
//  Elmsprout
//
//  Science-honest recovery visualization. The curve is front-loaded
//  (1 - exp(-day/14)) to mirror what the literature actually shows:
//  fast early subjective gains, asymptotic approach to a new baseline.
//
//  Cap at 90 days. After that, the visual stays full and the label
//  switches to "New baseline." We deliberately avoid:
//    - Percentage numerals ("47% recovered") — false precision, no scan measures this
//    - "Dopamine reset complete" — there is no reset event
//    - Receptor-level claims — not measured for short-form video
//
//  What we DO claim:
//    - Withdrawal peak in days 1–3 (documented)
//    - Attention rebound by day 14 (PNAS Nexus 2025 RCT)
//    - 30 days is the minimum clinical consensus window
//

import SwiftUI

struct DopamineRecoveryMeter: View {
    let streakDay: Int

    private struct Stage {
        let label: String
        let microcopy: String
    }

    /// Maps current streak day to the right messaging anchored to actual evidence.
    private var stage: Stage {
        switch streakDay {
        case ...0:    return Stage(label: "Day zero",          microcopy: "Tap below when you're ready to start.")
        case 1...3:   return Stage(label: "Withdrawal peak",    microcopy: "Craving and restlessness peak in the first 72 hours. It's real. It passes.")
        case 4...7:   return Stage(label: "First week clear",   microcopy: "Sleep and mood usually start to shift here. Hold the line.")
        case 8...14:  return Stage(label: "Attention rebound",  microcopy: "Controlled trials show sustained attention measurably improving by now.")
        case 15...30: return Stage(label: "Reset window",       microcopy: "A common timeframe referenced in behavioral-habit research.")
        case 31...90: return Stage(label: "Building baseline",  microcopy: "Past the hardest stretch. You're rebuilding what scrolling broke.")
        default:      return Stage(label: "New baseline",       microcopy: "You're not the person who installed the app anymore.")
        }
    }

    /// Linear position-in-time. Day 1 = 1/90 ≈ 1.1%, Day 45 = 50%, Day 90 = 100%.
    /// We label stages with science-backed copy below, so the ring itself reads
    /// as honest progress through the 90-day window — not a fake "% recovered."
    private var progress: Double {
        guard streakDay > 0 else { return 0 }
        return min(1.0, Double(streakDay) / 90.0)
    }

    private var dayCapDisplay: Int {
        min(streakDay, 90)
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Reward system recalibrating")
                        .font(.elmCardTitle)
                    Text("Your nervous system, not a brain scan.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.04), lineWidth: 10)
                    .frame(width: 160, height: 160)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        Color.brandSprout,
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .frame(width: 160, height: 160)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.6), value: progress)

                VStack(spacing: 2) {
                    Text("Day")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                    Text("\(dayCapDisplay)")
                        .font(.elmHero)
                        .contentTransition(.numericText())
                    if streakDay <= 90 {
                        Text("of 90")
                            .font(.elmCaption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("+ past 90")
                            .font(.elmCaption)
                            .foregroundStyle(Color.brandSprout)
                    }
                }
            }
            .padding(.vertical, 4)

            VStack(spacing: 6) {
                Text(stage.label)
                    .font(.elmBodyEmphasis)
                    .foregroundStyle(.primary)
                Text(stage.microcopy)
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 8)

            InformationalDisclaimer()
                .padding(.top, 4)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.brandSprout.opacity(0.15), lineWidth: 1)
        )
    }
}

#Preview {
    VStack(spacing: 16) {
        DopamineRecoveryMeter(streakDay: 1)
        DopamineRecoveryMeter(streakDay: 14)
        DopamineRecoveryMeter(streakDay: 95)
    }
    .padding()
}
