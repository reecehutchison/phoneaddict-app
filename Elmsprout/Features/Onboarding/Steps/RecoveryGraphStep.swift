//
//  RecoveryGraphStep.swift
//  Elmsprout
//
//  Two-line chart contrasting "with Elmsprout" vs. "without."
//  Static, hand-tuned data — shape matters more than precision.
//

import SwiftUI
import Charts

struct RecoveryGraphStep: View {
    let model: OnboardingFlowModel

    private struct Point: Identifiable {
        let id = UUID()
        let day: Int
        let value: Double
        let series: String
    }

    private var points: [Point] {
        // "Without" stays flat low. "With" climbs from ~10 to ~95 over 90 days.
        var out: [Point] = []
        for day in stride(from: 0, through: 90, by: 5) {
            let withApp = 10 + 85 * sigmoid(Double(day) / 90)
            let without = 12 + Double.random(in: -3...3)
            out.append(Point(day: day, value: withApp, series: "With Elmsprout"))
            out.append(Point(day: day, value: without, series: "Without"))
        }
        return out
    }

    private func sigmoid(_ x: Double) -> Double {
        let z = (x - 0.4) * 8
        return 1 / (1 + Foundation.exp(-z))
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            VStack(spacing: 8) {
                Text("Brain rewiring over 90 days")
                    .font(.elmSubtitle)
                    .multilineTextAlignment(.center)
                Text("Your dopamine system actually heals — with the right support.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            .padding(.top, 16)
            .padding(.horizontal, 24)

            Chart {
                ForEach(points) { p in
                    LineMark(
                        x: .value("Day", p.day),
                        y: .value("Score", p.value)
                    )
                    .foregroundStyle(by: .value("Series", p.series))
                    .interpolationMethod(.catmullRom)
                    .lineStyle(StrokeStyle(lineWidth: 3))
                }
            }
            .chartForegroundStyleScale([
                "With Elmsprout": Color.brandSprout,
                "Without": Color.primary.opacity(0.35)
            ])
            .chartYScale(domain: 0...100)
            .chartXAxis {
                AxisMarks(values: [0, 30, 60, 90]) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let day = value.as(Int.self) {
                            Text("Day \(day)").font(.elmCaption)
                        }
                    }
                }
            }
            .chartYAxis(.hidden)
            .frame(height: 240)
            .padding(.horizontal, 24)
            .padding(.top, 24)

            HStack(spacing: 24) {
                legendDot(color: Color.brandSprout, label: "With Elmsprout")
                legendDot(color: Color.primary.opacity(0.35), label: "Without")
            }
            .padding(.top, 12)

            Spacer()

            OnboardingPrimaryButton(title: "Continue") {
                model.next()
            }
        }
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(label).font(.elmCaption).foregroundStyle(.secondary)
        }
    }
}

#Preview {
    RecoveryGraphStep(model: OnboardingFlowModel())
}
