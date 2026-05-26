//
//  ResolutionStep.swift
//  Elmsprout
//

import SwiftUI

struct ResolutionStep: View {
    let model: PanicFlowModel
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("quitStartDate") private var quitStartDate: Double = Date().timeIntervalSince1970
    // Reads the just-incremented value written by PanicView's onFinish handler
    @AppStorage("urgesResisted") private var urgesResisted: Int = 0

    @State private var rating: Int?
    @State private var hasBounced = false
    @State private var shakeTrigger: Int = 0

    private var streakDay: Int {
        let calendar = Calendar.current
        let startDay = calendar.startOfDay(for: Date(timeIntervalSince1970: quitStartDate))
        let today = calendar.startOfDay(for: .now)
        let elapsed = calendar.dateComponents([.day], from: startDay, to: today).day ?? 0
        return elapsed + 1
    }

    // TODO: replace with onboarding-captured dailyScrollMinutes when available
    private var hoursSaved: Int {
        let dailyScrollMinutes = 90  // conservative placeholder
        return (streakDay * dailyScrollMinutes) / 60
    }

    private struct Accomplishment {
        let headline: String
        let subtitle: String
    }

    private var accomplishment: Accomplishment {
        // urgesResisted is incremented BEFORE this view appears, so the count includes the current resist
        let resisted = max(1, urgesResisted)

        switch streakDay {
        case 1...3:
            return Accomplishment(
                headline: "You resisted.",
                subtitle: "You've now practiced saying \"no\" \(resisted) time\(resisted == 1 ? "" : "s"). Each one strengthens the circuit."
            )
        case 4...7:
            return Accomplishment(
                headline: "You saved your \(streakDay)-day streak.",
                subtitle: "Your dopamine baseline is recovering."
            )
        case 8...14:
            return Accomplishment(
                headline: "\(resisted) urges resisted so far.",
                subtitle: "You're becoming someone who chooses growth over compulsion."
            )
        case 15...29:
            return Accomplishment(
                headline: "About \(hoursSaved) hours saved from scrolling.",
                subtitle: "Your prefrontal cortex is strengthening — the brain region that says \"no.\""
            )
        default:
            return Accomplishment(
                headline: "\(streakDay)-day streak. \(resisted) urges resisted.",
                subtitle: "You've rebuilt pathways short-form video broke."
            )
        }
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(Color.brandSprout)
                .symbolEffect(.bounce, value: hasBounced)

            VStack(spacing: 12) {
                Text(accomplishment.headline)
                    .font(.elmTitle)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                Text(accomplishment.subtitle)
                    .font(.elmBody)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            Spacer()

            VStack(spacing: 12) {
                Text("How are you feeling now?")
                    .font(.elmBodyEmphasis)
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    ForEach(1...5, id: \.self) { value in
                        Button {
                            rating = value
                            model.postRating = value
                        } label: {
                            Text(emoji(for: value))
                                .font(.system(size: 36))
                                .opacity(rating == nil || rating == value ? 1.0 : 0.4)
                        }
                        .accessibilityLabel("Rating \(value) out of 5")
                    }
                }
            }

            Spacer()

            VStack(spacing: 10) {
                Button {
                    if rating == nil {
                        shakeTrigger += 1
                    } else {
                        onFinish()
                    }
                } label: {
                    Text("Back to home")
                        .font(.elmButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(rating == nil ? Color.gray.opacity(0.4) : Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .phaseAnimator([0, -8, 8, -6, 6, -3, 3, 0], trigger: shakeTrigger) { content, offset in
                    content.offset(x: offset)
                } animation: { _ in
                    .easeInOut(duration: 0.06)
                }

                Text("Pick how you're feeling.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .opacity(rating == nil ? 1 : 0)
            }
            .animation(.easeInOut(duration: 0.2), value: rating)
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .onAppear {
            if !reduceMotion {
                hasBounced.toggle()
            }
        }
        .sensoryFeedback(.success, trigger: model.currentStep == .resolution)
        .sensoryFeedback(.selection, trigger: rating)
        .sensoryFeedback(.warning, trigger: shakeTrigger)
    }

    private func emoji(for value: Int) -> String {
        switch value {
        case 1: "😣"
        case 2: "😟"
        case 3: "😐"
        case 4: "🙂"
        case 5: "😌"
        default: "?"
        }
    }
}

#Preview {
    ResolutionStep(model: PanicFlowModel(), onFinish: {})
}
