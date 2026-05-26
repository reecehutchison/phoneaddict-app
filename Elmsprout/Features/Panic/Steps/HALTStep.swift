//
//  HALTStep.swift
//  Elmsprout
//

import SwiftUI

struct HALTStep: View {
    let model: PanicFlowModel
    @Environment(\.dismiss) private var dismiss

    @State private var shakeTrigger: Int = 0

    private let primaryOptions: [PanicFlowModel.HALT] = [.hungry, .angry, .lonely, .tired]

    var body: some View {
        VStack(spacing: 24) {
            StepNavBar(kind: .dismiss) { dismiss() }

            VStack(spacing: 8) {
                Text("Quick check")
                    .font(.elmSubtitle)
                    .accessibilityAddTraits(.isHeader)

                Text("What's going on?")
                    .font(.elmBody)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(spacing: 12) {
                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible())],
                    spacing: 12
                ) {
                    ForEach(primaryOptions) { option in
                        haltButton(option)
                    }
                }

                haltButton(.other)
            }
            .padding(.horizontal, 24)

            Spacer()

            VStack(spacing: 8) {
                Button {
                    if model.haltSelection == nil {
                        shakeTrigger += 1
                    } else {
                        model.currentStep = .tools
                    }
                } label: {
                    Text("Continue")
                        .font(.elmButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(model.haltSelection == nil ? Color.gray.opacity(0.4) : Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .phaseAnimator([0, -8, 8, -6, 6, -3, 3, 0], trigger: shakeTrigger) { content, offset in
                    content.offset(x: offset)
                } animation: { _ in
                    .easeInOut(duration: 0.06)
                }

                Text("Pick one to continue.")
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
                    .opacity(model.haltSelection == nil ? 1 : 0)
            }
            .animation(.easeInOut(duration: 0.2), value: model.haltSelection)
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .sensoryFeedback(.selection, trigger: model.haltSelection)
        .sensoryFeedback(.warning, trigger: shakeTrigger)
    }

    private func haltButton(_ option: PanicFlowModel.HALT) -> some View {
        let isSelected = model.haltSelection == option
        return Button {
            model.haltSelection = option
        } label: {
            HStack(spacing: 10) {
                Text(option.emoji)
                    .font(.system(size: 26))
                Text(option.label)
                    .font(.elmBodyEmphasis)
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                ZStack {
                    if isSelected {
                        Color.accentColor.opacity(0.15)
                    } else {
                        Rectangle().fill(.thinMaterial)
                    }
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
        }
        .accessibilityLabel(option.label)
    }
}

#Preview {
    HALTStep(model: PanicFlowModel())
}
