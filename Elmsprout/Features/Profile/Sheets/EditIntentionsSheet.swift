//
//  EditIntentionsSheet.swift
//  Elmsprout
//

import SwiftUI

struct EditIntentionsSheet: View {
    @Binding var answers: OnboardingAnswers
    @Environment(\.dismiss) private var dismiss
    @State private var rows: [ImplementationIntention] = []
    @FocusState private var focused: UUID?

    private var validCount: Int {
        rows.filter {
            !$0.trigger.trimmingCharacters(in: .whitespaces).isEmpty
            && !$0.action.trimmingCharacters(in: .whitespaces).isEmpty
        }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("If-then plans")
                            .font(.elmCardTitle)
                        Text("Pre-decide what you'll do when the urge hits. The more specific, the better it works.")
                            .font(.elmCaption)
                            .foregroundStyle(.secondary)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Example:")
                                .font(.elmCaption)
                                .foregroundStyle(.secondary)
                            Text("When I feel bored → I'll do 10 pushups\nWhen I'm in bed reaching for my phone → I'll read instead")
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

                    VStack(spacing: 12) {
                        ForEach($rows) { $row in
                            intentionCard(row: $row)
                        }

                        Button {
                            rows.append(ImplementationIntention(trigger: "", action: ""))
                        } label: {
                            Label("Add another", systemImage: "plus.circle.fill")
                                .font(.elmCaption)
                                .foregroundStyle(Color.accentColor)
                        }
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.bottom, 40)
            }
            .background(Color.bgWarm.ignoresSafeArea())
            .navigationTitle("Edit plans")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(validCount < 1)
                        .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            rows = answers.implementationIntentions
            if rows.isEmpty {
                rows = [ImplementationIntention(trigger: "", action: "")]
            }
        }
    }

    private func intentionCard(row: Binding<ImplementationIntention>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                Text("When")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .frame(width: 44, alignment: .leading)
                TextField("I feel bored", text: row.trigger, axis: .vertical)
                    .font(.elmBody)
                    .focused($focused, equals: row.wrappedValue.id)
                    .lineLimit(1...3)
            }
            HStack(alignment: .top, spacing: 12) {
                Text("Then")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .frame(width: 44, alignment: .leading)
                TextField("I'll go for a walk", text: row.action, axis: .vertical)
                    .font(.elmBody)
                    .lineLimit(1...3)
            }

            HStack {
                Spacer()
                Button(role: .destructive) {
                    rows.removeAll { $0.id == row.wrappedValue.id }
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                }
                .buttonStyle(.borderless)
            }
        }
        .padding(14)
        .background(Color.surfaceWarm)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func save() {
        let cleaned = rows.compactMap { row -> ImplementationIntention? in
            let t = row.trigger.trimmingCharacters(in: .whitespaces)
            let a = row.action.trimmingCharacters(in: .whitespaces)
            guard !t.isEmpty, !a.isEmpty else { return nil }
            return ImplementationIntention(trigger: t, action: a)
        }
        answers.implementationIntentions = cleaned
        OnboardingStore.save(answers)
        let snapshot = answers
        Task { await SyncService.shared.pushOnboarding(snapshot) }
        dismiss()
    }
}

#Preview {
    EditIntentionsSheet(answers: .constant({
        var a = OnboardingAnswers()
        a.implementationIntentions = [
            ImplementationIntention(trigger: "I feel bored", action: "Step outside for 5 minutes")
        ]
        return a
    }()))
}
