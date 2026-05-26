//
//  AffectLabelStep.swift
//  Elmsprout
//

import SwiftUI

struct AffectLabelStep: View {
    let model: PanicFlowModel
    @Environment(\.dismiss) private var dismiss
    @State private var hasAdvanced = false

    var body: some View {
        VStack(spacing: 20) {
            StepNavBar(kind: .dismiss) { dismiss() }

            Spacer()

            Text("This is a craving.")
                .font(.elmTitle)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            Text("It will pass.")
                .font(.elmTitle)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Spacer()

            Button {
                advance()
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
        .task {
            try? await Task.sleep(for: .seconds(5))
            advance()
        }
    }

    private func advance() {
        guard !hasAdvanced else { return }
        hasAdvanced = true
        model.currentStep = .breathing
    }
}

#Preview {
    AffectLabelStep(model: PanicFlowModel())
}
