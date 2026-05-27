//
//  MoodCorrelationChart.swift
//  Elmsprout
//
//  Shows the user their own data: mood rating plotted against streak day.
//  This is the "proof it's working" surface that powers the testimonial
//  format ("Day 47, mood up 60%"). Appears once the user has ≥3 entries.
//

import SwiftUI
import Charts

struct MoodCorrelationChart: View {
    let moods: [MoodEvent]

    private var earliestStreakDay: Int { moods.map(\.streakDay).min() ?? 1 }
    private var latestStreakDay: Int { moods.map(\.streakDay).max() ?? 1 }

    /// Average of the first 3 and last 3 entries for the "your mood is up X%" line.
    private var averageEarly: Double {
        let early = Array(moods.prefix(3))
        guard !early.isEmpty else { return 0 }
        return Double(early.map(\.rating).reduce(0, +)) / Double(early.count)
    }

    private var averageLate: Double {
        let late = Array(moods.suffix(3))
        guard !late.isEmpty else { return 0 }
        return Double(late.map(\.rating).reduce(0, +)) / Double(late.count)
    }

    private var deltaCopy: String? {
        guard moods.count >= 4 else { return nil }
        let delta = averageLate - averageEarly
        if delta >= 0.5 {
            let pct = Int((delta / 5.0) * 100)
            return "Mood up \(pct)% since you started."
        } else if delta <= -0.5 {
            return "Mood dipped recently. Sit with it — it usually passes."
        } else {
            return "Mood holding steady so far."
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Mood × clean days")
                        .font(.elmCardTitle)
                    Text("Your daily logs, plotted against your streak.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            Chart {
                ForEach(moods) { m in
                    PointMark(
                        x: .value("Day", m.streakDay),
                        y: .value("Mood", m.rating)
                    )
                    .foregroundStyle(Color.brandSprout)
                    .symbolSize(80)
                }

                if moods.count >= 2 {
                    ForEach(moods) { m in
                        LineMark(
                            x: .value("Day", m.streakDay),
                            y: .value("Mood", m.rating)
                        )
                        .foregroundStyle(Color.brandSprout.opacity(0.45))
                        .interpolationMethod(.catmullRom)
                    }
                }
            }
            .chartYScale(domain: 1...5)
            .chartYAxis {
                AxisMarks(values: [1, 3, 5]) { value in
                    AxisValueLabel {
                        if let i = value.as(Int.self) {
                            Text(emojiForRating(i))
                                .font(.system(size: 14))
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let d = value.as(Int.self) {
                            Text("Day \(d)").font(.elmCaption)
                        }
                    }
                }
            }
            .frame(height: 180)
            .padding(.top, 8)

            if let delta = deltaCopy {
                HStack(spacing: 8) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .foregroundStyle(Color.brandSprout)
                    Text(delta)
                        .font(.elmCaption)
                        .foregroundStyle(.primary)
                }
                .padding(.top, 4)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func emojiForRating(_ r: Int) -> String {
        switch r {
        case 1: "😣"
        case 2: "😟"
        case 3: "😐"
        case 4: "🙂"
        case 5: "😌"
        default: "·"
        }
    }
}

#Preview {
    let sample: [MoodEvent] = [
        MoodEvent(date: .now.addingTimeInterval(-86400 * 7), rating: 2, streakDay: 1),
        MoodEvent(date: .now.addingTimeInterval(-86400 * 5), rating: 3, streakDay: 3),
        MoodEvent(date: .now.addingTimeInterval(-86400 * 3), rating: 4, streakDay: 5),
        MoodEvent(date: .now.addingTimeInterval(-86400), rating: 4, streakDay: 7),
        MoodEvent(date: .now, rating: 5, streakDay: 8)
    ]
    return MoodCorrelationChart(moods: sample)
        .padding()
}
