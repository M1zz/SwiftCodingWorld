import SwiftUI

// MARK: - Block Model
enum BlockType: String, CaseIterable {
    // 기본 명령
    case moveForward = "moveForward()"
    case turnLeft = "turnLeft()"
    case turnRight = "turnRight()"
    case collectGem = "collectGem()"
    case toggleSwitch = "toggleSwitch()"
    
    // 반복문
    case forStart = "for"
    case forEnd = "forEnd"
    
    // 조건문
    case ifStart = "if"
    case elseStart = "else"
    case ifEnd = "ifEnd"
    
    // while
    case whileStart = "while"
    case whileEnd = "whileEnd"
    
    var displayName: String {
        switch self {
        case .moveForward: return "앞으로 가기"
        case .turnLeft: return "왼쪽으로 돌기"
        case .turnRight: return "오른쪽으로 돌기"
        case .collectGem: return "보석 줍기"
        case .toggleSwitch: return "스위치 누르기"
        case .forStart: return "반복하기"
        case .forEnd: return "반복 끝"
        case .ifStart: return "만약"
        case .elseStart: return "아니면"
        case .ifEnd: return "조건 끝"
        case .whileStart: return "~하는 동안"
        case .whileEnd: return "동안 끝"
        }
    }
    
    var icon: String {
        switch self {
        case .moveForward: return "arrow.up"
        case .turnLeft: return "arrow.turn.up.left"
        case .turnRight: return "arrow.turn.up.right"
        case .collectGem: return "diamond.fill"
        case .toggleSwitch: return "switch.2"
        case .forStart, .forEnd: return "repeat"
        case .ifStart, .ifEnd: return "questionmark.diamond"
        case .elseStart: return "arrow.triangle.branch"
        case .whileStart, .whileEnd: return "arrow.2.circlepath"
        }
    }
    
    var color: Color {
        switch self {
        case .moveForward: return .blue
        case .turnLeft, .turnRight: return .cyan
        case .collectGem: return .red
        case .toggleSwitch: return .green
        case .forStart, .forEnd: return .orange
        case .ifStart, .elseStart, .ifEnd: return .purple
        case .whileStart, .whileEnd: return .pink
        }
    }
    
    var isControl: Bool {
        switch self {
        case .forStart, .forEnd, .ifStart, .elseStart, .ifEnd, .whileStart, .whileEnd:
            return true
        default:
            return false
        }
    }
    
    var isBlockStart: Bool {
        switch self {
        case .forStart, .ifStart, .whileStart:
            return true
        default:
            return false
        }
    }
    
    var isBlockEnd: Bool {
        switch self {
        case .forEnd, .ifEnd, .whileEnd:
            return true
        default:
            return false
        }
    }
    
    var isElse: Bool {
        self == .elseStart
    }
}

// MARK: - Condition Type (for blocks)
enum BlockCondition: String, CaseIterable {
    case isOnGem = "isOnGem"
    case isOnSwitch = "isOnSwitch"
    case isBlocked = "isBlocked"
    case isBlockedLeft = "isBlockedLeft"
    case isBlockedRight = "isBlockedRight"
    case notIsBlocked = "!isBlocked"
    case notIsOnGem = "!isOnGem"
    
    var displayName: String {
        switch self {
        case .isOnGem: return "보석 위에 있으면"
        case .isOnSwitch: return "스위치 위에 있으면"
        case .isBlocked: return "앞이 막혀 있으면"
        case .isBlockedLeft: return "왼쪽이 막혀 있으면"
        case .isBlockedRight: return "오른쪽이 막혀 있으면"
        case .notIsBlocked: return "앞이 뚫려 있으면"
        case .notIsOnGem: return "보석이 없으면"
        }
    }
    
    var codeString: String {
        return rawValue
    }
}

// MARK: - Code Block
struct CodeBlock: Identifiable, Equatable {
    let id = UUID()
    let type: BlockType
    var repeatCount: Int = 3  // for repeat blocks
    var condition: BlockCondition = .isOnGem  // for if/while blocks
    
    func toCode() -> String {
        switch type {
        case .forStart:
            return "for i in 1...\(repeatCount) {"
        case .forEnd:
            return "}"
        case .ifStart:
            return "if \(condition.codeString) {"
        case .elseStart:
            return "} else {"
        case .ifEnd:
            return "}"
        case .whileStart:
            return "while \(condition.codeString) {"
        case .whileEnd:
            return "}"
        default:
            return type.rawValue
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
            // 블록 끝이면 들여쓰기 줄이기
            if block.type.isBlockEnd {
                indentLevel = max(0, indentLevel - 1)
            }
            
            let indent = String(repeating: "    ", count: indentLevel)
            code += indent + block.toCode() + "\n"
            
            // 블록 시작이면 들여쓰기 늘리기
            if block.type.isBlockStart || block.type.isElse {
                indentLevel += 1
            }
        }
        
        return code
    }
}

// MARK: - Single Block View
struct BlockView: View {
    @Binding var block: CodeBlock
    let index: Int
    let onRemove: () -> Void
    @State private var isHovering = false
    
    var body: some View {
        HStack(spacing: 0) {
            // Main block body
            HStack(spacing: 8) {
                Image(systemName: block.type.icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                
                Text(block.type.displayName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                
                // 반복 블록일 경우 횟수 선택
                if block.type == .forStart {
                    Menu {
                        ForEach([2, 3, 4, 5, 6, 7, 8, 9, 10], id: \.self) { n in
                            Button("\(n)번") {
                                block.repeatCount = n
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text("\(block.repeatCount)번")
                                .font(.system(size: 12, weight: .bold))
                            Image(systemName: "chevron.down")
                                .font(.system(size: 8))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.25))
                        .cornerRadius(4)
                    }
                    .menuStyle(.borderlessButton)
                }
                
                // 조건 블록일 경우 조건 선택
                if block.type == .ifStart || block.type == .whileStart {
                    Menu {
                        ForEach(BlockCondition.allCases, id: \.self) { cond in
                            Button(cond.displayName) {
                                block.condition = cond
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(block.condition.displayName)
                                .font(.system(size: 11, weight: .medium))
                            Image(systemName: "chevron.down")
                                .font(.system(size: 8))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.25))
                        .cornerRadius(4)
                    }
                    .menuStyle(.borderlessButton)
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
            .padding(.horizontal, 12)
            .padding(.vertical, block.type.isControl ? 8 : 10)
            .background(blockShape)
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
    }
    
    var blockShape: some View {
        BlockShape(
            isControlStart: block.type.isBlockStart,
            isControlEnd: block.type.isBlockEnd,
            isElse: block.type.isElse
        )
        .fill(block.type.color)
        .shadow(color: block.type.color.opacity(0.3), radius: 2, y: 2)
    }
}

// MARK: - Block Shape (Scratch-like)
struct BlockShape: Shape {
    let isControlStart: Bool
    let isControlEnd: Bool
    var isElse: Bool = false
    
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
        
        // 위쪽 노치 (들어가는 부분) - else는 위에도 노치 없음
        if !isControlEnd && !isElse {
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
        if !isControlStart && !isElse {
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
    
    var commandBlocks: [BlockType] {
        availableBlocks.filter { !$0.isControl }
    }
    
    var controlBlocks: [BlockType] {
        availableBlocks.filter { $0.isControl }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 기본 명령어
            Text("명령")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
            
            ForEach(commandBlocks, id: \.rawValue) { blockType in
                PaletteBlockButton(type: blockType) {
                    onBlockTap(blockType)
                }
            }
            
            // 제어 블록 (반복, 조건)
            if !controlBlocks.isEmpty {
                Divider()
                    .padding(.vertical, 4)
                
                Text("제어")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.secondary)
                
                // 반복문
                HStack(spacing: 4) {
                    PaletteBlockButton(type: .forStart) { onBlockTap(.forStart) }
                    PaletteBlockButton(type: .forEnd, compact: true) { onBlockTap(.forEnd) }
                }
                
                // 조건문
                if controlBlocks.contains(.ifStart) {
                    HStack(spacing: 4) {
                        PaletteBlockButton(type: .ifStart) { onBlockTap(.ifStart) }
                        PaletteBlockButton(type: .ifEnd, compact: true) { onBlockTap(.ifEnd) }
                    }
                    
                    PaletteBlockButton(type: .elseStart) { onBlockTap(.elseStart) }
                }
                
                // while문
                if controlBlocks.contains(.whileStart) {
                    HStack(spacing: 4) {
                        PaletteBlockButton(type: .whileStart) { onBlockTap(.whileStart) }
                        PaletteBlockButton(type: .whileEnd, compact: true) { onBlockTap(.whileEnd) }
                    }
                }
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Palette Block Button
struct PaletteBlockButton: View {
    let type: BlockType
    var compact: Bool = false
    let action: () -> Void
    @State private var isHovering = false
    
    var body: some View {
        Button(action: action) {
            if compact {
                // 콤팩트 버전 (끝 블록용)
                HStack(spacing: 4) {
                    Image(systemName: "arrow.turn.down.left")
                        .font(.system(size: 10))
                        .foregroundColor(type.color)
                    Text("}")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(type.color)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(type.color.opacity(isHovering ? 0.2 : 0.1))
                )
            } else {
                // 일반 버전
                HStack(spacing: 8) {
                    Image(systemName: type.icon)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 22, height: 22)
                        .background(type.color)
                        .cornerRadius(5)
                    
                    Text(type.displayName)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Spacer(minLength: 4)
                    
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(type.color)
                        .opacity(isHovering ? 1 : 0.4)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isHovering ? type.color.opacity(0.1) : Color.clear)
                )
            }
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
                        ForEach(viewModel.blocks.indices, id: \.self) { index in
                            BlockView(
                                block: $viewModel.blocks[index],
                                index: index,
                                onRemove: { viewModel.removeBlock(at: index) }
                            )
                            .padding(.horizontal, 12)
                            .padding(.leading, indentation(at: index))
                        }
                    }
                    .padding(.vertical, 12)
                }
            }
            .background(Color(nsColor: .textBackgroundColor))
        }
    }
    
    // 들여쓰기 계산
    private func indentation(at index: Int) -> CGFloat {
        var level = 0
        for i in 0..<index {
            let blockType = viewModel.blocks[i].type
            if blockType.isBlockStart {
                level += 1
            } else if blockType.isBlockEnd {
                level = max(0, level - 1)
            }
        }
        // 끝 블록은 한 단계 덜 들여쓰기
        if viewModel.blocks[index].type.isBlockEnd {
            level = max(0, level - 1)
        }
        return CGFloat(level) * 24
    }
}

// MARK: - Complete Block Editor
struct BlockEditor: View {
    @ObservedObject var viewModel: BlockEditorViewModel
    let availableBlocks: [BlockType]
    let isRunning: Bool
    
    init(viewModel: BlockEditorViewModel, availableBlocks: [BlockType] = [.moveForward, .turnLeft, .collectGem, .toggleSwitch], isRunning: Bool = false) {
        self.viewModel = viewModel
        self.availableBlocks = availableBlocks
        self.isRunning = isRunning
    }
    
    var body: some View {
        HStack(spacing: 0) {
            // Left: Block Palette
            ScrollView {
                BlockPalette(availableBlocks: availableBlocks) { blockType in
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        viewModel.addBlock(blockType)
                    }
                }
            }
            .frame(width: 180)
            .background(Color(nsColor: .controlBackgroundColor))
            .disabled(isRunning)
            .opacity(isRunning ? 0.5 : 1)
            
            Divider()
            
            // Right: Code Area
            BlockCodeArea(viewModel: viewModel)
                .frame(maxWidth: .infinity)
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
