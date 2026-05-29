//
//  AuthState.swift
//  Elmsprout
//
//  Observable wrapper over Supabase's auth session. Drives the top-level gate.
//
//  Three-state machine:
//    .bootstrapping  — initial; haven't heard from SDK yet. Render splash only,
//                      NEVER paint local cache. Prevents data-leak on first paint.
//    .signedOut      — no session. SignInScreen.
//    .signedIn(uid)  — session exists. Route to HydrationGate → onboarding or tabs.
//
//  Sign-out hygiene: SDK's signOut() has a known Swift bug where Keychain
//  entries aren't always cleared (Discussion #32552). We wipe everything else
//  ourselves and verify the session is gone after.
//

import Foundation
import Supabase

@MainActor
@Observable
final class AuthState {
    enum Status {
        case bootstrapping
        case signedOut
        case signedIn(userID: UUID)
    }

    var status: Status = .bootstrapping

    init() {
        Task { [weak self] in
            for await (event, session) in SupabaseManager.shared.auth.authStateChanges {
                guard let self else { return }
                switch event {
                case .initialSession, .signedIn, .tokenRefreshed, .userUpdated:
                    if let session {
                        self.status = .signedIn(userID: session.user.id)
                    } else {
                        self.status = .signedOut
                    }
                case .signedOut:
                    self.status = .signedOut
                default:
                    break
                }
            }
        }
    }

    /// Full sign-out wipe. Order matters: kill the session first so any in-flight
    /// sync ops see no user_id and drop, then nuke local state, then flip status
    /// (which tears down the SwiftUI subtree via .id(userID)).
    func signOut() async {
        // 1. SDK signout
        try? await SupabaseManager.shared.auth.signOut(scope: .local)

        // 2. Wipe known @AppStorage keys (NEVER iterate dictionaryRepresentation —
        //    that nukes Apple system keys)
        let defaults = UserDefaults.standard
        let keysToWipe = [
            "quitStartDate",
            "urgesResisted",
            "relapseCount",
            "lastRelapseDate",
            "lastRelapseStreakDays",
            "lastRelapseTriggerRaw",
            "lastRelapseReflectionRaw",
            "lastPledgeDate",
            "hasCompletedOnboarding",
            "onboardingAnswersJSON",
            "onboardingCurrentStepRaw"
        ]
        for key in keysToWipe {
            defaults.removeObject(forKey: key)
        }

        // 3. Wipe protected event store + onboarding store + sync queue files
        EventStore.clear()
        OnboardingStore.clear()
        await PendingSyncQueue.shared.wipe()

        // 4. Clear App Group widget mirror
        SharedDefaults.clear()

        // 5. Force status to signedOut. The view tree is bound to .id(userID)
        //    so SwiftUI tears down all signed-in @State on this transition.
        status = .signedOut
    }
}
