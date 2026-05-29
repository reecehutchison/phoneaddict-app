//
//  HydrateScreen.swift
//  Elmsprout
//
//  Shown for the brief moment after sign-in while we fetch the user's data
//  from Supabase. Two outcomes:
//    - Success: ContentView routes to home or onboarding based on result
//    - Failure: this screen flips to a retry view (can't proceed offline on
//      a fresh device — alternative is showing a fake Day 1)
//
//  Performs the hydration itself: SyncService.hydrate() → writes fetched data
//  into local @AppStorage / OnboardingStore / EventStore → flips HydrationState
//  to .ready which ContentView watches.
//

import SwiftUI
import Supabase

struct HydrateScreen: View {
    let userID: UUID
    @Bindable var state: HydrationState

    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @AppStorage("quitStartDate") private var quitStartDate: Double = 0
    @AppStorage("urgesResisted") private var urgesResisted: Int = 0
    @AppStorage("relapseCount") private var relapseCount: Int = 0
    @AppStorage("lastRelapseDate") private var lastRelapseDate: Double = 0
    @AppStorage("lastRelapseStreakDays") private var lastRelapseStreakDays: Int = 0
    @AppStorage("lastPledgeDate") private var lastPledgeDate: Double = 0

    var body: some View {
        Group {
            switch state.status {
            case .failed(let message):
                failedView(message: message)
            default:
                fetchingView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .task(id: userID) {
            await hydrate()
        }
    }

    private var fetchingView: some View {
        VStack(spacing: 24) {
            Text("🌱")
                .font(.system(size: 64))
            ProgressView()
                .progressViewStyle(.circular)
            Text("Loading your streak…")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
    }

    private func failedView(message: String) -> some View {
        VStack(spacing: 20) {
            Spacer()
            Text("🌱")
                .font(.system(size: 64))
            VStack(spacing: 8) {
                Text("Can't reach the cloud")
                    .font(.title2.weight(.semibold))
                Text("Connect to the internet so we can load your saved progress. We don't want to show you a fake Day 1.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
            Spacer()
            Button {
                state.status = .fetching
                Task { await hydrate() }
            } label: {
                Text("Try again")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 40)
        }
    }

    private func hydrate() async {
        state.status = .fetching
        do {
            let result = try await SyncService.shared.hydrate()
            switch result {
            case .brandNew:
                // First sign-in, no server data yet — onboarding routes from ContentView.
                state.status = .ready(isNewUser: true)
            case .existing(let snap):
                applySnapshot(snap)
                state.status = .ready(isNewUser: false)
            }
        } catch {
            state.status = .failed(error.localizedDescription)
        }
    }

    /// Write fetched data into local stores. SyncService keeps the network layer
    /// pure; UI-facing state (AppStorage, OnboardingStore, EventStore) gets
    /// populated here so the rest of the app is unchanged.
    private func applySnapshot(_ snap: SyncService.HydratedSnapshot) {
        // QuitState → AppStorage
        quitStartDate = snap.quitState.quitStartDate.timeIntervalSince1970
        urgesResisted = snap.quitState.urgesResisted
        relapseCount = snap.quitState.relapseCount
        lastRelapseDate = snap.quitState.lastRelapseDate?.timeIntervalSince1970 ?? 0
        lastRelapseStreakDays = snap.quitState.lastRelapseStreakDays ?? 0
        lastPledgeDate = snap.quitState.lastPledgeDate?.timeIntervalSince1970 ?? 0

        // Onboarding answers — server schema doesn't store plant_name / pledge_name
        // / scrollMinutesPerDay / limitMinutes / goal / lineMode — those come from
        // the profile and quit_state rows respectively.
        var answers = snap.onboarding.toOnboardingAnswers()
        answers.plantName = snap.profile.plantName ?? ""
        answers.pledgeName = snap.profile.pledgeName ?? ""
        answers.scrollMinutesPerDay = snap.quitState.dailyScrollMinutes ?? 120
        answers.limitMinutes = snap.quitState.dailyLimitMinutes ?? 30
        answers.goal = GoalSchemaValue.toGoal(snap.quitState.goal)
        answers.lineMode = LineMode(rawValue: snap.quitState.lineMode)
        OnboardingStore.save(answers)

        // Events → file-backed event store
        EventStore.replaceRelapses(snap.relapses)
        EventStore.replaceUrges(snap.urges)
        EventStore.replaceMoods(snap.moods)

        // Mirror to widget App Group
        SharedDefaults.mirror(
            quitStartDate: snap.quitState.quitStartDate,
            plantName: answers.plantName,
            dailyScrollMinutes: answers.scrollMinutesPerDay
        )

        // Existing user → onboarding already done
        hasCompletedOnboarding = true
    }
}
