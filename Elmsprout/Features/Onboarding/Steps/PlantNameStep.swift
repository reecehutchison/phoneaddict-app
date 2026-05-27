//
//  PlantNameStep.swift
//  Elmsprout
//
//  User names their plant before the paywall. The endowment effect:
//  once it's "Greg the sprout," abandoning the streak feels like
//  killing Greg specifically. Same psych device Tamagotchi exploited.
//
//  Mirrors the in-app NamePlantSheet (used after relapse on the home
//  screen), but lives in onboarding so the very first plant is named
//  before the user ever sees the home screen — empty-name fallback
//  copy is then never rendered for paying users.
//

import SwiftUI

struct PlantNameStep: View {
    let model: OnboardingFlowModel
    @State private var name: String = ""
    @FocusState private var focused: Bool

    private let suggestions = ["Greg", "Sage", "Pip", "Olive", "Maple", "Basil", "Rosie", "Fern"]

    private var trimmed: String { name.trimmingCharacters(in: .whitespaces) }
    private var canContinue: Bool { !trimmed.isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(
                progressIndex: model.currentStep.progressIndex,
                total: OnboardingFlowModel.Step.visibleStepCount,
                onBack: { model.back() }
            )

            ScrollView {
                VStack(spacing: 0) {
                    Image("PlantStage1")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 180)
                        .padding(.top, 4)

                    Text("Name your plant")
                        .font(.elmTitle)
                        .padding(.top, 4)

                    Text("Once named, it stays with you until it dies.\nName it well.")
                        .font(.elmBody)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 10)
                        .padding(.horizontal, 32)

                    TextField("e.g. Greg", text: $name)
                        .font(.elmTitle)
                        .multilineTextAlignment(.center)
                        .focused($focused)
                        .padding(.vertical, 16)
                        .background(Color.surfaceWarm)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .padding(.horizontal, 24)
                        .padding(.top, 24)
                        .submitLabel(.done)
                        .onSubmit { commitIfReady() }

                    if name.isEmpty {
                        VStack(spacing: 10) {
                            Text("Or try one of these:")
                                .font(.elmCaption)
                                .foregroundStyle(.secondary)

                            FlexibleLayout(spacing: 8) {
                                ForEach(suggestions, id: \.self) { s in
                                    Button { name = s } label: {
                                        Text(s)
                                            .font(.elmCaption)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(Color.brandSprout.opacity(0.18))
                                            .clipShape(Capsule())
                                            .foregroundStyle(.primary)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.top, 20)
                        .padding(.horizontal, 24)
                    }
                }
                .padding(.bottom, 16)
            }

            OnboardingPrimaryButton(
                title: "This is my plant",
                isEnabled: canContinue,
                hint: "Pick a name to continue."
            ) {
                commitIfReady()
            }
        }
        .onAppear {
            // Restore previous entry if user navigated back; otherwise prefill from any
            // earlier in-app naming (defensive — onboarding's the first place named).
            if name.isEmpty { name = model.answers.plantName }
            focused = name.isEmpty
        }
    }

    private func commitIfReady() {
        guard canContinue else { return }
        model.answers.plantName = trimmed
        focused = false
        model.next()
    }
}

#Preview {
    PlantNameStep(model: OnboardingFlowModel())
}
