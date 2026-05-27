//
//  ReasonsView.swift
//  Elmsprout
//

import SwiftUI

struct ReasonsView: View {
    @State private var answers: OnboardingAnswers = OnboardingAnswers()
    @State private var openingResourceURL: URL?
    @State private var editingReasons = false
    @State private var editingIntentions = false

    private var reasons: [String] {
        answers.reasons
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                header
                userReasonsSection
                ifThenSection
                educationalSection
                resourcesSection
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 40)
        }
        .background(
            LinearGradient(
                colors: [Color.softSky.opacity(0.35), Color.bgWarm],
                startPoint: .top,
                endPoint: .center
            )
            .ignoresSafeArea()
        )
        .onAppear(perform: reload)
        .sheet(isPresented: $editingReasons, onDismiss: reload) {
            EditReasonsSheet(answers: $answers)
        }
        .sheet(isPresented: $editingIntentions, onDismiss: reload) {
            EditIntentionsSheet(answers: $answers)
        }
        .sheet(item: Binding(
            get: { openingResourceURL.map { IdentifiableURL(url: $0) } },
            set: { openingResourceURL = $0?.url })
        ) { wrapper in
            SafariView(url: wrapper.url)
                .ignoresSafeArea()
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Your reasons")
                    .font(.elmTitle)
                Text("Why you signed up to this.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if !reasons.isEmpty {
                Button("Edit") { editingReasons = true }
                    .font(.elmCaption)
                    .foregroundStyle(Color.accentColor)
            }
        }
    }

    @ViewBuilder
    private var userReasonsSection: some View {
        if reasons.isEmpty {
            emptyState
        } else {
            VStack(spacing: 12) {
                ForEach(Array(reasons.enumerated()), id: \.offset) { idx, reason in
                    reasonCard(index: idx, text: reason)
                }
            }
        }
    }

    /// "If/then" implementation intentions — pre-decided moves for the urge moment.
    /// Lives next to reasons because it's emotionally adjacent ("here's why" + "here's
    /// what I do when X happens"). Moved from Profile in v1.1.
    private var ifThenSection: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("If/then plans")
                        .font(.elmCardTitle)
                    Text("Pre-decided moves for the urge moment.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(answers.implementationIntentions.isEmpty ? "Add" : "Edit") {
                    editingIntentions = true
                }
                .font(.elmCaption)
                .foregroundStyle(Color.accentColor)
            }
            .padding(.top, 4)

            VStack(alignment: .leading, spacing: 10) {
                if answers.implementationIntentions.isEmpty {
                    Text("None saved yet. Tap Add to write one (\"When I feel bored, I will go for a walk\").")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    ForEach(answers.implementationIntentions) { intent in
                        VStack(alignment: .leading, spacing: 2) {
                            Text("When \(intent.trigger.lowercaseFirstChar())")
                                .font(.elmCaption)
                                .foregroundStyle(.secondary)
                            Text("→ \(intent.action)")
                                .font(.elmBody)
                        }
                        .padding(.vertical, 6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private var educationalSection: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Why this matters")
                        .font(.elmCardTitle)
                    Text("What the research actually says.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(.top, 4)

            VStack(spacing: 10) {
                ForEach(EducationalFacts.all) { fact in
                    EducationalFactCard(fact: fact)
                }
            }
        }
    }

    private var resourcesSection: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Read & listen")
                        .font(.elmCardTitle)
                    Text("Outside the app. Not for filling the void scrolling left.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(.top, 4)

            VStack(spacing: 10) {
                ForEach(Resources.all) { resource in
                    ResourceCard(resource: resource) {
                        if let url = URL(string: resource.url) {
                            openingResourceURL = url
                        }
                    }
                }
            }
        }
    }

    private func reasonCard(index: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text("\(index + 1)")
                .font(.elmHero)
                .foregroundStyle(Color.accentColor.opacity(0.6))
                .frame(width: 48, alignment: .leading)
                .padding(.top, -10)
            Text(text)
                .font(.elmQuote)
                .italic()
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Text("💭")
                .font(.system(size: 60))
            Text("Write your reasons.")
                .font(.elmBodyEmphasis)
            Text("These show up every time you feel an urge.\nThree minimum.")
                .font(.elmCaption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                editingReasons = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus.circle.fill")
                    Text("Add my reasons")
                        .font(.elmButton)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
                .background(Color.accentColor)
                .clipShape(Capsule())
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .padding(.horizontal, 16)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func reload() {
        answers = OnboardingStore.load() ?? OnboardingAnswers()
    }
}

// Helper for sheet(item:) since URL isn't Identifiable.
private struct IdentifiableURL: Identifiable {
    let id = UUID()
    let url: URL
}

private extension String {
    /// Mirror of the same helper in ProfileView — lowercases just the first character.
    /// Used by the if/then section so "I feel bored" becomes "i feel bored" after "When ".
    func lowercaseFirstChar() -> String {
        guard let first else { return self }
        return first.lowercased() + dropFirst()
    }
}

#Preview {
    ReasonsView()
}
