import SwiftUI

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

#Preview {
    StageDetailView(
        stage: Project.codingWorld.stages![0],
        onStart: {}
    )
    .frame(width: 800, height: 700)
}
