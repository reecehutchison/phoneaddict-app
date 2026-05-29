//
//  EditLineSheet.swift
//  Elmsprout
//

import SwiftUI

struct EditLineSheet: View {
    @Binding var answers: OnboardingAnswers
    @Environment(\.dismiss) private var dismiss
    @State private var selected: LineMode?
    @State private var limitMinutes: Double = 30

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Text("Define what counts as a relapse. You can change this anytime.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.top, 8)

                    VStack(spacing: 12) {
                        ForEach(LineMode.allCases) { option in
                            OnboardingChoiceCard(
                                emoji: option.emoji,
                                title: option.label,
                                subtitle: option.rule,
                                isSelected: selected == option
                            ) {
                                selected = option
                            }
                        }

                        if selected == .limit {
                            limitSlider
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                    .padding(.horizontal, 24)
                    .animation(.easeInOut(duration: 0.25), value: selected)
                }
                .padding(.bottom, 40)
            }
            .background(Color.bgWarm.ignoresSafeArea())
            .navigationTitle("Edit line")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(selected == nil)
                        .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            selected = answers.lineMode
            limitMinutes = Double(answers.limitMinutes)
        }
    }

    private var limitSlider: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Daily limit")
                    .font(.elmBodyEmphasis)
                Spacer()
                Text("\(Int(limitMinutes)) min")
                    .font(.elmBodyEmphasis)
                    .foregroundStyle(Color.accentColor)
                    .contentTransition(.numericText())
            }
            Slider(value: $limitMinutes, in: 5...120, step: 5)
                .tint(Color.brandSprout)
        }
        .padding(16)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func save() {
        guard let selected else { return }
        answers.lineMode = selected
        if selected == .limit {
            answers.limitMinutes = Int(limitMinutes)
        }
        OnboardingStore.save(answers)
        let snapshot = answers
        let linePatch = LineModeLimitPatch(
            line_mode: selected.rawValue,
            daily_limit_minutes: selected == .limit ? Int(limitMinutes) : nil
        )
        Task {
            await SyncService.shared.pushOnboarding(snapshot)
            await SyncService.shared.patchQuitState(linePatch)
        }
        dismiss()
    }
}

#Preview {
    EditLineSheet(answers: .constant({
        var a = OnboardingAnswers()
        a.lineMode = .surface
        return a
    }()))
}
