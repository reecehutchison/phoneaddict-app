//
//  MoveBodyStep.swift
//  Elmsprout
//

import SwiftUI

struct MoveBodyStep: View {
    let model: PanicFlowModel

    @State private var selectedActivity: String?
    @State private var secondsRemaining: Int = 60
    @State private var timer: Timer?

    private let activities = [
        "20 pushups, right now",
        "Walk around the block",
        "10 jumping jacks",
        "Stretch your back for 60 seconds"
    ]

    var body: some View {
        if selectedActivity == nil {
            pickerView
        } else {
            activeView
        }
    }

    private var pickerView: some View {
        VStack(spacing: 20) {
            StepNavBar(kind: .back) { model.currentStep = .tools }

            Text("Pick one")
                .font(.elmSubtitle)
                .accessibilityAddTraits(.isHeader)

            Spacer()

            VStack(spacing: 12) {
                ForEach(activities, id: \.self) { activity in
                    Button {
                        selectedActivity = activity
                        startTimer()
                    } label: {
                        Text(activity)
                            .font(.elmBodyEmphasis)
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(18)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
            .padding(.horizontal, 24)

            Spacer()
        }
    }

    private var activeView: some View {
        VStack(spacing: 24) {
            StepNavBar(kind: .back) {
                timer?.invalidate()
                secondsRemaining = 60
                selectedActivity = nil
            }

            Spacer()

            Text(selectedActivity ?? "")
                .font(.elmSubtitle)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .accessibilityAddTraits(.isHeader)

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
        .onDisappear { timer?.invalidate() }
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
            if secondsRemaining > 0 {
                secondsRemaining -= 1
            } else {
                t.invalidate()
            }
        }
    }
}

#Preview {
    MoveBodyStep(model: PanicFlowModel())
}
