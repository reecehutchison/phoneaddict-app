//
//  PledgeStep.swift
//  Elmsprout
//
//  The signed commitment. Highest-leverage psychological device in the flow.
//

import SwiftUI

struct PledgeStep: View {
    let model: OnboardingFlowModel
    @State private var name: String = ""
    @State private var accepted: Bool = false
    @FocusState private var nameFocused: Bool

    private var canContinue: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && accepted
    }

    private var lineRuleText: String {
        model.answers.lineMode?.rule ?? "I will hold my line."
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
                    Text("📜")
                        .font(.system(size: 70))
                        .padding(.top, 8)

                    Text("Sign your pledge")
                        .font(.elmTitle)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)

                    Text("This is a promise to yourself. It matters.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                        .padding(.top, 6)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("I, \(name.isEmpty ? "____" : name), commit to quitting short-form video.")
                            .font(.elmBodyEmphasis)

                        Text("My rule: \(lineRuleText)")
                            .font(.elmBody)
                            .foregroundStyle(.secondary)

                        Text("I will open Elmsprout when I feel an urge. If I relapse, I will be honest, log it, and start over — not give up.")
                            .font(.elmBody)
                            .foregroundStyle(.secondary)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.surfaceWarm)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 24)
                    .padding(.top, 24)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Sign with your name")
                            .font(.elmCaption)
                            .foregroundStyle(.secondary)
                        TextField("First name or what you go by", text: $name)
                            .font(.elmBodyEmphasis)
                            .padding(14)
                            .background(Color.surfaceWarm)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(nameFocused ? Color.accentColor : .clear, lineWidth: 1.5)
                            )
                            .focused($nameFocused)
                            .submitLabel(.done)
                            .onSubmit { nameFocused = false }
                            // Note: no .toolbar(.keyboard) — requires a NavigationStack
                            // ancestor to render, and OnboardingView is a bare ZStack.
                            // Return key + tap-outside-to-dismiss are wired and sufficient.
                        Text("Just so you see your name on the pledge above.")
                            .font(.elmCaption)
                            .foregroundStyle(.secondary.opacity(0.8))
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)

                    Button {
                        accepted.toggle()
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(Color.primary.opacity(accepted ? 0 : 0.3), lineWidth: 1.5)
                                    .frame(width: 22, height: 22)
                                if accepted {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(Color.accentColor)
                                        .frame(width: 22, height: 22)
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(.white)
                                }
                            }
                            Text("I commit to this pledge.")
                                .font(.elmBodyEmphasis)
                                .foregroundStyle(.primary)
                            Spacer()
                        }
                        .padding(14)
                        .background(Color.surfaceWarm)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 24)
                    .padding(.top, 14)
                    .sensoryFeedback(.selection, trigger: accepted)
                }
            }

            // Hide the bottom CTA while the keyboard is up — when you tap into the
            // name field the button used to ride up above the keyboard and look
            // awkward. Now: keyboard up = button hidden, keyboard down (tap Done
            // on the toolbar or tap outside) = button reappears in place.
            if !nameFocused {
                OnboardingPrimaryButton(
                    title: "Sign and continue",
                    isEnabled: canContinue,
                    hint: "Type your name and check the box."
                ) {
                    model.answers.pledgeName = name.trimmingCharacters(in: .whitespaces)
                    model.answers.pledgeAccepted = accepted
                    model.next()
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: nameFocused)
        // NOTE: intentionally NOT applying .ignoresSafeArea(.keyboard) here — that
        // prevented the ScrollView from auto-scrolling the TextField above the
        // keyboard, so the user couldn't see what they were typing. The bottom
        // CTA is already hidden via the `if !nameFocused` guard above, so we don't
        // need keyboard-avoidance suppression to keep it from "floating up."
        .onAppear {
            name = model.answers.pledgeName
            accepted = model.answers.pledgeAccepted
            // Intentionally NOT auto-focusing the signature field — let the user
            // read the pledge first, then tap the field when they're ready to sign.
        }
    }
}

#Preview {
    let m = OnboardingFlowModel()
    m.answers.lineMode = .surface
    return PledgeStep(model: m)
}
