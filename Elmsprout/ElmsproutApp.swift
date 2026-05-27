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
                    // Re-extend the 14-day notification window every time the app
                    // becomes active. Silent no-op if permission isn't granted.
                    if newPhase == .active {
                        NotificationScheduler.schedule()
                    }
                }
        }
    }
}
