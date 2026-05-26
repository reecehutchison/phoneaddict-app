//
//  RelapseTriggerStep.swift
//  Elmsprout
//

import SwiftUI

struct RelapseTriggerStep: View {
    let model: RelapseFlowModel

    @State private var shakeTrigger: Int = 0

    var body: some View {
        VStack(spacing: 20) {
            StepNavBar(kind: .back) { model.currentStep = .acknowledge }

            VStack(spacing: 8) {
                Text("What triggered it?")
                    .font(.elmSubtitle)
                    .accessibilityAddTraits(.isHeader)

                Text("Naming it helps you spot it next time.")
                    .font(.elmBody)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                spacing: 12
            ) {
                ForEach(RelapseFlowModel.Trigger.allCases) { option in
                    chip(option)
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            VStack(spacing: 8) {
                Button {
                    if model.selectedTrigger == nil {
                        shakeTrigger += 1
                    } else {
                        model.currentStep = .reflection
                    }
                } label: {
                    Text("Continue")
                        .font(.elmButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(model.selectedTrigger == nil ? Color.gray.opacity(0.4) : Color.accentColor)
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
                    .opacity(model.selectedTrigger == nil ? 1 : 0)
            }
            .animation(.easeInOut(duration: 0.2), value: model.selectedTrigger)
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .sensoryFeedback(.selection, trigger: model.selectedTrigger)
        .sensoryFeedback(.warning, trigger: shakeTrigger)
    }

    private func chip(_ option: RelapseFlowModel.Trigger) -> some View {
        let isSelected = model.selectedTrigger == option
        return Button {
            model.selectedTrigger = option
        } label: {
            HStack(spacing: 10) {
                Text(option.emoji)
                    .font(.system(size: 24))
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
    RelapseTriggerStep(model: RelapseFlowModel())
}
