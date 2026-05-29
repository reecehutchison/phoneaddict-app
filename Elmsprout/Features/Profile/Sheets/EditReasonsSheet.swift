//
//  EditReasonsSheet.swift
//  Elmsprout
//

import SwiftUI

struct EditReasonsSheet: View {
    @Binding var answers: OnboardingAnswers
    @Environment(\.dismiss) private var dismiss
    @State private var draft: [String] = Array(repeating: "", count: 5)
    @FocusState private var focusedIndex: Int?

    private var nonEmptyCount: Int {
        draft.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Why you're quitting")
                            .font(.elmCardTitle)
                        Text("Write the reasons you'll want to remember every time you feel an urge. Short and specific beats long.")
                            .font(.elmCaption)
                            .foregroundStyle(.secondary)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Examples:")
                                .font(.elmCaption)
                                .foregroundStyle(.secondary)
                            Text("• Reclaim my mornings\n• Be present with my kids\n• Read more, scroll less\n• Sleep deeper")
                                .font(.elmCaption)
                                .foregroundStyle(.secondary.opacity(0.85))
                                .padding(.leading, 4)
                        }
                        .padding(.top, 6)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color.surfaceWarm)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 24)
                    .padding(.top, 8)

                    VStack(spacing: 10) {
                        ForEach(0..<5, id: \.self) { idx in
                            reasonRow(index: idx)
                        }
                    }
                    .padding(.horizontal, 24)

                    Text("\(nonEmptyCount) of 3 minimum")
                        .font(.elmCaption)
                        .foregroundStyle(nonEmptyCount >= 3 ? Color.brandSprout : .secondary)
                        .padding(.top, 4)
                }
                .padding(.bottom, 40)
            }
            .scrollIndicators(.visible)
            .background(Color.bgWarm.ignoresSafeArea())
            .navigationTitle("Edit reasons")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(nonEmptyCount < 3)
                        .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            let existing = answers.reasons
            draft = (0..<5).map { idx in idx < existing.count ? existing[idx] : "" }
            // Auto-focus the first empty slot so the keyboard opens immediately.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                focusedIndex = draft.firstIndex { $0.isEmpty } ?? 0
            }
        }
    }

    private func reasonRow(index: Int) -> some View {
        HStack(spacing: 12) {
            Text("\(index + 1)")
                .font(.elmBodyEmphasis)
                .foregroundStyle(Color.accentColor)
                .frame(width: 24)

            TextField(
                index < 3 ? "Required" : "Optional",
                text: Binding(
                    get: { draft[index] },
                    set: { draft[index] = $0 }
                ),
                axis: .vertical
            )
            .font(.elmBody)
            .focused($focusedIndex, equals: index)
            .lineLimit(1...3)
        }
        .padding(14)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(focusedIndex == index ? Color.accentColor : .clear, lineWidth: 1.5)
        )
    }

    private func save() {
        let cleaned = draft
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        guard cleaned.count >= 3 else { return }
        answers.reasons = cleaned
        OnboardingStore.save(answers)
        let snapshot = answers
        Task { await SyncService.shared.pushOnboarding(snapshot) }
        dismiss()
    }
}

#Preview {
    EditReasonsSheet(answers: .constant({
        var a = OnboardingAnswers()
        a.reasons = ["Reclaim my mornings", "Read more", "Sleep deeper"]
        return a
    }()))
}
