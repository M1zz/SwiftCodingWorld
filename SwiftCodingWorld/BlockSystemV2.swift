import SwiftUI

// MARK: - Drag State (앱 전체에서 공유)
class DragState: ObservableObject {
    static let shared = DragState()
    @Published var draggingKind: BlockKind?
    @Published var draggingBlockId: UUID?
}

// MARK: - Block Types
enum BlockCategory {
    case command    // 단순 명령
    case control    // 제어문 (감싸는 블록)
}

enum BlockKind: String, CaseIterable, Codable {
    // 명령 블록
    case moveForward
    case turnLeft
    case turnRight
    case collectGem
    case toggleSwitch
    
    // 제어 블록 (감싸는)
    case repeatTimes    // for i in 1...n
    case repeatWhile    // while condition
    case ifThen         // if condition
    case ifElse         // if-else
    
    var category: BlockCategory {
        switch self {
        case .moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch:
            return .command
        case .repeatTimes, .repeatWhile, .ifThen, .ifElse:
            return .control
        }
    }
    
    var displayName: String {
        switch self {
        case .moveForward: return "앞으로 가기"
        case .turnLeft: return "왼쪽으로 돌기"
        case .turnRight: return "오른쪽으로 돌기"
        case .collectGem: return "보석 줍기"
        case .toggleSwitch: return "스위치 누르기"
        case .repeatTimes: return "반복하기"
        case .repeatWhile: return "~하는 동안"
        case .ifThen: return "만약 ~이면"
        case .ifElse: return "만약 ~이면 / 아니면"
        }
    }
    
    var icon: String {
        switch self {
        case .moveForward: return "arrow.up"
        case .turnLeft: return "arrow.turn.up.left"
        case .turnRight: return "arrow.turn.up.right"
        case .collectGem: return "diamond.fill"
        case .toggleSwitch: return "switch.2"
        case .repeatTimes: return "repeat"
        case .repeatWhile: return "arrow.2.circlepath"
        case .ifThen, .ifElse: return "questionmark.diamond"
        }
    }
    
    var color: Color {
        switch self {
        case .moveForward: return .blue
        case .turnLeft, .turnRight: return .cyan
        case .collectGem: return .red
        case .toggleSwitch: return .green
        case .repeatTimes, .repeatWhile: return .orange
        case .ifThen, .ifElse: return .purple
        }
    }
}

// MARK: - Condition
enum ConditionKind: String, CaseIterable, Codable {
    case isOnGem
    case isOnSwitch
    case isBlocked
    case isBlockedLeft
    case isBlockedRight
    case notBlocked
    
    var displayName: String {
        switch self {
        case .isOnGem: return "보석 위"
        case .isOnSwitch: return "스위치 위"
        case .isBlocked: return "앞이 막힘"
        case .isBlockedLeft: return "왼쪽 막힘"
        case .isBlockedRight: return "오른쪽 막힘"
        case .notBlocked: return "앞이 뚫림"
        }
    }
    
    var codeString: String {
        switch self {
        case .isOnGem: return "isOnGem"
        case .isOnSwitch: return "isOnSwitch"
        case .isBlocked: return "isBlocked"
        case .isBlockedLeft: return "isBlockedLeft"
        case .isBlockedRight: return "isBlockedRight"
        case .notBlocked: return "!isBlocked"
        }
    }
}

// MARK: - Block Model (재귀적 구조)
class Block: Identifiable, ObservableObject, Codable {
    let id: UUID
    var kind: BlockKind
    
    // 제어 블록용 속성
    @Published var repeatCount: Int = 3
    @Published var condition: ConditionKind = .isOnGem
    
    // 자식 블록들 (제어 블록 안에 들어가는)
    @Published var children: [Block] = []
    @Published var elseChildren: [Block] = []  // if-else용
    
    init(kind: BlockKind) {
        self.id = UUID()
        self.kind = kind
    }
    
    // Codable
    enum CodingKeys: String, CodingKey {
        case id, kind, repeatCount, condition, children, elseChildren
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        kind = try container.decode(BlockKind.self, forKey: .kind)
        repeatCount = try container.decodeIfPresent(Int.self, forKey: .repeatCount) ?? 3
        condition = try container.decodeIfPresent(ConditionKind.self, forKey: .condition) ?? .isOnGem
        children = try container.decodeIfPresent([Block].self, forKey: .children) ?? []
        elseChildren = try container.decodeIfPresent([Block].self, forKey: .elseChildren) ?? []
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(kind, forKey: .kind)
        try container.encode(repeatCount, forKey: .repeatCount)
        try container.encode(condition, forKey: .condition)
        try container.encode(children, forKey: .children)
        try container.encode(elseChildren, forKey: .elseChildren)
    }
    
    // 코드 생성
    func toCode(indent: Int = 0) -> String {
        let tab = String(repeating: "    ", count: indent)
        
        switch kind {
        case .moveForward:
            return "\(tab)moveForward()\n"
        case .turnLeft:
            return "\(tab)turnLeft()\n"
        case .turnRight:
            return "\(tab)turnRight()\n"
        case .collectGem:
            return "\(tab)collectGem()\n"
        case .toggleSwitch:
            return "\(tab)toggleSwitch()\n"
            
        case .repeatTimes:
            var code = "\(tab)for i in 1...\(repeatCount) {\n"
            for child in children {
                code += child.toCode(indent: indent + 1)
            }
            code += "\(tab)}\n"
            return code
            
        case .repeatWhile:
            var code = "\(tab)while \(condition.codeString) {\n"
            for child in children {
                code += child.toCode(indent: indent + 1)
            }
            code += "\(tab)}\n"
            return code
            
        case .ifThen:
            var code = "\(tab)if \(condition.codeString) {\n"
            for child in children {
                code += child.toCode(indent: indent + 1)
            }
            code += "\(tab)}\n"
            return code
            
        case .ifElse:
            var code = "\(tab)if \(condition.codeString) {\n"
            for child in children {
                code += child.toCode(indent: indent + 1)
            }
            code += "\(tab)} else {\n"
            for child in elseChildren {
                code += child.toCode(indent: indent + 1)
            }
            code += "\(tab)}\n"
            return code
        }
    }
}

// MARK: - Block Program (최상위)
class BlockProgram: ObservableObject {
    @Published var blocks: [Block] = []
    
    func addBlock(_ kind: BlockKind) {
        blocks.append(Block(kind: kind))
    }
    
    // ID로 블록 찾기 (전체 트리에서)
    func findBlock(id: UUID) -> Block? {
        func search(in blocks: [Block]) -> Block? {
            for block in blocks {
                if block.id == id { return block }
                if let found = search(in: block.children) { return found }
                if let found = search(in: block.elseChildren) { return found }
            }
            return nil
        }
        return search(in: blocks)
    }
    
    // ID로 블록 제거 (전체 트리에서) - 제거된 블록 반환
    @discardableResult
    func removeBlock(id: UUID) -> Block? {
        // 최상위에서 찾기
        if let index = blocks.firstIndex(where: { $0.id == id }) {
            return blocks.remove(at: index)
        }
        
        // 재귀적으로 자식에서 찾기
        func removeFromChildren(in parentBlocks: inout [Block]) -> Block? {
            for i in parentBlocks.indices {
                if let childIndex = parentBlocks[i].children.firstIndex(where: { $0.id == id }) {
                    return parentBlocks[i].children.remove(at: childIndex)
                }
                if let childIndex = parentBlocks[i].elseChildren.firstIndex(where: { $0.id == id }) {
                    return parentBlocks[i].elseChildren.remove(at: childIndex)
                }
                if let found = removeFromChildren(in: &parentBlocks[i].children) {
                    return found
                }
                if let found = removeFromChildren(in: &parentBlocks[i].elseChildren) {
                    return found
                }
            }
            return nil
        }
        
        return removeFromChildren(in: &blocks)
    }
    
    func moveBlock(from sourceIndex: Int, to destIndex: Int) {
        guard sourceIndex != destIndex,
              sourceIndex >= 0, sourceIndex < blocks.count,
              destIndex >= 0, destIndex <= blocks.count else { return }
        
        let block = blocks.remove(at: sourceIndex)
        let adjustedDest = destIndex > sourceIndex ? destIndex - 1 : destIndex
        blocks.insert(block, at: min(adjustedDest, blocks.count))
    }
    
    func clear() {
        blocks.removeAll()
    }
    
    func toCode() -> String {
        var code = ""
        for block in blocks {
            code += block.toCode()
        }
        return code
    }
}

// MARK: - Command Block View
struct CommandBlockView: View {
    @ObservedObject var block: Block
    let onRemove: () -> Void
    @State private var isHovering = false
    @State private var isDragging = false
    @ObservedObject private var dragState = DragState.shared
    
    var body: some View {
        HStack(spacing: 8) {
            // 드래그 핸들
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.5))
            
            Image(systemName: block.kind.icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white)
            
            Text(block.kind.displayName)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
            
            Spacer()
            
            if isHovering && !isDragging {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(block.kind.color)
                .shadow(color: block.kind.color.opacity(0.3), radius: 2, y: 1)
        )
        .opacity(isDragging ? 0.4 : 1)
        .onHover { isHovering = $0 }
        .onDrag {
            isDragging = true
            dragState.draggingKind = block.kind
            dragState.draggingBlockId = block.id
            return NSItemProvider(object: block.id.uuidString as NSString)
        }
        .onChange(of: dragState.draggingBlockId) { _, newValue in
            if newValue != block.id {
                isDragging = false
            }
        }
    }
}

// MARK: - Control Block View (감싸는 블록)
struct ControlBlockView: View {
    @ObservedObject var block: Block
    @ObservedObject var program: BlockProgram
    let onRemove: () -> Void
    @State private var isHovering = false
    @State private var showAddMenu = false
    @State private var showElseAddMenu = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 헤더 (조건/반복 설정)
            headerView
            
            // 자식 블록 영역
            childrenArea
            
            // else 영역 (if-else인 경우)
            if block.kind == .ifElse {
                elseHeader
                elseChildrenArea
            }
            
            // 닫는 부분
            closingBar
        }
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(block.kind.color.opacity(0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(block.kind.color, lineWidth: 2)
                )
        )
        .onHover { isHovering = $0 }
    }
    
    var headerView: some View {
        HStack(spacing: 8) {
            Image(systemName: block.kind.icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white)
            
            Text(headerText)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
            
            // 반복 횟수 또는 조건 선택
            if block.kind == .repeatTimes {
                Menu {
                    ForEach(2...10, id: \.self) { n in
                        Button("\(n)번") { block.repeatCount = n }
                    }
                } label: {
                    HStack(spacing: 2) {
                        Text("\(block.repeatCount)번")
                        Image(systemName: "chevron.down")
                            .font(.system(size: 8))
                    }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.25))
                    .cornerRadius(4)
                }
                .menuStyle(.borderlessButton)
            }
            
            if block.kind == .repeatWhile || block.kind == .ifThen || block.kind == .ifElse {
                Menu {
                    ForEach(ConditionKind.allCases, id: \.self) { cond in
                        Button(cond.displayName) { block.condition = cond }
                    }
                } label: {
                    HStack(spacing: 2) {
                        Text(block.condition.displayName)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 8))
                    }
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.25))
                    .cornerRadius(4)
                }
                .menuStyle(.borderlessButton)
            }
            
            Spacer()
            
            if isHovering {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(block.kind.color)
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 8, topTrailingRadius: 8))
    }
    
    var headerText: String {
        switch block.kind {
        case .repeatTimes: return "반복"
        case .repeatWhile: return "~하는 동안"
        case .ifThen, .ifElse: return "만약"
        default: return ""
        }
    }
    
    var childrenArea: some View {
        DropTargetArea(
            blocks: block.children,
            color: block.kind.color,
            program: program,
            onAdd: { newBlock in
                withAnimation { block.children.append(newBlock) }
            },
            content: {
                ForEach(block.children) { child in
                    BlockRowView(block: child, program: program) {
                        withAnimation { block.children.removeAll { $0.id == child.id } }
                    }
                }
            }
        )
        .padding(8)
    }
    
    var elseHeader: some View {
        HStack {
            Text("아니면")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white)
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(block.kind.color.opacity(0.8))
    }
    
    var elseChildrenArea: some View {
        DropTargetArea(
            blocks: block.elseChildren,
            color: block.kind.color,
            program: program,
            onAdd: { newBlock in
                withAnimation { block.elseChildren.append(newBlock) }
            },
            content: {
                ForEach(block.elseChildren) { child in
                    BlockRowView(block: child, program: program) {
                        withAnimation { block.elseChildren.removeAll { $0.id == child.id } }
                    }
                }
            }
        )
        .padding(8)
    }
    
    var closingBar: some View {
        Rectangle()
            .fill(block.kind.color)
            .frame(height: 8)
            .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 8, bottomTrailingRadius: 8))
    }
    
}

// MARK: - Drop Target Area (드롭 가능한 영역)
struct DropTargetArea<Content: View>: View {
    let blocks: [Block]
    let color: Color
    @ObservedObject var program: BlockProgram
    let onAdd: (Block) -> Void
    @ViewBuilder let content: () -> Content
    
    @ObservedObject private var dragState = DragState.shared
    @State private var isDropTarget = false
    
    // 드래그 중인지 확인
    var isDragging: Bool {
        dragState.draggingKind != nil
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            content()
            
            // 드롭/추가 영역
            dropZone
        }
        .background(
            // 전체 영역도 드롭 가능하게
            RoundedRectangle(cornerRadius: 6)
                .fill(isDropTarget ? color.opacity(0.15) : Color.clear)
        )
        .onDrop(of: [.text], isTargeted: $isDropTarget) { providers in
            handleDrop()
            return true
        }
    }
    
    private func handleDrop() {
        // 기존 블록 이동인 경우
        if let blockId = dragState.draggingBlockId {
            if let movedBlock = program.removeBlock(id: blockId) {
                onAdd(movedBlock)
            }
        }
        // 팔레트에서 새 블록 추가인 경우
        else if let kind = dragState.draggingKind {
            onAdd(Block(kind: kind))
        }
        
        dragState.draggingKind = nil
        dragState.draggingBlockId = nil
    }
    
    var dropZone: some View {
        Group {
            if isDragging {
                // 드래그 중일 때 더 큰 드롭 영역
                HStack {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.system(size: 14))
                    Text("여기에 드롭")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(isDropTarget ? .white : color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isDropTarget ? color : color.opacity(0.2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(color, lineWidth: isDropTarget ? 2 : 1)
                        )
                )
                .animation(.easeInOut(duration: 0.15), value: isDropTarget)
            } else {
                // 드래그 안 할 때 작은 메뉴 버튼
                Menu {
                    Section("명령") {
                        ForEach(BlockKind.allCases.filter { $0.category == .command }, id: \.self) { kind in
                            Button { onAdd(Block(kind: kind)) } label: {
                                Label(kind.displayName, systemImage: kind.icon)
                            }
                        }
                    }
                    Section("제어") {
                        ForEach(BlockKind.allCases.filter { $0.category == .control }, id: \.self) { kind in
                            Button { onAdd(Block(kind: kind)) } label: {
                                Label(kind.displayName, systemImage: kind.icon)
                            }
                        }
                    }
                } label: {
                    HStack {
                        Image(systemName: "plus.circle")
                            .font(.system(size: 11))
                        Text(blocks.isEmpty ? "블록 추가" : "+")
                            .font(.system(size: 11))
                    }
                    .foregroundColor(color.opacity(0.7))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, blocks.isEmpty ? 12 : 6)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(color.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [4]))
                                    .foregroundColor(color.opacity(0.25))
                            )
                    )
                }
                .menuStyle(.borderlessButton)
            }
        }
    }
}

// MARK: - Block Row View (분기)
struct BlockRowView: View {
    @ObservedObject var block: Block
    @ObservedObject var program: BlockProgram
    let onRemove: () -> Void
    
    var body: some View {
        if block.kind.category == .command {
            CommandBlockView(block: block, onRemove: onRemove)
        } else {
            ControlBlockView(block: block, program: program, onRemove: onRemove)
        }
    }
}

// MARK: - Code Area (전체 블록 영역)
struct BlockCodeAreaV2: View {
    @ObservedObject var program: BlockProgram
    @ObservedObject private var dragState = DragState.shared
    @State private var isDropTarget = false
    
    var body: some View {
        VStack(spacing: 0) {
            // 헤더
            HStack {
                Text("코드")
                    .font(.system(size: 13, weight: .bold))
                Spacer()
                
                if !program.blocks.isEmpty {
                    Button(action: { 
                        withAnimation { program.clear() }
                    }) {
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
            
            // 블록 영역
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    if program.blocks.isEmpty {
                        // 빈 상태 드롭 영역
                        emptyDropZone
                    } else {
                        ForEach(program.blocks) { block in
                            BlockRowView(block: block, program: program) {
                                withAnimation {
                                    program.blocks.removeAll { $0.id == block.id }
                                }
                            }
                        }
                        
                        // 하단 드롭 영역
                        smallDropZone
                    }
                }
                .padding(12)
            }
            .background(Color(nsColor: .textBackgroundColor))
        }
    }
    
    var emptyDropZone: some View {
        VStack(spacing: 12) {
            Image(systemName: isDropTarget ? "plus.circle.fill" : "curlybraces")
                .font(.system(size: 36))
                .foregroundColor(isDropTarget ? .accentColor : .secondary.opacity(0.4))
            
            Text(isDropTarget ? "여기에 놓으세요!" : "블록을 드래그하거나 클릭하세요")
                .font(.system(size: 13))
                .foregroundColor(isDropTarget ? .accentColor : .secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 50)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isDropTarget ? Color.accentColor.opacity(0.1) : Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(style: StrokeStyle(lineWidth: 2, dash: [8]))
                        .foregroundColor(isDropTarget ? .accentColor : .gray.opacity(0.2))
                )
        )
        .onDrop(of: [.text], isTargeted: $isDropTarget) { providers in
            handleDrop()
            return true
        }
    }
    
    var smallDropZone: some View {
        HStack {
            Image(systemName: "plus")
                .font(.system(size: 12))
            if isDropTarget {
                Text("여기에 놓기")
                    .font(.system(size: 11))
            }
        }
        .foregroundColor(isDropTarget ? .accentColor : .secondary.opacity(0.5))
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isDropTarget ? Color.accentColor.opacity(0.1) : Color.gray.opacity(0.03))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(style: StrokeStyle(lineWidth: 1, dash: [5]))
                        .foregroundColor(isDropTarget ? .accentColor : .gray.opacity(0.15))
                )
        )
        .onDrop(of: [.text], isTargeted: $isDropTarget) { providers in
            handleDrop()
            return true
        }
    }
    
    private func handleDrop() {
        // 기존 블록 이동인 경우
        if let blockId = dragState.draggingBlockId {
            if let movedBlock = program.removeBlock(id: blockId) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    program.blocks.append(movedBlock)
                }
            }
        }
        // 팔레트에서 새 블록 추가인 경우
        else if let kind = dragState.draggingKind {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                program.addBlock(kind)
            }
        }
        
        dragState.draggingKind = nil
        dragState.draggingBlockId = nil
    }
}

// MARK: - Block Palette V2
struct BlockPaletteV2: View {
    let availableKinds: [BlockKind]
    @ObservedObject var program: BlockProgram
    
    var commandKinds: [BlockKind] {
        availableKinds.filter { $0.category == .command }
    }
    
    var controlKinds: [BlockKind] {
        availableKinds.filter { $0.category == .control }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 명령 블록
            Text("명령")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
            
            ForEach(commandKinds, id: \.rawValue) { kind in
                PaletteBlockButtonV2(kind: kind) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        program.addBlock(kind)
                    }
                }
            }
            
            if !controlKinds.isEmpty {
                Divider()
                    .padding(.vertical, 4)
                
                Text("제어")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.secondary)
                
                ForEach(controlKinds, id: \.rawValue) { kind in
                    PaletteBlockButtonV2(kind: kind) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            program.addBlock(kind)
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding(12)
    }
}

// MARK: - Palette Block Button V2 (탭 + 드래그)
struct PaletteBlockButtonV2: View {
    let kind: BlockKind
    let onTap: () -> Void
    @State private var isHovering = false
    @State private var isDragging = false
    @ObservedObject private var dragState = DragState.shared
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: kind.icon)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 22, height: 22)
                .background(kind.color)
                .cornerRadius(5)
            
            Text(kind.displayName)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.primary)
                .lineLimit(1)
            
            Spacer()
            
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 12))
                .foregroundColor(kind.color)
                .opacity(isHovering ? 1 : 0.4)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isHovering ? kind.color.opacity(0.15) : Color.clear)
        )
        .opacity(isDragging ? 0.5 : 1)
        .onHover { isHovering = $0 }
        .onTapGesture { onTap() }
        .onDrag {
            isDragging = true
            dragState.draggingKind = kind
            dragState.draggingBlockId = nil
            return NSItemProvider(object: kind.rawValue as NSString)
        }
        .onChange(of: dragState.draggingKind) { _, newValue in
            if newValue == nil {
                isDragging = false
            }
        }
    }
}

// MARK: - Block Editor V2
struct BlockEditorV2: View {
    @ObservedObject var program: BlockProgram
    let availableKinds: [BlockKind]
    let isRunning: Bool
    
    var body: some View {
        HStack(spacing: 0) {
            // 팔레트
            ScrollView {
                BlockPaletteV2(availableKinds: availableKinds, program: program)
            }
            .frame(width: 170)
            .background(Color(nsColor: .controlBackgroundColor))
            .disabled(isRunning)
            .opacity(isRunning ? 0.5 : 1)
            
            Divider()
            
            // 코드 영역
            BlockCodeAreaV2(program: program)
                .disabled(isRunning)
                .opacity(isRunning ? 0.7 : 1)
        }
    }
}

// MARK: - Preview
#Preview {
    let program = BlockProgram()
    
    return BlockEditorV2(
        program: program,
        availableKinds: [.moveForward, .turnLeft, .turnRight, .collectGem, .repeatTimes, .ifThen, .ifElse],
        isRunning: false
    )
    .frame(width: 500, height: 500)
}
