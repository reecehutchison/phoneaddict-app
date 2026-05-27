//
//  RelapseReflectionStep.swift
//  Elmsprout
//

import SwiftUI

struct RelapseReflectionStep: View {
    let model: RelapseFlowModel

    @State private var shakeTrigger: Int = 0

    var body: some View {
        VStack(spacing: 20) {
            StepNavBar(kind: .back) { model.currentStep = .trigger }

            VStack(spacing: 8) {
                Text("What would help next time?")
                    .font(.elmSubtitle)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                Text("Pick one thing you can try.")
                    .font(.elmBody)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)

            Spacer()

            VStack(spacing: 10) {
                ForEach(RelapseFlowModel.Reflection.allCases) { option in
                    chip(option)
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            VStack(spacing: 8) {
                Button {
                    if model.selectedReflection == nil {
                        shakeTrigger += 1
                    } else {
                        model.currentStep = .selfCompassion
                    }
                } label: {
                    Text("Continue")
                        .font(.elmButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(model.selectedReflection == nil ? Color.gray.opacity(0.4) : Color.accentColor)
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
                    .opacity(model.selectedReflection == nil ? 1 : 0)
            }
            .animation(.easeInOut(duration: 0.2), value: model.selectedReflection)
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .sensoryFeedback(.selection, trigger: model.selectedReflection)
        .sensoryFeedback(.warning, trigger: shakeTrigger)
    }

    private func chip(_ option: RelapseFlowModel.Reflection) -> some View {
        let isSelected = model.selectedReflection == option
        return Button {
            model.selectedReflection = option
        } label: {
            Text(option.label)
                .font(.elmBodyEmphasis)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 14)
                .padding(.horizontal, 16)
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
    RelapseReflectionStep(model: RelapseFlowModel())
}
