import SwiftUI

struct StageSelectionView: View {
    let project: Project
    @State var stages: [Stage]
    @State private var selectedStage: Stage?
    @State private var showingGame = false

    var body: some View {
        HSplitView {
            // Left - Stage List
            VStack(spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 12) {
                        Image(systemName: project.iconName)
                            .font(.system(size: 32))
                            .foregroundColor(Color(project.iconColor))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(project.title)
                                .font(.system(size: 20, weight: .bold))
                            Text(project.subtitle)
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                    }

                    Text(project.description)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .lineSpacing(4)
                        .padding(.top, 4)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(nsColor: .controlBackgroundColor))

                Divider()

                // Stage List
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(stages.indices, id: \.self) { index in
                            StageCard(
                                stage: stages[index],
                                isSelected: selectedStage?.id == stages[index].id,
                                action: {
                                    selectedStage = stages[index]
                                }
                            )
                        }
                    }
                    .padding(16)
                }
            }
            .frame(minWidth: 350, idealWidth: 400, maxWidth: 500)
            .background(Color(nsColor: .textBackgroundColor))

            // Right - Stage Detail or Game
            if showingGame, let stage = selectedStage {
                CodingWorldGameView(
                    stage: stage,
                    onComplete: {
                        handleStageComplete(stage)
                    },
                    onBack: {
                        showingGame = false
                    }
                )
            } else if let stage = selectedStage {
                StageDetailView(
                    stage: stage,
                    onStart: {
                        showingGame = true
                    }
                )
            } else {
                SelectStagePromptView()
            }
        }
    }

    private func handleStageComplete(_ stage: Stage) {
        if let index = stages.firstIndex(where: { $0.id == stage.id }) {
            stages[index].isCompleted = true
            // Unlock next stage
            if index + 1 < stages.count {
                stages[index + 1].isLocked = false
            }
        }
        showingGame = false
    }
}

// MARK: - Stage Card
struct StageCard: View {
    let stage: Stage
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Stage number badge
                ZStack {
                    Circle()
                        .fill(stage.isCompleted ? Color.green : Color.blue)
                        .frame(width: 40, height: 40)

                    if stage.isCompleted {
                        Image(systemName: "checkmark")
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .bold))
                    } else {
                        Text("\(stage.number)")
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .bold))
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(stage.title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.primary)

                    Text(stage.subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }

                Spacer()

                if stage.isLocked {
                    Image(systemName: "lock.fill")
                        .foregroundColor(.secondary)
                        .font(.system(size: 14))
                }
            }
            .padding(12)
            .background(isSelected ? Color.accentColor.opacity(0.15) : Color(nsColor: .controlBackgroundColor))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .disabled(stage.isLocked)
        .opacity(stage.isLocked ? 0.5 : 1.0)
    }
}

// MARK: - Stage Detail View
struct StageDetailView: View {
    let stage: Stage
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(stage.title)
                            .font(.system(size: 28, weight: .bold))

                        Text(stage.subtitle)
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    if stage.isCompleted {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("완료")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.green)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.green.opacity(0.15))
                        .cornerRadius(8)
                    }
                }

                Divider()

                // Goal
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "flag.fill")
                        .foregroundColor(.orange)
                        .font(.system(size: 16))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("목표")
                            .font(.system(size: 14, weight: .bold))
                        Text(stage.goal)
                            .font(.system(size: 14))
                    }

                    Spacer()
                }
                .padding(16)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(10)
            }
            .padding(24)
            .background(Color(nsColor: .controlBackgroundColor))

            // Description & Hints
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("설명")
                            .font(.system(size: 16, weight: .bold))

                        Text(stage.description)
                            .font(.system(size: 14))
                            .lineSpacing(6)
                    }

                    if !stage.hints.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 6) {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundColor(.yellow)
                                Text("힌트")
                                    .font(.system(size: 16, weight: .bold))
                            }

                            ForEach(Array(stage.hints.enumerated()), id: \.0) { index, hint in
                                HStack(alignment: .top, spacing: 12) {
                                    Text("\(index + 1)")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(.secondary)
                                        .frame(width: 24, height: 24)
                                        .background(Color.secondary.opacity(0.2))
                                        .cornerRadius(12)

                                    Text(hint)
                                        .font(.system(size: 14))
                                        .lineSpacing(4)
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.yellow.opacity(0.1))
                        .cornerRadius(10)
                    }
                }
                .padding(24)
            }

            Divider()

            // Start Button
            HStack {
                Spacer()

                Button(action: onStart) {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                        Text(stage.isCompleted ? "다시 플레이" : "시작하기")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .buttonStyle(.plain)

                Spacer()
            }
            .padding(16)
            .background(Color(nsColor: .controlBackgroundColor))
        }
        .frame(minWidth: 500)
        .background(Color(nsColor: .textBackgroundColor))
    }
}

// MARK: - Select Stage Prompt
struct SelectStagePromptView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "arrow.left.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            Text("왼쪽에서 스테이지를 선택하세요")
                .font(.system(size: 18))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .textBackgroundColor))
    }
}

#Preview {
    StageSelectionView(
        project: .codingWorld,
        stages: Project.codingWorld.stages ?? []
    )
    .frame(width: 1400, height: 800)
}
