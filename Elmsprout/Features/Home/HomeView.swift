//
//  HomeView.swift
//  Elmsprout
//

import SwiftUI

struct HomeView: View {
    @AppStorage("quitStartDate") private var quitStartDate: Double = 0
    @AppStorage("lastPledgeDate") private var lastPledgeDate: Double = 0
    @State private var showingRelapseFlow = false
    @State private var showingPanic = false
    @State private var showingNamePlant = false
    @State private var showingBrainRewiring = false
    @State private var showingPledge = false
    @State private var showingMoodLog = false
    @State private var plantName: String = ""
    @State private var dailyScrollMinutes: Int = 120

    // Forces body to re-render at midnight (and when app returns from background)
    // so the day counter rolls over without the user having to refresh manually.
    @State private var midnightTicker: Date = .now
    @Environment(\.scenePhase) private var scenePhase

    private var streakDay: Int { StreakStage.streakDay(quitStartDateRaw: quitStartDate) }
    private var stageLabel: String { StreakStage.label(for: streakDay) }

    private var reclaimedMinutes: Int {
        StreakStage.reclaimedMinutes(streakDay: streakDay, dailyScrollMinutes: dailyScrollMinutes)
    }

    private var reclaimedDisplay: String {
        StreakStage.reclaimedDisplay(streakDay: streakDay, dailyScrollMinutes: dailyScrollMinutes)
    }

    /// Cultural-yardstick comparison for the current reclaimed-minutes total.
    ///
    /// Computed from real numbers: each unit has its actual runtime in minutes,
    /// we filter to comparisons where the user has accumulated at least one full
    /// unit, then rotate through eligible options by streakDay so the user sees
    /// a fresh comparison each day without it ever being numerically wrong.
    ///
    /// Day 1 (0 reclaimed) shows a kickoff line — no comparison makes sense yet.
    private var reclaimedComparison: String {
        let mins = reclaimedMinutes
        guard mins > 0 else { return "Day 1. It starts now." }

        struct Comp {
            let unitMin: Double
            let label: (Int) -> String
        }
        let comparisons: [Comp] = [
            // unit runtimes in minutes (rough but honest)
            Comp(unitMin: 0.5,  label: { n in "≈ \(n) TikToks you didn't doomscroll" }),
            Comp(unitMin: 22,   label: { n in "Like \(n) episode\(n == 1 ? "" : "s") of The Office" }),
            Comp(unitMin: 90,   label: { n in n == 1 ? "About a Shrek viewing 🫠" : "Or \(n) Shrek viewings 🫠" }),
            Comp(unitMin: 148,  label: { n in n == 1 ? "Or one Inception viewing" : "Like \(n) Inceptions back-to-back" }),
            Comp(unitMin: 186,  label: { n in n == 1 ? "About one Lord of the Rings film" : "Or \(n) Lord of the Rings films back-to-back" }),
            Comp(unitMin: 240,  label: { n in n == 1 ? "A full read of Gatsby" : "Like reading Gatsby \(n)x" }),
            Comp(unitMin: 480,  label: { n in n == 1 ? "A full 8-hour workday" : "About \(n) full workdays" }),
            Comp(unitMin: 1260, label: { n in n == 1 ? "A Harry Potter audiobook" : "Or \(n) Harry Potter audiobooks" })
        ]

        let eligible = comparisons.filter { Double(mins) >= $0.unitMin }
        guard !eligible.isEmpty else { return "" }
        let chosen = eligible[streakDay % eligible.count]
        let count = Int(Double(mins) / chosen.unitMin)
        return chosen.label(count)
    }

    var body: some View {
        ScrollView {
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

            // Plant image. The .id binds identity to the asset name so SwiftUI
            // treats a stage change as a view replacement. Wrapping in a Group
            // and putting .animation on the GROUP (not the Image itself) is what
            // actually animates the .id-driven transition — a per-view .animation
            // on the Image doesn't wrap the identity change in animation context.
            Group {
                Image(StreakStage.image(for: streakDay))
                    .resizable()
                    .scaledToFit()
                    .frame(height: 220)
                    .id("plant-stage-\(StreakStage.image(for: streakDay))")
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
            }
            .animation(.easeInOut(duration: 0.6), value: StreakStage.image(for: streakDay))
            .padding(.top, -10)
            .padding(.bottom, 8)
            .onTapGesture {
                if plantName.isEmpty {
                    showingNamePlant = true
                } else {
                    showingBrainRewiring = true
                }
            }

            if plantName.isEmpty {
                Button {
                    showingNamePlant = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 12))
                        Text("Name your plant")
                            .font(.elmCaption)
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(Color.accentColor)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Color.brandSprout.opacity(0.18))
                    .clipShape(Capsule())
                }
            } else {
                Text("\(plantName) the \(stageLabel)")
                    .font(.elmQuote)
                    .italic()
                    .foregroundStyle(.secondary)
            }

            Text(reclaimedDisplay)
                .font(.elmBodyEmphasis)
                .foregroundStyle(.secondary)
                .padding(.top, 22)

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

            Spacer(minLength: 24)
            }
        }
        .scrollIndicators(.hidden)
        .background(
            LinearGradient(
                colors: [Color.softSky.opacity(0.5), Color.bgWarm],
                startPoint: .top,
                endPoint: .center
            )
            .ignoresSafeArea()
        )
        .fullScreenCover(isPresented: $showingPanic, onDismiss: reload) {
            PanicView()
        }
        .fullScreenCover(isPresented: $showingRelapseFlow, onDismiss: reload) {
            RelapseSheet()
        }
        .sheet(isPresented: $showingNamePlant) {
            NamePlantSheet { newName in
                saveName(newName)
            }
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showingBrainRewiring) {
            BrainRewiringSheet(streakDay: streakDay, plantName: plantName)
        }
        .sheet(isPresented: $showingPledge) {
            DailyPledgeSheet(streakDay: streakDay, plantName: plantName) {
                let now = Date()
                lastPledgeDate = now.timeIntervalSince1970
                Task {
                    await SyncService.shared.patchQuitState(
                        LastPledgePatch(last_pledge_date: now, pledge_streak_days: streakDay)
                    )
                }
            }
            .interactiveDismissDisabled()
        }
        .sheet(isPresented: $showingMoodLog) {
            MoodLogSheet(streakDay: streakDay) {}
        }
        // After the pledge sheet fully dismisses, chain into the mood log if needed.
        // Day 1 is intentionally skipped — see maybeShowDailyPledge for the rationale.
        // Using .onChange (instead of asyncAfter inside onDismiss) lets SwiftUI
        // sequence the two sheets cleanly — onChange fires after state has settled,
        // so we don't hit the "already presenting" race.
        .onChange(of: showingPledge) { _, isPresented in
            if !isPresented && streakDay >= 2 && !EventStore.hasLoggedMoodToday() {
                showingMoodLog = true
            }
        }
        .onAppear(perform: reload)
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

    private func reload() {
        let answers = OnboardingStore.load()
        plantName = answers?.plantName ?? ""
        dailyScrollMinutes = answers?.scrollMinutesPerDay ?? 120

        // Mirror to the App Group so the widget reads the same state.
        SharedDefaults.mirror(
            quitStartDate: Date(timeIntervalSince1970: quitStartDate),
            plantName: plantName,
            dailyScrollMinutes: dailyScrollMinutes
        )

        maybeShowDailyPledge()
    }

    /// First app open of the day:
    /// - Show the AM pledge if not yet pledged today
    /// - Otherwise, show the mood log if not yet logged today (Day 2+ only)
    /// - If both done, show nothing
    ///
    /// Day 1 explicitly skips the mood log — the user *just* finished onboarding
    /// and signed the pledge. Asking "how are you feeling" 30 seconds later doesn't
    /// make sense; first real mood data point lands the morning of Day 2.
    /// The pledge → mood log chain is driven by .onChange(of: showingPledge) in body.
    private func maybeShowDailyPledge() {
        let calendar = Calendar.current
        let lastDay = calendar.startOfDay(for: Date(timeIntervalSince1970: lastPledgeDate))
        let today = calendar.startOfDay(for: .now)
        let needsPledge = lastPledgeDate == 0 || today > lastDay
        let moodEligible = streakDay >= 2 && !EventStore.hasLoggedMoodToday()

        // Guards prevent re-presenting an already-visible sheet when the app
        // backgrounds and foregrounds — `reload()` fires from `.onAppear` and
        // from `scenePhase == .active`, so without these guards a user who
        // dismisses without committing would see the sheet bounce back.
        if needsPledge, !showingPledge {
            showingPledge = true
        } else if moodEligible, !showingMoodLog {
            showingMoodLog = true
        }
    }

    private func saveName(_ name: String) {
        var answers = OnboardingStore.load() ?? OnboardingAnswers()
        answers.plantName = name
        OnboardingStore.save(answers)
        plantName = name
        SharedDefaults.setPlantName(name)
        Task { await SyncService.shared.updatePlantName(name) }
    }
}

#Preview {
    HomeView()
}
