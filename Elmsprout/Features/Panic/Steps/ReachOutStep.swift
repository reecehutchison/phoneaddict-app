//
//  ReachOutStep.swift
//  Elmsprout
//

import SwiftUI

struct ReachOutStep: View {
    let model: PanicFlowModel
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 24) {
            StepNavBar(kind: .back) { model.currentStep = .tools }

            Spacer()

            Text("📞")
                .font(.system(size: 80))
                .accessibilityHidden(true)

            Text("Reach Out")
                .font(.elmSubtitle)
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: 12) {
                Text("Who do you trust right now?")
                    .font(.elmBodyEmphasis)
                    .multilineTextAlignment(.center)

                Text("Text them: \"Hey, just checking in.\"")
                    .font(.elmBody)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)

            Spacer()

            Button {
                if let url = URL(string: "sms:") {
                    openURL(url)
                }
            } label: {
                Text("Open Messages")
                    .font(.elmButton)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 24)

            Button {
                model.finish()
            } label: {
                Text("I'm good — done")
                    .font(.elmBodyEmphasis)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 4)
            .padding(.bottom, 40)
        }
    }
}

#Preview {
    ReachOutStep(model: PanicFlowModel())
}
