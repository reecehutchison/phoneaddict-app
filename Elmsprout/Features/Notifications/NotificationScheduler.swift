//
//  NotificationScheduler.swift
//  Elmsprout
//
//  Always-on push notifications, twice daily, 14-day rolling pre-schedule.
//
//  Slots:
//    - 8:00 AM  → fixed RITUAL reminder ("your daily check-in is waiting")
//                 rotates through a small morning-specific bank
//    - 9:00 PM  → motivational from the larger evening bank
//                 (streak protection, brain facts, identity-locking copy)
//
//  Re-scheduled on app launch and after streak-changing events.
//

import Foundation
import UserNotifications

@MainActor
enum NotificationScheduler {

    // MARK: - Morning ritual bank (8 AM slot)
    // Points directly at the AM pledge + mood log popup chain on Home.

    static let morningRitualCopy: [String] = [
        "Morning. Your daily check-in is waiting.",
        "30 seconds. Pledge, log mood, go win the day.",
        "First open of the day. Set the tone.",
        "Pledge + mood = your fastest path to today's win.",
        "Don't ghost your plant. Open up.",
        "The day starts with the check-in. Tap in."
    ]

    // MARK: - Evening copy bank (9 PM slot)
    // 22 lines, ≤ 80 chars each, balanced across:
    // morning intent, streak protection, tree growth, HALT, reasons, brain facts.

    static let eveningCopyBank: [String] = [
        // Morning intention-setters (reused at PM as identity reminders)
        "Your brain is clean right now. Keep it that way today.",
        "First scroll urge wins or loses the day. You got this.",
        "You're not someone who scrolls anymore. Prove it today.",
        "Phone down for the first hour. That's the whole game.",
        "Today's version of you doesn't open TikTok. Simple as that.",
        // Streak-protection
        "Don't throw away what you've built. One tap can undo weeks.",
        "Your streak is watching. So is the version of you that quit.",
        "The urge passes in 90 seconds. Your streak doesn't come back.",
        "You're too deep in to relapse over a boring Tuesday.",
        // Tree-growth celebrations
        "Your tree grew today. That's your brain rebuilding, visualized.",
        "New ring on the trunk. Quiet wins compound.",
        "Look at your tree. You did that by not scrolling.",
        // HALT check-ins
        "Hungry, angry, lonely, tired? Pick one. Fix it before the urge hits.",
        "Urge creeping in? Run HALT. Don't open the app.",
        "What do you actually need right now? Hint: it's not the feed.",
        // Reason-reminders
        "Remember why you started. That reason hasn't changed.",
        "You quit for a reason. Today is that reason.",
        "The life you wanted is on the other side of not scrolling.",
        // Brain-fact drops
        "Your reward system is settling. Don't restart it.",
        "Every clean day strengthens the part of your brain that says no.",
        "Day by day, your attention span is rebuilding. Don't undo it.",
        "Boredom tolerance is a muscle. You're training it right now."
    ]

    // MARK: - Public

    /// Ask for permission then schedule. Safe to call repeatedly — Apple throttles
    /// the prompt itself and we re-schedule on every app launch.
    static func requestPermissionAndSchedule() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            guard granted else { return }
            Task { @MainActor in
                schedule()
            }
        }
    }

    /// Replace the pending schedule with a fresh 14-day window of 8:00 AM + 9:00 PM messages.
    /// Silently no-ops if the user has denied permission.
    static func schedule() {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized
                  || settings.authorizationStatus == .provisional else { return }
            Task { @MainActor in
                refresh14DayWindow()
            }
        }
    }

    /// Cancel all pending (called from Reset Journey).
    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    // MARK: - Internals

    private static func refresh14DayWindow() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        // Pre-shuffle both banks for variety.
        var morningRotation = morningRitualCopy.shuffled()
        var morningIndex = 0
        var eveningRotation = eveningCopyBank.shuffled()
        var eveningIndex = 0

        let calendar = Calendar.current
        let now = Date()

        for dayOffset in 0..<14 {
            guard let dayDate = calendar.date(byAdding: .day, value: dayOffset, to: now) else { continue }

            // Morning ritual slot (8 AM)
            if let fireDate = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: dayDate),
               fireDate > now {
                let body = morningRotation[morningIndex % morningRotation.count]
                morningIndex += 1
                if morningIndex >= morningRotation.count {
                    morningRotation = morningRitualCopy.shuffled()
                    morningIndex = 0
                }
                addNotification(at: fireDate, body: body, identifier: "elm-morning-\(dayOffset)", calendar: calendar)
            }

            // Evening motivational slot (9 PM)
            if let fireDate = calendar.date(bySettingHour: 21, minute: 0, second: 0, of: dayDate),
               fireDate > now {
                let body = eveningRotation[eveningIndex % eveningRotation.count]
                eveningIndex += 1
                if eveningIndex >= eveningRotation.count {
                    eveningRotation = eveningCopyBank.shuffled()
                    eveningIndex = 0
                }
                addNotification(at: fireDate, body: body, identifier: "elm-evening-\(dayOffset)", calendar: calendar)
            }
        }
    }

    private static func addNotification(at date: Date, body: String, identifier: String, calendar: Calendar) {
        let content = UNMutableNotificationContent()
        content.title = "Elmsprout"
        content.body = body
        content.sound = .default

        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { _ in }
    }
}
