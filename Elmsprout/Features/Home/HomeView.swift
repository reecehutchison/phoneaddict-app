//
//  HomeView.swift
//  Elmsprout
//

import SwiftUI

struct HomeView: View {
    @AppStorage("quitStartDate") private var quitStartDate: Double = Date().timeIntervalSince1970
    @State private var showingRelapseFlow = false
    @State private var showingPanic = false

    // Forces body to re-render at midnight (and when app returns from background)
    // so the day counter rolls over without the user having to refresh manually.
    @State private var midnightTicker: Date = .now
    @Environment(\.scenePhase) private var scenePhase

    private var streakDay: Int {
        let calendar = Calendar.current
        let startDay = calendar.startOfDay(for: Date(timeIntervalSince1970: quitStartDate))
        let today = calendar.startOfDay(for: .now)
        let elapsed = calendar.dateComponents([.day], from: startDay, to: today).day ?? 0
        return elapsed + 1
    }

    private var treeEmoji: String {
        if streakDay < 7 { return "🌱" }
        if streakDay < 30 { return "🌿" }
        return "🌳"
    }

    // TODO: replace with streakDay * dailyScrollMinutes from onboarding
    private var reclaimedMinutes: Int { 312 }

    private var reclaimedComparison: String {
        let lines = [
            "That's half a Harry Potter audiobook",
            "Or 3 Lord of the Rings films back-to-back",
            "Roughly 14 episodes of The Office",
            "About 2 full marathons",
            "Or 3.5 viewings of Shrek 🫠",
            "Enough to watch Inception twice",
            "Like reading Gatsby front-to-back, 3x",
            "1,800+ TikToks you didn't doomscroll"
        ]
        return lines[streakDay % lines.count]
    }

    var body: some View {
        VStack {
            HStack {
                Spacer()
                Button {
                    showingRelapseFlow = true
                } label: {
                    Text("I slipped")
                        .font(.elmFootnote)
                        .foregroundStyle(Color.primary.opacity(0.7))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.surfaceWarm)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule().stroke(Color.primary.opacity(0.15), lineWidth: 0.5)
                        )
                }
                .padding(.trailing)
            }
            .padding(.top)

            Text("Day \(streakDay)")
                .font(.elmHero)
                .contentTransition(.numericText())
                .animation(.smooth(duration: 0.6), value: streakDay)
                .padding(.top, 20)

            Text(treeEmoji)
                .font(.system(size: 150))
                .padding(.top, 5)

            // TODO: replace placeholder with streakDay * dailyScrollMinutes from onboarding
            Text("5h 12m reclaimed")
                .font(.elmBodyEmphasis)
                .foregroundStyle(.secondary)
                .padding(.top, 10)

            Text(reclaimedComparison)
                .font(.elmCaption)
                .foregroundStyle(Color.primary.opacity(0.6))
                .padding(.top, 2)

            Button {
                showingPanic = true
            } label: {
                VStack(spacing: 4) {
                    Text("Feeling an urge?")
                        .font(.elmCardTitle)
                    Text("Tap to ride it out")
                        .font(.elmFootnote)
                        .opacity(0.85)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 22)
                .background(Color.warmPeach)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(color: .warmPeach.opacity(0.4), radius: 12, y: 4)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)

            Spacer()
        }
        .background(
            LinearGradient(
                colors: [Color.softSky.opacity(0.5), Color.bgWarm],
                startPoint: .top,
                endPoint: .center
            )
            .ignoresSafeArea()
        )
        .fullScreenCover(isPresented: $showingPanic) {
            PanicView()
        }
        .fullScreenCover(isPresented: $showingRelapseFlow) {
            RelapseSheet()
        }
        .task(id: midnightTicker) {
            await sleepUntilNextMidnight()
            midnightTicker = .now
        }
        .onChange(of: scenePhase) { _, newPhase in
            // App returning to foreground after backgrounding past midnight:
            // bump the ticker so the day counter recomputes immediately.
            if newPhase == .active {
                midnightTicker = .now
            }
        }
    }

    private func sleepUntilNextMidnight() async {
        let calendar = Calendar.current
        guard let nextDay = calendar.date(byAdding: .day, value: 1, to: .now) else { return }
        let nextMidnight = calendar.startOfDay(for: nextDay)
        let seconds = nextMidnight.timeIntervalSinceNow
        guard seconds > 0 else { return }
        try? await Task.sleep(for: .seconds(seconds))
    }
}

#Preview {
    HomeView()
}
