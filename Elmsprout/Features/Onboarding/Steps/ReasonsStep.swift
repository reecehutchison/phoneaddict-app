//
//  ReasonsStep.swift
//  Elmsprout
//
//  User writes 3 reasons they're quitting. These anchor:
//    1. The pledge (next step) — pledge can quote them
//    2. The home Reasons tab — always one tap from any urge
//    3. The paywall (future) — personalized loss-aversion framing
//
//  Identity-based goals + self-determination theory: reasons in the user's own
//  voice convert better than app-supplied ones. We require 3 (not 1, not 5) —
//  three is the sweet spot for both commitment and friction.
//

import SwiftUI

struct ReasonsStep: View {
    let model: OnboardingFlowModel
    @State private var reasons: [String] = ["", "", ""]
    @FocusState private var focusedField: Int?

    private var trimmedReasons: [String] {
        reasons.map { $0.trimmingCharacters(in: .whitespaces) }
    }

    private var filledCount: Int {
        trimmedReasons.filter { !$0.isEmpty }.count
    }

    private var canContinue: Bool { filledCount >= 3 }

    private let placeholders = [
        "Reclaim my mornings",
        "Sleep better",
        "Be present with people I love"
    ]

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            ScrollView {
                VStack(spacing: 0) {
                    Text("❤️")
                        .font(.system(size: 70))
                        .padding(.top, 8)

                    Text("Why are you doing this?")
                        .font(.elmTitle)
                        .multilineTextAlignment(.center)
                        .padding(.top, 12)
                        .padding(.horizontal, 24)

                    Text("Three reasons, in your own words. You'll see these every time you feel an urge.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)
                        .padding(.horizontal, 32)

                    VStack(spacing: 14) {
                        ForEach(0..<3, id: \.self) { idx in
                            reasonField(idx)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 28)

                    Text("Make them specific. \"I want my attention back\" beats \"I want to be better.\"")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.top, 18)
                        .padding(.horizontal, 32)
                }
                .padding(.bottom, 16)
            }

            OnboardingPrimaryButton(
                title: "Continue",
                isEnabled: canContinue,
                hint: "Write three reasons to continue."
            ) {
                model.answers.reasons = trimmedReasons
                focusedField = nil
                model.next()
            }
        }
        .onAppear {
            // Restore previously typed reasons if user navigated back.
            for (idx, saved) in model.answers.reasons.enumerated() where idx < reasons.count {
                reasons[idx] = saved
            }
        }
        .onDisappear {
            // Persist partial typing even if the user navigates back without tapping
            // Continue — otherwise back-nav silently throws away their work.
            // OnboardingStore.save sanitizes empty entries, so blank slots don't poison
            // future restores.
            model.answers.reasons = trimmedReasons
        }
    }

    private func reasonField(_ idx: Int) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(idx + 1).")
                .font(.elmBodyEmphasis)
                .foregroundStyle(Color.accentColor)
                .frame(width: 24, alignment: .leading)
                .padding(.top, 12)

            TextField(placeholders[idx], text: $reasons[idx], axis: .vertical)
                .font(.elmBody)
                .lineLimit(1...3)
                .padding(12)
                .background(Color.surfaceWarm)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(focusedField == idx ? Color.accentColor : .clear, lineWidth: 1.5)
                )
                .focused($focusedField, equals: idx)
                .submitLabel(idx == 2 ? .done : .next)
                .onSubmit {
                    if idx < 2 {
                        focusedField = idx + 1
                    } else {
                        focusedField = nil
                    }
                }
        }
    }
}

#Preview {
    ReasonsStep(model: OnboardingFlowModel())
}
