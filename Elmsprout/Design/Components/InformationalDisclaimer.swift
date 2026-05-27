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
        Text("Informational only. Not medical advice. Talk to a qualified clinician for diagnosis or treatment.")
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
