//
//  ToolPickerStep.swift
//  Elmsprout
//

import SwiftUI

struct ToolPickerStep: View {
    let model: PanicFlowModel

    private struct ToolOption: Identifiable {
        let id: PanicFlowModel.Tool
        let emoji: String
        let title: String
        let subtitle: String
        let duration: String
    }

    private let allTools: [ToolOption] = [
        .init(id: .urgeSurf,    emoji: "🌊", title: "Urge Surf",       subtitle: "Sit with it. It will pass.",         duration: "5 min"),
        .init(id: .grounding,   emoji: "👀", title: "Grounding",       subtitle: "Name what you can see, hear, touch.", duration: "2 min"),
        .init(id: .readReasons, emoji: "💭", title: "Read your reasons", subtitle: "Remember why you started.",         duration: "1 min"),
        .init(id: .moveBody,    emoji: "💪", title: "Move Your Body",  subtitle: "Pushups, walk, stretch.",            duration: "1 min"),
        .init(id: .wallPush,    emoji: "💥", title: "Wall Push",       subtitle: "Push hard for 30 seconds.",          duration: "30 sec"),
        .init(id: .coldWater,   emoji: "🚿", title: "Cold Water",      subtitle: "Splash your face.",                  duration: "30 sec"),
        .init(id: .reachOut,    emoji: "📞", title: "Reach Out",       subtitle: "Text someone you trust.",            duration: "2 min")
    ]

    private var recommendedTool: PanicFlowModel.Tool? {
        switch model.haltSelection {
        case .angry:  .wallPush
        case .lonely: .reachOut
        case .tired:  .urgeSurf
        case .hungry, .other, .none: nil
        }
    }

    private var orderedTools: [ToolOption] {
        guard let recommended = recommendedTool,
              let recIndex = allTools.firstIndex(where: { $0.id == recommended })
        else { return allTools }
        var ordered = allTools
        let pulled = ordered.remove(at: recIndex)
        ordered.insert(pulled, at: 0)
        return ordered
    }

    private var bannerText: String? {
        switch model.haltSelection {
        case .hungry: "Real hunger > craving. Eat first if you can. Tools below as a bridge."
        case .angry:  "Move it through your body. Try Wall Push first."
        case .lonely: "Connection beats distraction. Try Reach Out first."
        case .tired:  "Rest is the real fix. Try to sleep if you can. Tools below as a bridge."
        case .other, .none: nil
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            StepNavBar(kind: .back) { model.currentStep = .halt }
                .padding(.bottom, 20)

            Text("What do you want to try?")
                .font(.elmSubtitle)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .accessibilityAddTraits(.isHeader)

            if let banner = bannerText {
                Text(banner)
                    .font(.elmFootnote)
                    .foregroundStyle(Color.primary.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity)
                    .background(Color.warmPeach.opacity(0.25))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
            }

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(orderedTools) { option in
                        toolCard(option, isRecommended: option.id == recommendedTool)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 32)
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: model.toolChosen)
    }

    private func toolCard(_ option: ToolOption, isRecommended: Bool) -> some View {
        Button {
            model.chooseTool(option.id)
        } label: {
            HStack(spacing: 16) {
                Text(option.emoji)
                    .font(.system(size: 36))

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(option.title)
                            .font(.elmCardTitle)
                            .foregroundStyle(.primary)
                        if isRecommended {
                            Text("· suggested")
                                .font(.elmCaption)
                                .foregroundStyle(Color.brandSprout)
                        }
                    }
                    Text(option.subtitle)
                        .font(.elmFootnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(option.duration)
                    .font(.elmCaption)
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isRecommended ? Color.brandSprout.opacity(0.5) : Color.clear, lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
        }
        .accessibilityLabel("\(option.title), \(option.duration)\(isRecommended ? ", suggested" : "")")
        .accessibilityHint(option.subtitle)
    }
}

#Preview {
    ToolPickerStep(model: PanicFlowModel())
}
