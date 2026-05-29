//
//  HydrationState.swift
//  Elmsprout
//
//  State machine for the brief moment right after sign-in when we fetch the
//  user's existing data from Supabase. Cannot show home until either:
//    - hydrate succeeds and local cache is populated, OR
//    - we determine they're a brand-new user (route to onboarding).
//
//  Network failure mid-hydrate is the .failed state with a retry button —
//  we never paint a fake Day 1.
//

import Foundation

@MainActor
@Observable
final class HydrationState {
    enum Status {
        case idle                          // before any signin
        case fetching                      // mid-hydrate, show splash
        case ready(isNewUser: Bool)        // hydrate complete, route accordingly
        case failed(String)                // network failure, show retry screen
    }

    var status: Status = .idle
}
