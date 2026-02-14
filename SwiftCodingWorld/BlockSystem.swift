import SwiftUI

// MARK: - Block Model
enum BlockType: String, CaseIterable {
    case moveForward = "moveForward()"
    case turnLeft = "turnLeft()"
    case turnRight = "turnRight()"
    case collectGem = "collectGem()"
    case toggleSwitch = "toggleSwitch()"
    case repeatStart = "for i in 1..."
    case repeatEnd = "}"
    
    var displayName: String {
        switch self {
        case .moveForward: return "앞으로 가기"
        case .turnLeft: return "왼쪽으로 돌기"
        case .turnRight: return "오른쪽으로 돌기"
        case .collectGem: return "보석 줍기"
        case .toggleSwitch: return "스위치 누르기"
        case .repeatStart: return "반복하기"
        case .repeatEnd: return "반복 끝"
        }
    }
    
    var icon: String {
        switch self {
        case .moveForward: return "arrow.up"
        case .turnLeft: return "arrow.turn.up.left"
        case .turnRight: return "arrow.turn.up.right"
        case .collectGem: return "diamond.fill"
        case .toggleSwitch: return "switch.2"
        case .repeatStart: return "repeat"
        case .repeatEnd: return "repeat"
        }
    }
    
    var color: Color {
        switch self {
        case .moveForward: return .blue
        case .turnLeft: return .cyan
        case .turnRight: return .cyan
        case .collectGem: return .red
        case .toggleSwitch: return .green
        case .repeatStart, .repeatEnd: return .orange
        }
    }
    
    var codeString: String {
        return rawValue
    }
    
    var isControl: Bool {
        switch self {
        case .repeatStart, .repeatEnd: return true
        default: return false
        }
    }
}

// MARK: - Code Block
struct CodeBlock: Identifiable, Equatable {
    let id = UUID()
    let type: BlockType
    var repeatCount: Int = 3  // for repeat blocks
    
    func toCode() -> String {
        switch type {
        case .repeatStart:
            return "for i in 1...\(repeatCount) {"
        default:
            return type.codeString
        }
    }
    
    static func == (lhs: CodeBlock, rhs: CodeBlock) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Block Editor ViewModel
class BlockEditorViewModel: ObservableObject {
    @Published var blocks: [CodeBlock] = []
    @Published var selectedBlockId: UUID?
    
    func addBlock(_ type: BlockType) {
        blocks.append(CodeBlock(type: type))
    }
    
    func removeBlock(at index: Int) {
        guard index >= 0 && index < blocks.count else { return }
        blocks.remove(at: index)
    }
    
    func removeBlock(id: UUID) {
        blocks.removeAll { $0.id == id }
    }
    
    func moveBlock(from source: IndexSet, to destination: Int) {
        blocks.move(fromOffsets: source, toOffset: destination)
    }
    
    func clear() {
        blocks.removeAll()
    }
    
    func toCode() -> String {
        var code = ""
        var indentLevel = 0
        
        for block in blocks {
            if block.type == .repeatEnd {
                indentLevel = max(0, indentLevel - 1)
            }
            
            let indent = String(repeating: "    ", count: indentLevel)
            code += indent + block.toCode() + "\n"
            
            if block.type == .repeatStart {
                indentLevel += 1
            }
        }
        
        return code
    }
}

// MARK: - Single Block View
struct BlockView: View {
    let block: CodeBlock
    let index: Int
    let onRemove: () -> Void
    @State private var isHovering = false
    
    var body: some View {
        HStack(spacing: 0) {
            // Left notch (connects to block above)
            VStack {
                if index > 0 {
                    Rectangle()
                        .fill(block.type.color.opacity(0.3))
                        .frame(width: 20, height: 4)
                }
                Spacer()
            }
            .frame(width: 20)
            .opacity(0)
            
            // Main block body
            HStack(spacing: 10) {
                Image(systemName: block.type.icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                
                Text(block.type.displayName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                
                // 반복 블록일 경우 횟수 표시
                if block.type == .repeatStart {
                    Text("\(block.repeatCount)번")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(4)
                }
                
                Spacer()
                
                // 삭제 버튼
                if isHovering {
                    Button(action: onRemove) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(blockShape)
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
    }
    
    var blockShape: some View {
        BlockShape(isControlStart: block.type == .repeatStart, isControlEnd: block.type == .repeatEnd)
            .fill(block.type.color)
            .shadow(color: block.type.color.opacity(0.3), radius: 2, y: 2)
    }
}

// MARK: - Block Shape (Scratch-like)
struct BlockShape: Shape {
    let isControlStart: Bool
    let isControlEnd: Bool
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let notchWidth: CGFloat = 16
        let notchHeight: CGFloat = 4
        let notchOffset: CGFloat = 20
        let cornerRadius: CGFloat = 4
        
        // 시작점 (왼쪽 위)
        path.move(to: CGPoint(x: 0, y: cornerRadius))
        path.addArc(center: CGPoint(x: cornerRadius, y: cornerRadius),
                   radius: cornerRadius,
                   startAngle: .degrees(180),
                   endAngle: .degrees(270),
                   clockwise: false)
        
        // 위쪽 노치 (들어가는 부분)
        if !isControlEnd {
            path.addLine(to: CGPoint(x: notchOffset, y: 0))
            path.addLine(to: CGPoint(x: notchOffset, y: -notchHeight))
            path.addLine(to: CGPoint(x: notchOffset + notchWidth, y: -notchHeight))
            path.addLine(to: CGPoint(x: notchOffset + notchWidth, y: 0))
        }
        
        path.addLine(to: CGPoint(x: rect.width - cornerRadius, y: 0))
        path.addArc(center: CGPoint(x: rect.width - cornerRadius, y: cornerRadius),
                   radius: cornerRadius,
                   startAngle: .degrees(270),
                   endAngle: .degrees(0),
                   clockwise: false)
        
        path.addLine(to: CGPoint(x: rect.width, y: rect.height - cornerRadius))
        path.addArc(center: CGPoint(x: rect.width - cornerRadius, y: rect.height - cornerRadius),
                   radius: cornerRadius,
                   startAngle: .degrees(0),
                   endAngle: .degrees(90),
                   clockwise: false)
        
        // 아래쪽 노치 (나가는 부분)
        if !isControlStart {
            path.addLine(to: CGPoint(x: notchOffset + notchWidth, y: rect.height))
            path.addLine(to: CGPoint(x: notchOffset + notchWidth, y: rect.height + notchHeight))
            path.addLine(to: CGPoint(x: notchOffset, y: rect.height + notchHeight))
            path.addLine(to: CGPoint(x: notchOffset, y: rect.height))
        }
        
        path.addLine(to: CGPoint(x: cornerRadius, y: rect.height))
        path.addArc(center: CGPoint(x: cornerRadius, y: rect.height - cornerRadius),
                   radius: cornerRadius,
                   startAngle: .degrees(90),
                   endAngle: .degrees(180),
                   clockwise: false)
        
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Block Palette (사용 가능한 블록들)
struct BlockPalette: View {
    let availableBlocks: [BlockType]
    let onBlockTap: (BlockType) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("블록")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.secondary)
            
            // 기본 명령어
            ForEach(availableBlocks.filter { !$0.isControl }, id: \.rawValue) { blockType in
                PaletteBlockButton(type: blockType) {
                    onBlockTap(blockType)
                }
            }
            
            // 제어 블록 (반복 등)
            if availableBlocks.contains(where: { $0.isControl }) {
                Divider()
                    .padding(.vertical, 4)
                
                Text("제어")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.secondary)
                
                ForEach(availableBlocks.filter { $0.isControl }, id: \.rawValue) { blockType in
                    PaletteBlockButton(type: blockType) {
                        onBlockTap(blockType)
                    }
                }
            }
        }
        .padding(12)
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(12)
    }
}

// MARK: - Palette Block Button
struct PaletteBlockButton: View {
    let type: BlockType
    let action: () -> Void
    @State private var isHovering = false
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: type.icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 24, height: 24)
                    .background(type.color)
                    .cornerRadius(6)
                
                Text(type.displayName)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(type.color)
                    .opacity(isHovering ? 1 : 0.5)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isHovering ? type.color.opacity(0.1) : Color.clear)
            )
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
    }
}

// MARK: - Block Code Area (스택된 블록들)
struct BlockCodeArea: View {
    @ObservedObject var viewModel: BlockEditorViewModel
    @State private var draggedBlock: CodeBlock?
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("코드")
                    .font(.system(size: 13, weight: .bold))
                
                Spacer()
                
                if !viewModel.blocks.isEmpty {
                    Button(action: { viewModel.clear() }) {
                        Label("전체 삭제", systemImage: "trash")
                            .font(.system(size: 11))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            // Blocks stack
            ScrollView {
                if viewModel.blocks.isEmpty {
                    // Empty state
                    VStack(spacing: 12) {
                        Image(systemName: "square.stack.3d.up.slash")
                            .font(.system(size: 32))
                            .foregroundColor(.secondary.opacity(0.5))
                        
                        Text("블록을 클릭해서 추가하세요")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    LazyVStack(spacing: 2) {
                        ForEach(Array(viewModel.blocks.enumerated()), id: \.element.id) { index, block in
                            BlockView(
                                block: block,
                                index: index,
                                onRemove: { viewModel.removeBlock(at: index) }
                            )
                            .padding(.horizontal, 12)
                            .padding(.leading, indentation(for: block, at: index))
                        }
                    }
                    .padding(.vertical, 12)
                }
            }
            .background(Color(nsColor: .textBackgroundColor))
        }
    }
    
    // 반복문 내부 들여쓰기 계산
    private func indentation(for block: CodeBlock, at index: Int) -> CGFloat {
        var level = 0
        for i in 0..<index {
            if viewModel.blocks[i].type == .repeatStart {
                level += 1
            } else if viewModel.blocks[i].type == .repeatEnd {
                level = max(0, level - 1)
            }
        }
        if block.type == .repeatEnd {
            level = max(0, level - 1)
        }
        return CGFloat(level) * 20
    }
}

// MARK: - Complete Block Editor
struct BlockEditor: View {
    @StateObject var viewModel: BlockEditorViewModel
    let availableBlocks: [BlockType]
    let isRunning: Bool
    
    init(viewModel: BlockEditorViewModel, availableBlocks: [BlockType] = [.moveForward, .turnLeft, .collectGem, .toggleSwitch], isRunning: Bool = false) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.availableBlocks = availableBlocks
        self.isRunning = isRunning
    }
    
    var body: some View {
        HSplitView {
            // Left: Block Palette
            BlockPalette(availableBlocks: availableBlocks) { blockType in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    viewModel.addBlock(blockType)
                }
            }
            .frame(minWidth: 160, idealWidth: 180, maxWidth: 220)
            .disabled(isRunning)
            .opacity(isRunning ? 0.5 : 1)
            
            // Right: Code Area
            BlockCodeArea(viewModel: viewModel)
                .frame(minWidth: 200)
                .disabled(isRunning)
                .opacity(isRunning ? 0.7 : 1)
        }
    }
}

// MARK: - Preview
#Preview {
    let vm = BlockEditorViewModel()
    vm.addBlock(.moveForward)
    vm.addBlock(.turnLeft)
    vm.addBlock(.collectGem)
    
    return BlockEditor(viewModel: vm, availableBlocks: [.moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch])
        .frame(width: 450, height: 400)
}
