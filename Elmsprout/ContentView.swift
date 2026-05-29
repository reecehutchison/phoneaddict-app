//
//  ContentView.swift
//  Elmsprout
//
//  Created by Reece Hutchison on 2026-05-22.
//

import SwiftUI

struct ContentView: View {
    @State private var auth = AuthState()

    var body: some View {
        switch auth.status {
        case .bootstrapping:
            // SDK is rehydrating session from Keychain. Render nothing user-facing
            // until we know who (if anyone) is signed in. Prevents previous-user
            // data from flashing on screen.
            splash

        case .signedOut:
            SignInScreen()

        case .signedIn(let userID):
            HydrationGate(userID: userID)
                // Binding the gate's .id() to the user UUID means SwiftUI
                // tears down its @State (including HydrationState) and
                // recreates it on user change. Drives a fresh hydrate.
                .id(userID)
                .environment(auth)
        }
    }

    private var splash: some View {
        Color(.systemBackground)
            .ignoresSafeArea()
            .overlay {
                Text("🌱")
                    .font(.system(size: 72))
            }
    }
}

/// Owns its own HydrationState. Because ContentView keys this view by userID,
/// signing out and back in (or switching accounts) destroys the previous
/// HydrationState and reruns hydrate() — no stale `.ready` carrying over.
private struct HydrationGate: View {
    let userID: UUID

    @State private var hydration = HydrationState()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false

    var body: some View {
        switch hydration.status {
        case .idle, .fetching, .failed:
            HydrateScreen(userID: userID, state: hydration)

        case .ready:
            if hasCompletedOnboarding {
                mainTabs
            } else {
                OnboardingView()
            }
        }
    }

    private var mainTabs: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }

            ReasonsView()
                .tabItem {
                    Label("Reasons", systemImage: "heart.text.square")
                }

            LogView()
                .tabItem {
                    Label("Log", systemImage: "list.bullet.clipboard")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person")
                }
        }
    }
}

#Preview {
    ContentView()
}
