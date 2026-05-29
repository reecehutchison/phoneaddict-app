//
//  ProfileView.swift
//  Elmsprout
//

import SwiftUI
import StoreKit

struct ProfileView: View {
    @AppStorage("quitStartDate") private var quitStartDate: Double = 0
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false

    @State private var answers: OnboardingAnswers = OnboardingAnswers()
    @State private var editingReasons = false
    @State private var editingLine = false
    @State private var editingIntentions = false
    @State private var showingSignOutConfirm = false
    @State private var showingDeleteConfirm = false
    @State private var deleteError: String?
    @State private var restorePurchasesAlert: RestoreState = .idle

    @Environment(AuthState.self) private var authState

    enum RestoreState { case idle, info, noSubscription }

    @Environment(\.openURL) private var openURL

    private var streakDay: Int { StreakStage.streakDay(quitStartDateRaw: quitStartDate) }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                identityHeader
                myWhySection
                myIntentionsSection
                myLineSection
                subscriptionSection
                supportSection
                accountSection
                InformationalDisclaimer()
                    .padding(.top, 24)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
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
        .onAppear { reload() }
        .sheet(isPresented: $editingReasons, onDismiss: reload) {
            EditReasonsSheet(answers: $answers)
        }
        .sheet(isPresented: $editingLine, onDismiss: reload) {
            EditLineSheet(answers: $answers)
        }
        .sheet(isPresented: $editingIntentions, onDismiss: reload) {
            EditIntentionsSheet(answers: $answers)
        }
        .alert("Sign out?", isPresented: $showingSignOutConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Sign out", role: .destructive) {
                Task { await authState.signOut() }
            }
        } message: {
            Text("Your data stays in the cloud. You can sign back in anytime to pick up where you left off.")
        }
        .alert("Delete your account?", isPresented: $showingDeleteConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Delete forever", role: .destructive) {
                Task { await deleteAccount() }
            }
        } message: {
            Text("This permanently deletes your account, streak, reasons, and history. Your subscription stays with Apple. There is no undo.")
        }
        .alert("Couldn't delete account", isPresented: Binding(
            get: { deleteError != nil },
            set: { if !$0 { deleteError = nil } })
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(deleteError ?? "")
        }
        .alert("Restore purchases", isPresented: Binding(
            get: { restorePurchasesAlert == .info },
            set: { if !$0 { restorePurchasesAlert = .idle } })
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Checking for previous purchases…")
        }
        .alert("No active subscription", isPresented: Binding(
            get: { restorePurchasesAlert == .noSubscription },
            set: { if !$0 { restorePurchasesAlert = .idle } })
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("You don't have an active subscription yet. Once you subscribe, you can manage it here.")
        }
    }

    // MARK: - Sections

    private var identityHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.brandSprout.opacity(0.18))
                    .frame(width: 96, height: 96)
                Text("🌱")
                    .font(.system(size: 56))
            }

            if !answers.pledgeName.isEmpty {
                Text(answers.pledgeName)
                    .font(.elmTitle)
            }

            Text("Quitting short-form video since \(formattedStartDate)")
                .font(.elmCaption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 6) {
                Text("🔥")
                Text("Day \(streakDay)")
                    .font(.elmBodyEmphasis)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(Color.warmPeach.opacity(0.25))
            .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private var myWhySection: some View {
        ProfileSection(
            title: "My why",
            subtitle: "Your reasons + what drives the scroll.",
            trailingAction: { editingReasons = true },
            trailingLabel: "Edit"
        ) {
            VStack(alignment: .leading, spacing: 12) {
                if answers.reasons.isEmpty {
                    Text("No reasons saved yet.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(answers.reasons.enumerated()), id: \.offset) { idx, reason in
                            HStack(alignment: .top, spacing: 8) {
                                Text("\(idx + 1).")
                                    .font(.elmCaption)
                                    .foregroundStyle(Color.accentColor)
                                Text(reason)
                                    .font(.elmBody)
                            }
                        }
                    }
                }

                if !answers.motivations.isEmpty {
                    FlowChips(items: answers.motivations.map { "\($0.emoji) \($0.label)" })
                        .padding(.top, 6)
                }
            }
        }
    }

    private var myIntentionsSection: some View {
        ProfileSection(
            title: "My if-then plans",
            subtitle: "Pre-decided moves for when the urge hits.",
            trailingAction: { editingIntentions = true },
            trailingLabel: "Edit"
        ) {
            VStack(alignment: .leading, spacing: 12) {
                if answers.implementationIntentions.isEmpty {
                    Text("No plans saved yet.")
                        .font(.elmCaption)
                        .foregroundStyle(.secondary)
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(answers.implementationIntentions) { plan in
                            VStack(alignment: .leading, spacing: 2) {
                                Text("When \(plan.trigger)")
                                    .font(.elmCaption)
                                    .foregroundStyle(.secondary)
                                Text("→ \(plan.action)")
                                    .font(.elmBody)
                            }
                        }
                    }
                }
            }
        }
    }

    private var myLineSection: some View {
        ProfileSection(
            title: "My line",
            subtitle: "What counts as a relapse.",
            trailingAction: { editingLine = true },
            trailingLabel: "Edit"
        ) {
            if let line = answers.lineMode {
                HStack(alignment: .top, spacing: 12) {
                    Text(line.emoji)
                        .font(.system(size: 30))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(line.label)
                            .font(.elmBodyEmphasis)
                        Text(line.rule)
                            .font(.elmCaption)
                            .foregroundStyle(.secondary)
                        if line == .limit {
                            Text("Daily limit: \(answers.limitMinutes) min")
                                .font(.elmCaption)
                                .foregroundStyle(Color.accentColor)
                                .padding(.top, 2)
                        }
                    }
                    Spacer(minLength: 0)
                }
            } else {
                Text("No line defined yet.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var subscriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Subscription")
                .font(.elmCardTitle)
                .padding(.horizontal, 4)
                .padding(.top, 4)

            VStack(spacing: 8) {
                ProfileRow(icon: "💳", label: "Manage subscription") {
                    Task { await openManageSubscriptions() }
                }
                ProfileRow(icon: "↺", label: "Restore purchases") {
                    restorePurchasesAlert = .info
                }
            }
        }
    }

    private var supportSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Support & legal")
                .font(.elmCardTitle)
                .padding(.horizontal, 4)
                .padding(.top, 4)

            VStack(spacing: 8) {
                ProfileRow(icon: "✉️", label: "Contact support") {
                    if let url = URL(string: "mailto:elmsprout.co@gmail.com") {
                        openURL(url)
                    }
                }
                ProfileRow(icon: "🔒", label: "Privacy policy") {
                    if let url = URL(string: "https://elmsprout.co/privacy") {
                        openURL(url)
                    }
                }
                ProfileRow(icon: "📄", label: "Terms of use") {
                    if let url = URL(string: "https://elmsprout.co/terms") {
                        openURL(url)
                    }
                }
            }
        }
    }

    private var accountSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Account")
                .font(.elmCardTitle)
                .padding(.horizontal, 4)
                .padding(.top, 4)

            VStack(spacing: 8) {
                ProfileRow(icon: "↪", label: "Sign out") {
                    showingSignOutConfirm = true
                }
                ProfileRow(
                    icon: "🗑",
                    label: "Delete my account",
                    showsChevron: false,
                    destructive: true
                ) {
                    showingDeleteConfirm = true
                }
            }
        }
    }

    // MARK: - Helpers

    private var formattedStartDate: String {
        // Defense in depth: ContentView gates Profile behind hasCompletedOnboarding
        // AND onboarding completion explicitly writes quitStartDate, so this should
        // never be 0 in practice. But guarding here prevents a "Jan 1, 1970" leak
        // if a future code path ever reaches Profile pre-write.
        guard quitStartDate > 0 else { return "today" }
        let date = Date(timeIntervalSince1970: quitStartDate)
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f.string(from: date)
    }

    private func reload() {
        answers = OnboardingStore.load() ?? OnboardingAnswers()
    }

    @MainActor
    private func openManageSubscriptions() async {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first else { return }
        do {
            try await AppStore.showManageSubscriptions(in: scene)
        } catch {
            // No active subscription — show a clearer message than the silent failure.
            restorePurchasesAlert = .noSubscription
        }
    }

    private func deleteAccount() async {
        do {
            try await SyncService.shared.deleteMyAccount()
            // Server cascade-deletes profile + all child rows. Now wipe local
            // state and force sign-out so the user lands on SignInScreen.
            await authState.signOut()
        } catch {
            deleteError = error.localizedDescription
        }
    }

}

// MARK: - Flow chips

struct FlowChips: View {
    let items: [String]

    var body: some View {
        FlexibleLayout(spacing: 8) {
            ForEach(items, id: \.self) { item in
                Text(item)
                    .font(.elmCaption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.brandSprout.opacity(0.18))
                    .clipShape(Capsule())
            }
        }
    }
}

/// Minimal flow layout that wraps chips onto multiple lines.
struct FlexibleLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var totalHeight: CGFloat = 0
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if rowWidth + size.width > maxWidth {
                totalHeight += rowHeight + spacing
                rowWidth = size.width + spacing
                rowHeight = size.height
            } else {
                rowWidth += size.width + spacing
                rowHeight = max(rowHeight, size.height)
            }
        }
        totalHeight += rowHeight
        return CGSize(width: maxWidth == .infinity ? rowWidth : maxWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x: CGFloat = bounds.minX
        var y: CGFloat = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

#Preview {
    ProfileView()
}
