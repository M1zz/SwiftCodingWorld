import SwiftUI

// MARK: - Metadata Editor View
struct MetadataEditorView: View {
    @ObservedObject var viewModel: LevelEditorViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("문제 정보")
                .font(.system(size: 14, weight: .bold))

            // Title
            VStack(alignment: .leading, spacing: 4) {
                Text("제목")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                TextField("문제 제목", text: $viewModel.title)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 13))
            }

            // Subtitle
            VStack(alignment: .leading, spacing: 4) {
                Text("부제목")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                TextField("부제목 (선택)", text: $viewModel.subtitle)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 13))
            }

            // Goal
            VStack(alignment: .leading, spacing: 4) {
                Text("목표")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                TextField("목표를 입력하세요", text: $viewModel.goal)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 13))
            }

            // Description
            VStack(alignment: .leading, spacing: 4) {
                Text("설명")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
                TextEditor(text: $viewModel.levelDescription)
                    .font(.system(size: 13))
                    .frame(height: 60)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
            }

            // Hints
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("힌트")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)

                    Spacer()

                    Button(action: {
                        viewModel.hints.append("")
                    }) {
                        Image(systemName: "plus.circle")
                            .font(.system(size: 12))
                    }
                    .buttonStyle(.borderless)
                }

                ForEach(viewModel.hints.indices, id: \.self) { index in
                    HStack(spacing: 4) {
                        Text("\(index + 1).")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                            .frame(width: 16)

                        TextField("힌트 \(index + 1)", text: $viewModel.hints[index])
                            .textFieldStyle(.roundedBorder)
                            .font(.system(size: 12))

                        Button(action: {
                            viewModel.hints.remove(at: index)
                        }) {
                            Image(systemName: "minus.circle")
                                .font(.system(size: 11))
                                .foregroundColor(.red)
                        }
                        .buttonStyle(.borderless)
                    }
                }
            }
        }
        .padding(12)
        .background(Color(nsColor: .textBackgroundColor))
        .cornerRadius(8)
    }
}
