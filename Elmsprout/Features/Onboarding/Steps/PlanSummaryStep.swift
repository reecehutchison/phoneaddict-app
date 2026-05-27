//
//  PlanSummaryStep.swift
//  Elmsprout
//
//  Final pre-paywall screen. Shows the personalized plan we "built" and
//  the features that map to the user's answers.
//

import SwiftUI

struct PlanSummaryStep: View {
    let model: OnboardingFlowModel

    private struct Feature: Identifiable {
        let id = UUID()
        let emoji: String
        let title: String
        let body: String
    }

    private var features: [Feature] {
        var out: [Feature] = []

        let plant = model.answers.plantName.trimmingCharacters(in: .whitespaces)
        let goalText: String = {
            switch model.answers.goal {
            case .quitForever: "your forever-quit goal"
            case .thirtyDays: "your 30-day reset"
            case .cutDown: "your cut-down plan"
            case .none: "your recovery goal"
            }
        }()
        out.append(Feature(
            emoji: "🌱",
            title: plant.isEmpty ? "Daily tree growth" : "\(plant) grows with you",
            body: "A living visual of \(goalText). \(plant.isEmpty ? "It grows clean; it chops if you relapse." : "\(plant) grows clean; \(plant) chops if you relapse.")"
        ))

        if let top = model.answers.motivations.first {
            out.append(Feature(
                emoji: "🆘",
                title: "Panic SOS tuned to your triggers",
                body: "When \(top.label.lowercased()) hits, one tap to a tool that fits the moment."
            ))
        } else {
            out.append(Feature(
                emoji: "🆘",
                title: "Panic SOS",
                body: "One-tap craving toolkit: breathing, urge surf, grounding."
            ))
        }

        if let line = model.answers.lineMode {
            out.append(Feature(
                emoji: line.emoji,
                title: "\(line.label) tracking",
                body: line.rule
            ))
        }

        // Echo the reasons the user just wrote — they're the emotional anchor.
        let topReasons = model.answers.reasons
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .prefix(3)
        if !topReasons.isEmpty {
            out.append(Feature(
                emoji: "❤️",
                title: "Your reasons, always one tap away",
                body: topReasons.joined(separator: " · ")
            ))
        } else {
            out.append(Feature(
                emoji: "❤️",
                title: "Your reasons, always one tap away",
                body: "Your reasons for quitting are one tap from any urge."
            ))
        }

        out.append(Feature(
            emoji: "📊",
            title: "Your honest log",
            body: "Every urge resisted, every slip — tracked so you see your actual progress."
        ))

        return out
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            ScrollView {
                VStack(spacing: 0) {
                    Text("🎯")
                        .font(.system(size: 80))
                        .padding(.top, 8)

                    Text("Your plan is ready.")
                        .font(.elmTitle)
                        .multilineTextAlignment(.center)
                        .padding(.top, 12)

                    Text("Built around the way you scroll, your triggers, and your line.")
                        .font(.elmBody)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.top, 10)

                    VStack(spacing: 12) {
                        ForEach(features) { f in
                            featureRow(f)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 28)
                }
            }

            OnboardingPrimaryButton(title: "Start my plan") {
                model.next() // → paywall
            }
        }
    }

    private func featureRow(_ f: Feature) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(f.emoji)
                .font(.system(size: 28))
                .frame(width: 36)
            VStack(alignment: .leading, spacing: 4) {
                Text(f.title)
                    .font(.elmBodyEmphasis)
                Text(f.body)
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

#Preview {
    let m = OnboardingFlowModel()
    m.answers.goal = .thirtyDays
    m.answers.lineMode = .surface
    m.answers.motivations = [.boredom]
    m.answers.reasons = ["Reclaim my mornings", "Read more", "Sleep deeper"]
    return PlanSummaryStep(model: m)
}
