//
//  NamePlantSheet.swift
//  Elmsprout
//
//  Triggered from the Home screen when the plant is unnamed. After the user names
//  the plant, the name persists until the plant dies (relapse), at which point
//  plantName is cleared and the user names the next one.
//

import SwiftUI

struct NamePlantSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (String) -> Void

    @State private var name: String = ""
    @FocusState private var focused: Bool

    private let suggestions = ["Greg", "Sage", "Pip", "Olive", "Maple", "Basil", "Rosie", "Fern"]

    private var trimmed: String {
        name.trimmingCharacters(in: .whitespaces)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    Text("🌱")
                        .font(.system(size: 80))
                        .padding(.top, 24)

                    Text("Name your plant")
                        .font(.elmTitle)
                        .padding(.top, 12)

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
                        .padding(.vertical, 18)
                        .background(Color.surfaceWarm)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .padding(.horizontal, 24)
                        .padding(.top, 28)
                        .submitLabel(.done)
                        .onSubmit { commit() }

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
                .padding(.bottom, 40)
            }
            .background(Color.bgWarm.ignoresSafeArea())
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { commit() }
                        .disabled(trimmed.isEmpty)
                        .fontWeight(.semibold)
                }
            }
        }
        // Intentionally NOT auto-focusing the text field — let the user see the
        // screen first, then tap into the field if they want to type. The keyboard
        // popping immediately on every open felt aggressive.
    }

    private func commit() {
        guard !trimmed.isEmpty else { return }
        onSave(trimmed)
        dismiss()
    }
}

#Preview {
    NamePlantSheet(onSave: { _ in })
}
