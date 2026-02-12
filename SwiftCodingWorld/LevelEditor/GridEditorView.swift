import SwiftUI

// MARK: - Grid Editor View
struct GridEditorView: View {
    @ObservedObject var viewModel: LevelEditorViewModel
    let cellSize: CGFloat = 50

    var body: some View {
        VStack(spacing: 1) {
            // Column headers
            HStack(spacing: 1) {
                Text("")
                    .frame(width: 20, height: 20)
                ForEach(0..<viewModel.width, id: \.self) { x in
                    Text("\(x)")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(.secondary)
                        .frame(width: cellSize, height: 20)
                }
            }

            ForEach(0..<viewModel.depth, id: \.self) { z in
                HStack(spacing: 1) {
                    // Row header
                    Text("\(z)")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(.secondary)
                        .frame(width: 20, height: cellSize)

                    ForEach(0..<viewModel.width, id: \.self) { x in
                        GridCellView(
                            viewModel: viewModel,
                            x: x,
                            z: z,
                            size: cellSize
                        )
                    }
                }
            }
        }
        .padding(8)
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }
}

// MARK: - Grid Cell View
struct GridCellView: View {
    @ObservedObject var viewModel: LevelEditorViewModel
    let x: Int
    let z: Int
    let size: CGFloat

    private var tile: TileType {
        viewModel.tiles[z][x]
    }

    private var height: Int {
        viewModel.heights[z][x]
    }

    private var isCharacterHere: Bool {
        viewModel.startX == x && viewModel.startZ == z
    }

    private var hasGem: Bool {
        viewModel.gems.contains(where: { $0.x == x && $0.z == z })
    }

    private var hasSwitch: Bool {
        viewModel.switches.contains(where: { $0.x == x && $0.z == z })
    }

    var body: some View {
        ZStack {
            // Background color based on tile type
            tileColor
                .frame(width: size, height: size)

            // Height indicator
            if tile != .empty && height > 0 {
                Text("h\(height)")
                    .font(.system(size: 8, design: .monospaced))
                    .foregroundColor(.white.opacity(0.8))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .padding(2)
            }

            // Gem overlay
            if hasGem {
                Image(systemName: "diamond.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.red)
            }

            // Switch overlay
            if hasSwitch {
                Image(systemName: "switch.2")
                    .font(.system(size: 14))
                    .foregroundColor(.green)
            }

            // Character overlay
            if isCharacterHere {
                characterOverlay
            }
        }
        .frame(width: size, height: size)
        .border(Color.gray.opacity(0.3), width: 0.5)
        .onTapGesture {
            viewModel.applyTool(at: x, z: z)
        }
    }

    private var tileColor: Color {
        switch tile {
        case .empty:
            return Color(nsColor: .windowBackgroundColor)
        case .ground, .groundWithGem, .groundWithSwitch:
            let brightness = 0.65 + Double(height) * 0.05
            return Color(red: 0.85 * brightness, green: 0.78 * brightness, blue: 0.65 * brightness)
        case .wall:
            return Color(red: 0.5, green: 0.45, blue: 0.4)
        case .stair:
            return Color(red: 0.7, green: 0.65, blue: 0.55)
        }
    }

    private var characterOverlay: some View {
        ZStack {
            Circle()
                .fill(Color.blue.opacity(0.8))
                .frame(width: size * 0.55, height: size * 0.55)

            Image(systemName: "arrow.up")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
                .rotationEffect(directionAngle)
        }
    }

    private var directionAngle: Angle {
        switch viewModel.startDirection {
        case .north: return .degrees(0)
        case .east: return .degrees(90)
        case .south: return .degrees(180)
        case .west: return .degrees(-90)
        }
    }
}
