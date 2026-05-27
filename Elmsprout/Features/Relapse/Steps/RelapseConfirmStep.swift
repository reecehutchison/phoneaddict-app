//
//  RelapseConfirmStep.swift
//  Elmsprout
//

import SwiftUI

struct RelapseConfirmStep: View {
    let model: RelapseFlowModel
    let onReset: () -> Void
    let onCancel: () -> Void

    @AppStorage("quitStartDate") private var quitStartDate: Double = 0
    @State private var plantName: String = ""

    private var streakDay: Int { StreakStage.streakDay(quitStartDateRaw: quitStartDate) }

    var body: some View {
        VStack(spacing: 20) {
            StepNavBar(kind: .back) { model.currentStep = .selfCompassion }

            Spacer()

            VStack(spacing: 14) {
                Text(headline)
                    .font(.elmTitle)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                Text(subhead)
                    .font(.elmBody)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            Spacer()

            VStack(spacing: 12) {
                Button {
                    onReset()
                } label: {
                    Text("Reset my streak")
                        .font(.elmButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                Button {
                    onCancel()
                } label: {
                    Text("Not yet — go back")
                        .font(.elmFootnote)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 6)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .onAppear {
            plantName = OnboardingStore.load()?.plantName ?? ""
        }
    }

    private var headline: String {
        switch streakDay {
        case 1:
            return "Today still counts. You showed up to log it."
        default:
            return "Day \(streakDay) happened. That's real."
        }
    }

    /// Sub-headline. Personalizes if the plant has a name — the death of "Greg"
    /// hits harder than "your plant," which is the whole point of naming it.
    private var subhead: String {
        if plantName.isEmpty {
            return "Day 1 starts when you're ready.\nWhat you learned isn't gone."
        }
        return "\(plantName) ends here. A new one starts when you're ready.\nWhat you learned isn't gone."
    }
}

#Preview {
    RelapseConfirmStep(
        model: RelapseFlowModel(),
        onReset: {},
        onCancel: {}
    )
}
