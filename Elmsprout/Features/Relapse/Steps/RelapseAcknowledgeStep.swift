//
//  RelapseAcknowledgeStep.swift
//  Elmsprout
//

import SwiftUI

struct RelapseAcknowledgeStep: View {
    let model: RelapseFlowModel
    @Environment(\.dismiss) private var dismiss
    @State private var plantName: String = ""

    var body: some View {
        VStack(spacing: 20) {
            StepNavBar(kind: .dismiss) { dismiss() }

            Spacer()

            Text("You slipped.")
                .font(.elmTitle)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            Text(plantName.isEmpty ? "That's part of the process." : "\(plantName) took the hit — and you came back to log it.")
                .font(.elmSubtitle)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            Text("A lapse is not a relapse.\nLet's figure out what happened.")
                .font(.elmBody)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 12)

            Spacer()

            Button {
                model.currentStep = .takeAPause
            } label: {
                Text("Continue")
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
            plantName = OnboardingStore.load()?.plantName ?? ""
        }
    }
}

#Preview {
    RelapseAcknowledgeStep(model: RelapseFlowModel())
}
