//
//  RelapseConfirmStep.swift
//  Elmsprout
//

import SwiftUI

struct RelapseConfirmStep: View {
    let model: RelapseFlowModel
    let onReset: () -> Void
    let onCancel: () -> Void

    @AppStorage("quitStartDate") private var quitStartDate: Double = Date().timeIntervalSince1970

    private var streakDay: Int {
        let calendar = Calendar.current
        let startDay = calendar.startOfDay(for: Date(timeIntervalSince1970: quitStartDate))
        let today = calendar.startOfDay(for: .now)
        let elapsed = calendar.dateComponents([.day], from: startDay, to: today).day ?? 0
        return elapsed + 1
    }

    var body: some View {
        VStack(spacing: 20) {
            StepNavBar(kind: .back) { model.currentStep = .selfCompassion }

            Spacer()

            VStack(spacing: 14) {
                Text(headline)
                    .font(.elmTitle)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                Text("Day 1 starts when you're ready.\nWhat you learned isn't gone.")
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
    }

    private var headline: String {
        switch streakDay {
        case 1:
            return "Today still counts. You showed up to log it."
        default:
            return "Day \(streakDay) happened. That's real."
        }
    }
}

#Preview {
    RelapseConfirmStep(
        model: RelapseFlowModel(),
        onReset: {},
        onCancel: {}
    )
}
