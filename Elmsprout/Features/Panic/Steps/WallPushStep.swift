//
//  WallPushStep.swift
//  Elmsprout
//

import SwiftUI

struct WallPushStep: View {
    let model: PanicFlowModel

    @State private var secondsRemaining: Int = 30
    @State private var timer: Timer?

    var body: some View {
        VStack(spacing: 24) {
            StepNavBar(kind: .back) {
                timer?.invalidate()
                model.currentStep = .tools
            }

            Spacer()

            Text("💥")
                .font(.system(size: 80))
                .accessibilityHidden(true)

            Text("Wall Push")
                .font(.elmSubtitle)
                .accessibilityAddTraits(.isHeader)

            Text("Place your palms against a wall.\nPush hard for 30 seconds. Feel the burn.")
                .font(.elmBody)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 24)

            Text("\(secondsRemaining)s")
                .font(.elmTimer)
                .padding(.vertical, 20)
                .accessibilityLabel("\(secondsRemaining) seconds remaining")

            Spacer()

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
        }
        .onAppear {
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
                if secondsRemaining > 0 {
                    secondsRemaining -= 1
                } else {
                    t.invalidate()
                }
            }
        }
        .onDisappear { timer?.invalidate() }
    }
}

#Preview {
    WallPushStep(model: PanicFlowModel())
}
