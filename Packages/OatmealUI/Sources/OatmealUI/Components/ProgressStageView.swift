import SwiftUI

public struct ProgressStageView: View {
    let stages: [String]
    let completedStages: Set<String>
    let currentStage: String?

    public init(stages: [String], completedStages: Set<String>, currentStage: String?) {
        self.stages = stages
        self.completedStages = completedStages
        self.currentStage = currentStage
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: OatmealSpacing.sm) {
            ForEach(stages, id: \.self) { stage in
                HStack(spacing: OatmealSpacing.sm) {
                    if completedStages.contains(stage) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.system(size: 14))
                    } else if currentStage == stage {
                        ProgressView()
                            .controlSize(.small)
                            .frame(width: 14, height: 14)
                    } else {
                        Image(systemName: "circle")
                            .foregroundStyle(Color(nsColor: .quaternaryLabelColor))
                            .font(.system(size: 14))
                    }

                    Text(stage)
                        .font(OatmealTypography.body)
                        .foregroundStyle(
                            currentStage == stage
                                ? Color(nsColor: .labelColor)
                                : completedStages.contains(stage)
                                    ? Color(nsColor: .secondaryLabelColor)
                                    : Color(nsColor: .tertiaryLabelColor)
                        )
                }
            }
        }
    }
}
