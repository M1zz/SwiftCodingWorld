import SwiftUI

// MARK: - Grid Editor Toolbar
struct GridEditorToolbar: View {
    @ObservedObject var viewModel: LevelEditorViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Grid size
            HStack(spacing: 8) {
                Text("그리드 크기")
                    .font(.system(size: 12, weight: .medium))

                Picker("", selection: $viewModel.gridSizeOption) {
                    Text("5x5").tag(5)
                    Text("7x7").tag(7)
                }
                .pickerStyle(.segmented)
                .frame(width: 120)
                .onChange(of: viewModel.gridSizeOption) { _, newValue in
                    viewModel.resizeGrid(to: newValue)
                }
            }

            Divider()

            // Tools
            Text("도구")
                .font(.system(size: 12, weight: .medium))

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
            ], spacing: 6) {
                ForEach(EditorTool.allCases, id: \.self) { tool in
                    Button(action: {
                        viewModel.selectedTool = tool
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: tool.iconName)
                                .font(.system(size: 14))
                            Text(tool.label)
                                .font(.system(size: 10))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(viewModel.selectedTool == tool ? Color.accentColor.opacity(0.2) : Color.clear)
                        .cornerRadius(6)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(viewModel.selectedTool == tool ? Color.accentColor : Color.gray.opacity(0.3), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            Divider()

            // Character direction
            HStack(spacing: 8) {
                Text("캐릭터 방향")
                    .font(.system(size: 12, weight: .medium))

                Spacer()

                Button(action: {
                    viewModel.rotateCharacterDirection()
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.turn.left.up")
                            .font(.system(size: 12))
                        Text(viewModel.startDirection.displayName)
                            .font(.system(size: 12))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .cornerRadius(4)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .background(Color(nsColor: .textBackgroundColor))
        .cornerRadius(8)
    }
}

// MARK: - Direction Display Name
extension Direction {
    var displayName: String {
        switch self {
        case .north: return "북"
        case .east: return "동"
        case .south: return "남"
        case .west: return "서"
        }
    }
}
