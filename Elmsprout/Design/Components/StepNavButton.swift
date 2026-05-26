//
//  StepNavButton.swift
//  Elmsprout
//
//  Shared top-left navigation button for multi-step flows.
//  Use .dismiss for first steps (exits entire flow) and .back for mid-flow steps.
//

import SwiftUI

struct StepNavButton: View {
    enum Kind {
        case dismiss   // X icon — exits entire flow
        case back      // chevron.left — returns to previous step
    }

    let kind: Kind
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: kind == .dismiss ? "xmark" : "chevron.left")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.primary.opacity(0.6))
                .frame(width: 36, height: 36)
                .background(Color.surfaceWarm)
                .clipShape(Circle())
                .overlay(
                    Circle().stroke(Color.primary.opacity(0.1), lineWidth: 0.5)
                )
        }
        .accessibilityLabel(kind == .dismiss ? "Close" : "Back")
    }
}

/// Top-left navigation bar — drop into a step's VStack as the first child.
struct StepNavBar: View {
    let kind: StepNavButton.Kind
    let action: () -> Void

    var body: some View {
        HStack {
            StepNavButton(kind: kind, action: action)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }
}
