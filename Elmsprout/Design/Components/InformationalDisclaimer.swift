//
//  InformationalDisclaimer.swift
//  Elmsprout
//
//  Small "informational only, not medical advice" footer shown on the three
//  highest-claim screens (AnalysisComplete, DopamineRecoveryMeter,
//  BrainRewiringSheet). Reduces Apple 1.4.1 risk on mental-health framing.
//

import SwiftUI

struct InformationalDisclaimer: View {
    var body: some View {
        Text("Elmsprout is not a medical device and is not a substitute for professional medical or mental-health treatment. Informational only — talk to a qualified clinician for diagnosis or treatment.")
            .font(.elmCaption)
            .foregroundStyle(.secondary.opacity(0.75))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
    }
}

#Preview {
    InformationalDisclaimer()
        .padding()
}
