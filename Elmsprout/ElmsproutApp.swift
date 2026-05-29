//
//  ElmsproutApp.swift
//  Elmsprout
//
//  Created by Reece Hutchison on 2026-05-22.
//

import SwiftUI

@main
struct ElmsproutApp: App {
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                // v1: lock to light mode app-wide. Dark variants live in the v1.1
                // backlog — palette wasn't designed for dark and partial adaptation
                // looks worse than no adaptation. Remove this when dark colors land.
                .preferredColorScheme(.light)
                .onChange(of: scenePhase) { _, newPhase in
                    switch newPhase {
                    case .active:
                        // Re-extend the 14-day notification window. No-op if permission denied.
                        NotificationScheduler.schedule()
                        // Replay any sync ops that failed while offline / backgrounded.
                        Task { await SyncService.shared.flushPending() }
                        // Workaround for supabase-swift issue #630: auto-refresh
                        // can die silently on background failure. Restart on every
                        // resume to keep the session alive.
                        Task { await SupabaseManager.shared.auth.startAutoRefresh() }
                    case .background:
                        Task { await SupabaseManager.shared.auth.stopAutoRefresh() }
                    default:
                        break
                    }
                }
        }
    }
}
