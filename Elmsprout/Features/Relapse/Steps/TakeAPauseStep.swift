//
//  TakeAPauseStep.swift
//  Elmsprout
//
//  Forced 30-second pause after "I slipped" — before the user can proceed to
//  reflect on the trigger. Saves streaks from pure impulse.
//
//  Marlatt's relapse-prevention model: the urge peaks around 60-90 seconds and
//  then declines. Even 30 seconds harnesses that biology.
//

import SwiftUI

struct TakeAPauseStep: View {
    let model: RelapseFlowModel
    @Environment(\.dismiss) private var dismiss
    @AppStorage("urgesResisted") private var urgesResisted: Int = 0

    @State private var remaining: Int = 30
    @State private var timerActive: Bool = true

    var body: some View {
        VStack(spacing: 20) {
            StepNavBar(kind: .dismiss) { dismiss() }

            Spacer()

            Text("⏳")
                .font(.system(size: 80))

            Text("Wait — did you actually slip?")
                .font(.elmTitle)
                .multilineTextAlignment(.center)
                .padding(.top, 12)
                .padding(.horizontal, 24)

            Text("Or is this a strong urge that feels like one?")
                .font(.elmBodyEmphasis)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.top, 10)

            Text("Cravings peak at ~90 seconds, then fade. We make you wait 30 so you don't reset your streak over an urge that would've passed. If you really slipped, you can still log it. If the urge passes, ride it out — that's a win, and your streak stays alive.")
                .font(.elmCaption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
                .padding(.top, 8)

            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.05), lineWidth: 10)
                    .frame(width: 120, height: 120)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.brandSprout, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1.0), value: remaining)
                Text("\(remaining)")
                    .font(.elmTimer)
                    .contentTransition(.numericText())
            }
            .padding(.top, 24)

            Spacer()

            VStack(spacing: 12) {
                Button {
                    model.currentStep = .trigger
                } label: {
                    Text(timerActive ? "I really slipped — \(remaining)s" : "I really slipped — log it")
                        .font(.elmButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(timerActive ? Color.gray.opacity(0.4) : Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(timerActive)
                .animation(.easeInOut(duration: 0.3), value: timerActive)

                Button {
                    // Bail out — they survived the urge without confirming relapse.
                    // That IS resisting an urge. Count it.
                    urgesResisted += 1
                    let event = UrgeEvent(halt: nil, tool: nil, rating: nil)
                    EventStore.appendUrge(event)
                    let newCount = urgesResisted
                    Task {
                        await SyncService.shared.logUrgeEvent(event)
                        await SyncService.shared.patchQuitState(
                            UrgesResistedPatch(urges_resisted: newCount)
                        )
                    }
                    dismiss()
                } label: {
                    Text("It was just an urge — I'll ride it out")
                        .font(.elmFootnote)
                        .foregroundStyle(Color.brandSprout)
                        .padding(.vertical, 6)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .task {
            await runTimer()
        }
    }

    private var progress: Double {
        guard remaining >= 0 else { return 1 }
        return Double(30 - remaining) / 30.0
    }

    private func runTimer() async {
        for sec in (1...30).reversed() {
            try? await Task.sleep(for: .seconds(1))
            await MainActor.run {
                remaining = sec - 1
            }
        }
        await MainActor.run {
            timerActive = false
        }
    }
}

#Preview {
    TakeAPauseStep(model: RelapseFlowModel())
}
