//
//  UrgeSurfStep.swift
//  Elmsprout
//

import SwiftUI

struct UrgeSurfStep: View {
    let model: PanicFlowModel

    @State private var secondsRemaining: Int = 300
    @State private var canDoneEarly: Bool = false
    @State private var timer: Timer?

    var body: some View {
        VStack(spacing: 24) {
            StepNavBar(kind: .back) {
                timer?.invalidate()
                model.currentStep = .tools
            }

            Spacer()

            Text("Urge Surf")
                .font(.elmSubtitle)
                .accessibilityAddTraits(.isHeader)

            Text("Urges come in waves.\nNotice it. Don't fight it.")
                .font(.elmBody)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)

            Text(timeString)
                .font(.elmTimer)
                .padding(.vertical, 20)
                .accessibilityLabel("\(secondsRemaining) seconds remaining")

            Text("You're not the wave. You're the beach.")
                .font(.elmQuote)
                .italic()
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)

            Spacer()

            if canDoneEarly || secondsRemaining == 0 {
                Button {
                    timer?.invalidate()
                    model.finish()
                } label: {
                    Text("Done")
                        .font(.elmButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            } else {
                Color.clear.frame(height: 60).padding(.bottom, 40)
            }
        }
        .onAppear { startTimer() }
        .onDisappear { timer?.invalidate() }
    }

    private var timeString: String {
        let m = secondsRemaining / 60
        let s = secondsRemaining % 60
        return String(format: "%d:%02d", m, s)
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
            if secondsRemaining > 0 {
                secondsRemaining -= 1
                if secondsRemaining <= 180 {
                    canDoneEarly = true
                }
            } else {
                t.invalidate()
            }
        }
    }
}

#Preview {
    UrgeSurfStep(model: PanicFlowModel())
}
