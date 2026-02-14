import SwiftUI

// MARK: - Block Kind (명령어 종류)
enum BlockKind: String, CaseIterable, Codable {
    // 기본 동작
    case moveForward
    case turnLeft
    case turnRight
    case collectGem
    case toggleSwitch
    
    // 제어 흐름
    case repeatTimes      // for i in 1...n
    case repeatWhile      // while condition
    case ifThen           // if condition
    case ifElse           // if-else
    
    // 함수
    case defineFunction   // 함수 정의
    case callFunction     // 함수 호출
    
    // 변수
    case setVariable      // 변수 설정
    
    // 기타
    case wait             // 대기
    case printMessage     // 메시지 출력
    
    var displayName: String {
        switch self {
        case .moveForward: return "앞으로 가기"
        case .turnLeft: return "왼쪽으로 돌기"
        case .turnRight: return "오른쪽으로 돌기"
        case .collectGem: return "보석 줍기"
        case .toggleSwitch: return "스위치 누르기"
        case .repeatTimes: return "반복"
        case .repeatWhile: return "~하는 동안"
        case .ifThen: return "만약 ~라면"
        case .ifElse: return "만약 ~라면 / 아니면"
        case .defineFunction: return "함수 정의"
        case .callFunction: return "함수 호출"
        case .setVariable: return "변수 설정"
        case .wait: return "기다리기"
        case .printMessage: return "메시지 출력"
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
        case .repeatWhile: return "repeat"
        case .ifThen: return "questionmark.diamond"
        case .ifElse: return "arrow.triangle.branch"
        case .defineFunction: return "function"
        case .callFunction: return "arrow.right.circle"
        case .setVariable: return "equal.circle"
        case .wait: return "clock"
        case .printMessage: return "text.bubble"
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
        case .defineFunction, .callFunction: return .pink
        case .setVariable: return .indigo
        case .wait: return .yellow
        case .printMessage: return .mint
        }
    }
    
    var isControl: Bool {
        switch self {
        case .repeatTimes, .repeatWhile, .ifThen, .ifElse, .defineFunction:
            return true
        default:
            return false
        }
    }
    
    var hasElse: Bool {
        self == .ifElse
    }
    
    var category: BlockCategory {
        switch self {
        case .moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch:
            return .action
        case .repeatTimes, .repeatWhile, .ifThen, .ifElse:
            return .control
        case .defineFunction, .callFunction:
            return .function
        case .setVariable:
            return .variable
        case .wait, .printMessage:
            return .utility
        }
    }
}

// MARK: - Block Category
enum BlockCategory: String, CaseIterable {
    case action = "동작"
    case control = "제어"
    case function = "함수"
    case variable = "변수"
    case utility = "기타"
    case custom = "내 블록"
    
    var color: Color {
        switch self {
        case .action: return .blue
        case .control: return .orange
        case .function: return .pink
        case .variable: return .indigo
        case .utility: return .mint
        case .custom: return .teal
        }
    }
}

// MARK: - Condition Type
enum ConditionType: String, CaseIterable, Codable {
    case isOnGem = "isOnGem"
    case isOnSwitch = "isOnSwitch"
    case isBlocked = "isBlocked"
    case isBlockedLeft = "isBlockedLeft"
    case isBlockedRight = "isBlockedRight"
    case notBlocked = "!isBlocked"
    
    var displayName: String {
        switch self {
        case .isOnGem: return "보석 위에 있으면"
        case .isOnSwitch: return "스위치 위에 있으면"
        case .isBlocked: return "앞이 막혔으면"
        case .isBlockedLeft: return "왼쪽이 막혔으면"
        case .isBlockedRight: return "오른쪽이 막혔으면"
        case .notBlocked: return "앞이 안 막혔으면"
        }
    }
}

// MARK: - Custom Block Definition (사용자 정의 블록)
struct CustomBlockDefinition: Identifiable, Codable, Hashable {
    static func == (lhs: CustomBlockDefinition, rhs: CustomBlockDefinition) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    let id: UUID
    var name: String
    var icon: String
    var color: String  // Color name
    var blocks: [CodableCommandBlock]  // 저장 가능한 블록 배열
    
    init(id: UUID = UUID(), name: String, icon: String = "star.fill", color: String = "teal", blocks: [CodableCommandBlock] = []) {
        self.id = id
        self.name = name
        self.icon = icon
        self.color = color
        self.blocks = blocks
    }
    
    var colorValue: Color {
        switch color {
        case "red": return .red
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "teal": return .teal
        case "indigo": return .indigo
        default: return .teal
        }
    }
}

// MARK: - Codable Command Block (저장용)
struct CodableCommandBlock: Codable {
    let kind: BlockKind
    var repeatCount: Int
    var condition: ConditionType
    var functionName: String
    var variableName: String
    var variableValue: Int
    var waitSeconds: Double
    var message: String
    var children: [CodableCommandBlock]
    var elseChildren: [CodableCommandBlock]
    
    init(from block: CommandBlock) {
        self.kind = block.kind
        self.repeatCount = block.repeatCount
        self.condition = block.condition
        self.functionName = block.functionName
        self.variableName = block.variableName
        self.variableValue = block.variableValue
        self.waitSeconds = block.waitSeconds
        self.message = block.message
        self.children = block.children.map { CodableCommandBlock(from: $0) }
        self.elseChildren = block.elseChildren.map { CodableCommandBlock(from: $0) }
    }
    
    func toCommandBlock() -> CommandBlock {
        let block = CommandBlock(kind: kind, repeatCount: repeatCount, condition: condition)
        block.functionName = functionName
        block.variableName = variableName
        block.variableValue = variableValue
        block.waitSeconds = waitSeconds
        block.message = message
        block.children = children.map { $0.toCommandBlock() }
        block.elseChildren = elseChildren.map { $0.toCommandBlock() }
        return block
    }
}

// MARK: - Custom Block Store
class CustomBlockStore: ObservableObject {
    @Published var definitions: [CustomBlockDefinition] = []
    
    private let saveKey = "CustomBlockDefinitions"
    
    init() {
        load()
    }
    
    func add(_ definition: CustomBlockDefinition) {
        definitions.append(definition)
        save()
    }
    
    func update(_ definition: CustomBlockDefinition) {
        if let index = definitions.firstIndex(where: { $0.id == definition.id }) {
            definitions[index] = definition
            save()
        }
    }
    
    func delete(_ definition: CustomBlockDefinition) {
        definitions.removeAll { $0.id == definition.id }
        save()
    }
    
    func save() {
        if let data = try? JSONEncoder().encode(definitions) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }
    
    func load() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([CustomBlockDefinition].self, from: data) {
            definitions = decoded
        }
    }
}

// MARK: - Command Block (Nested Tree Structure)
class CommandBlock: Identifiable, ObservableObject, Equatable {
    let id: UUID
    let kind: BlockKind
    @Published var repeatCount: Int
    @Published var condition: ConditionType
    @Published var children: [CommandBlock]
    @Published var elseChildren: [CommandBlock]
    
    // 함수/변수/기타용 속성
    @Published var functionName: String
    @Published var variableName: String
    @Published var variableValue: Int
    @Published var waitSeconds: Double
    @Published var message: String
    
    // 커스텀 블록용
    var customBlockId: UUID?
    
    init(kind: BlockKind, repeatCount: Int = 3, condition: ConditionType = .isOnGem) {
        self.id = UUID()
        self.kind = kind
        self.repeatCount = repeatCount
        self.condition = condition
        self.children = []
        self.elseChildren = []
        self.functionName = "myFunction"
        self.variableName = "counter"
        self.variableValue = 0
        self.waitSeconds = 1.0
        self.message = "Hello!"
    }
    
    static func == (lhs: CommandBlock, rhs: CommandBlock) -> Bool {
        lhs.id == rhs.id
    }
    
    func toCode(indent: Int = 0) -> String {
        let pad = String(repeating: "    ", count: indent)
        
        switch kind {
        case .moveForward: return "\(pad)moveForward()"
        case .turnLeft: return "\(pad)turnLeft()"
        case .turnRight: return "\(pad)turnRight()"
        case .collectGem: return "\(pad)collectGem()"
        case .toggleSwitch: return "\(pad)toggleSwitch()"
        case .repeatTimes:
            var code = "\(pad)for i in 1...\(repeatCount) {\n"
            for child in children {
                code += child.toCode(indent: indent + 1) + "\n"
            }
            code += "\(pad)}"
            return code
        case .repeatWhile:
            var code = "\(pad)while \(condition.rawValue) {\n"
            for child in children {
                code += child.toCode(indent: indent + 1) + "\n"
            }
            code += "\(pad)}"
            return code
        case .ifThen:
            var code = "\(pad)if \(condition.rawValue) {\n"
            for child in children {
                code += child.toCode(indent: indent + 1) + "\n"
            }
            code += "\(pad)}"
            return code
        case .ifElse:
            var code = "\(pad)if \(condition.rawValue) {\n"
            for child in children {
                code += child.toCode(indent: indent + 1) + "\n"
            }
            code += "\(pad)} else {\n"
            for child in elseChildren {
                code += child.toCode(indent: indent + 1) + "\n"
            }
            code += "\(pad)}"
            return code
        case .defineFunction:
            var code = "\(pad)func \(functionName)() {\n"
            for child in children {
                code += child.toCode(indent: indent + 1) + "\n"
            }
            code += "\(pad)}"
            return code
        case .callFunction:
            return "\(pad)\(functionName)()"
        case .setVariable:
            return "\(pad)var \(variableName) = \(variableValue)"
        case .wait:
            return "\(pad)wait(\(waitSeconds))"
        case .printMessage:
            return "\(pad)print(\"\(message)\")"
        }
    }
}

// MARK: - Block Program (Root Container)
class BlockProgram: ObservableObject {
    @Published var blocks: [CommandBlock] = []
    
    func addBlock(_ kind: BlockKind) {
        blocks.append(CommandBlock(kind: kind))
    }
    
    func addCustomBlock(_ definition: CustomBlockDefinition) {
        // 커스텀 블록의 내용을 펼쳐서 추가
        for codableBlock in definition.blocks {
            blocks.append(codableBlock.toCommandBlock())
        }
    }
    
    func insertBlock(_ kind: BlockKind, at index: Int) {
        let block = CommandBlock(kind: kind)
        if index <= blocks.count {
            blocks.insert(block, at: index)
        } else {
            blocks.append(block)
        }
    }
    
    func removeBlock(id: UUID) {
        if let idx = blocks.firstIndex(where: { $0.id == id }) {
            blocks.remove(at: idx)
            return
        }
        removeBlockRecursive(id: id, from: &blocks)
    }
    
    private func removeBlockRecursive(id: UUID, from list: inout [CommandBlock]) {
        for block in list {
            if let idx = block.children.firstIndex(where: { $0.id == id }) {
                block.children.remove(at: idx)
                return
            }
            if let idx = block.elseChildren.firstIndex(where: { $0.id == id }) {
                block.elseChildren.remove(at: idx)
                return
            }
            removeBlockRecursive(id: id, from: &block.children)
            removeBlockRecursive(id: id, from: &block.elseChildren)
        }
    }
    
    func findBlock(id: UUID) -> CommandBlock? {
        return findBlockRecursive(id: id, in: blocks)
    }
    
    private func findBlockRecursive(id: UUID, in list: [CommandBlock]) -> CommandBlock? {
        for block in list {
            if block.id == id { return block }
            if let found = findBlockRecursive(id: id, in: block.children) { return found }
            if let found = findBlockRecursive(id: id, in: block.elseChildren) { return found }
        }
        return nil
    }
    
    func moveBlock(id: UUID, to targetChildren: inout [CommandBlock], at index: Int) {
        guard let block = findBlock(id: id) else { return }
        removeBlock(id: id)
        let insertIndex = min(index, targetChildren.count)
        targetChildren.insert(block, at: insertIndex)
    }
    
    func clear() {
        blocks.removeAll()
    }
    
    func toCode() -> String {
        blocks.map { $0.toCode() }.joined(separator: "\n")
    }
    
    func toCodableBlocks() -> [CodableCommandBlock] {
        blocks.map { CodableCommandBlock(from: $0) }
    }
}

// MARK: - Drag State (Shared across views)
class DragState: ObservableObject {
    static let shared = DragState()
    
    @Published var isDragging: Bool = false
    @Published var draggingKind: BlockKind?
    @Published var draggingBlockId: UUID?
    @Published var draggingCustomBlockId: UUID?
    
    func startDragging(kind: BlockKind) {
        isDragging = true
        draggingKind = kind
        draggingBlockId = nil
        draggingCustomBlockId = nil
    }
    
    func startDraggingExisting(id: UUID, kind: BlockKind) {
        isDragging = true
        draggingKind = kind
        draggingBlockId = id
        draggingCustomBlockId = nil
    }
    
    func startDraggingCustom(customId: UUID) {
        isDragging = true
        draggingKind = nil
        draggingBlockId = nil
        draggingCustomBlockId = customId
    }
    
    func endDragging() {
        isDragging = false
        draggingKind = nil
        draggingBlockId = nil
        draggingCustomBlockId = nil
    }
}

// MARK: - Drop Target Area (확장되는 드롭 영역)
struct DropTargetArea: View {
    @ObservedObject var dragState = DragState.shared
    @ObservedObject var program: BlockProgram
    let targetChildren: Binding<[CommandBlock]>
    let insertIndex: Int
    let label: String
    var customBlockStore: CustomBlockStore? = nil
    
    @State private var isTargeted = false
    
    var body: some View {
        Group {
            if dragState.isDragging {
                RoundedRectangle(cornerRadius: 8)
                    .fill(isTargeted ? Color.accentColor.opacity(0.3) : Color.secondary.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(
                                style: StrokeStyle(lineWidth: 2, dash: [6, 3])
                            )
                            .foregroundColor(isTargeted ? .accentColor : .secondary.opacity(0.4))
                    )
                    .overlay(
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.down.to.line")
                                .font(.system(size: 12))
                            Text(label)
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(isTargeted ? .accentColor : .secondary)
                    )
                    .frame(height: 50)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .onDrop(of: [.text], isTargeted: $isTargeted) { providers in
                        handleDrop()
                        return true
                    }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: dragState.isDragging)
    }
    
    private func handleDrop() {
        if let existingId = dragState.draggingBlockId {
            if let block = program.findBlock(id: existingId) {
                program.removeBlock(id: existingId)
                var arr = targetChildren.wrappedValue
                arr.insert(block, at: min(insertIndex, arr.count))
                targetChildren.wrappedValue = arr
            }
        } else if let customId = dragState.draggingCustomBlockId,
                  let store = customBlockStore,
                  let definition = store.definitions.first(where: { $0.id == customId }) {
            // 커스텀 블록 드롭
            var arr = targetChildren.wrappedValue
            for codableBlock in definition.blocks {
                arr.insert(codableBlock.toCommandBlock(), at: min(insertIndex, arr.count))
            }
            targetChildren.wrappedValue = arr
        } else if let kind = dragState.draggingKind {
            var arr = targetChildren.wrappedValue
            let newBlock = CommandBlock(kind: kind)
            arr.insert(newBlock, at: min(insertIndex, arr.count))
            targetChildren.wrappedValue = arr
        }
        dragState.endDragging()
    }
}

// MARK: - Command Block View (단일 명령 블록)
struct CommandBlockView: View {
    @ObservedObject var block: CommandBlock
    let onRemove: () -> Void
    @ObservedObject var dragState = DragState.shared
    
    @State private var isHovering = false
    @State private var isDragging = false
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.6))
                .frame(width: 16)
            
            Image(systemName: block.kind.icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white)
            
            Text(blockDisplayText)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
            
            // 추가 입력 필드
            extraInputView
            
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
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(block.kind.color)
                .shadow(color: block.kind.color.opacity(0.3), radius: 2, y: 1)
        )
        .opacity(isDragging ? 0.5 : 1.0)
        .onHover { isHovering = $0 }
        .onDrag {
            isDragging = true
            dragState.startDraggingExisting(id: block.id, kind: block.kind)
            return NSItemProvider(object: block.id.uuidString as NSString)
        }
        .onChange(of: dragState.isDragging) { _, newValue in
            if !newValue { isDragging = false }
        }
    }
    
    var blockDisplayText: String {
        switch block.kind {
        case .callFunction:
            return "\(block.functionName)()"
        case .setVariable:
            return "\(block.variableName) ="
        case .wait:
            return "기다리기"
        case .printMessage:
            return "출력:"
        default:
            return block.kind.displayName
        }
    }
    
    @ViewBuilder
    var extraInputView: some View {
        switch block.kind {
        case .setVariable:
            TextField("값", value: $block.variableValue, format: .number)
                .textFieldStyle(.roundedBorder)
                .frame(width: 50)
        case .wait:
            TextField("초", value: $block.waitSeconds, format: .number)
                .textFieldStyle(.roundedBorder)
                .frame(width: 50)
            Text("초")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.8))
        case .printMessage:
            TextField("메시지", text: $block.message)
                .textFieldStyle(.roundedBorder)
                .frame(width: 100)
        default:
            EmptyView()
        }
    }
}

// MARK: - Control Block View (반복/조건 - 자식 포함)
struct ControlBlockView: View {
    @ObservedObject var block: CommandBlock
    @ObservedObject var program: BlockProgram
    let onRemove: () -> Void
    @ObservedObject var dragState = DragState.shared
    var customBlockStore: CustomBlockStore? = nil
    
    @State private var isHovering = false
    @State private var isDragging = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 헤더
            HStack(spacing: 8) {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.6))
                    .frame(width: 16)
                
                Image(systemName: block.kind.icon)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                
                Text(headerText)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                
                // 조건/횟수/이름 입력
                headerInputView
                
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
            .padding(.vertical, 10)
            .background(block.kind.color)
            
            // 자식 블록 영역 (then)
            VStack(alignment: .leading, spacing: 4) {
                DropTargetArea(
                    program: program,
                    targetChildren: $block.children,
                    insertIndex: 0,
                    label: "여기에 드롭",
                    customBlockStore: customBlockStore
                )
                
                ForEach(Array(block.children.enumerated()), id: \.element.id) { index, child in
                    if child.kind.isControl {
                        ControlBlockView(block: child, program: program, onRemove: {
                            block.children.removeAll { $0.id == child.id }
                        }, customBlockStore: customBlockStore)
                    } else {
                        CommandBlockView(block: child, onRemove: {
                            block.children.removeAll { $0.id == child.id }
                        })
                    }
                    
                    DropTargetArea(
                        program: program,
                        targetChildren: $block.children,
                        insertIndex: index + 1,
                        label: "여기에 드롭",
                        customBlockStore: customBlockStore
                    )
                }
                
                if block.children.isEmpty && !dragState.isDragging {
                    Text("블록을 여기에 드래그하세요")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
            }
            .padding(8)
            .background(block.kind.color.opacity(0.15))
            .padding(.leading, 16)
            
            // else 영역
            if block.kind.hasElse {
                HStack {
                    Text("아니면")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(block.kind.color.opacity(0.8))
                
                VStack(alignment: .leading, spacing: 4) {
                    DropTargetArea(
                        program: program,
                        targetChildren: $block.elseChildren,
                        insertIndex: 0,
                        label: "여기에 드롭",
                        customBlockStore: customBlockStore
                    )
                    
                    ForEach(Array(block.elseChildren.enumerated()), id: \.element.id) { index, child in
                        if child.kind.isControl {
                            ControlBlockView(block: child, program: program, onRemove: {
                                block.elseChildren.removeAll { $0.id == child.id }
                            }, customBlockStore: customBlockStore)
                        } else {
                            CommandBlockView(block: child, onRemove: {
                                block.elseChildren.removeAll { $0.id == child.id }
                            })
                        }
                        
                        DropTargetArea(
                            program: program,
                            targetChildren: $block.elseChildren,
                            insertIndex: index + 1,
                            label: "여기에 드롭",
                            customBlockStore: customBlockStore
                        )
                    }
                    
                    if block.elseChildren.isEmpty && !dragState.isDragging {
                        Text("블록을 여기에 드래그하세요")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                }
                .padding(8)
                .background(block.kind.color.opacity(0.1))
                .padding(.leading, 16)
            }
            
            // 닫는 바
            HStack { Spacer() }
                .frame(height: 6)
                .background(block.kind.color)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(block.kind.color, lineWidth: 2)
        )
        .opacity(isDragging ? 0.5 : 1.0)
        .onHover { isHovering = $0 }
        .onDrag {
            isDragging = true
            dragState.startDraggingExisting(id: block.id, kind: block.kind)
            return NSItemProvider(object: block.id.uuidString as NSString)
        }
        .onChange(of: dragState.isDragging) { _, newValue in
            if !newValue { isDragging = false }
        }
    }
    
    var headerText: String {
        switch block.kind {
        case .defineFunction:
            return "함수"
        default:
            return block.kind.displayName
        }
    }
    
    @ViewBuilder
    var headerInputView: some View {
        switch block.kind {
        case .repeatTimes:
            Stepper(value: $block.repeatCount, in: 1...99) {
                Text("[\(block.repeatCount)번]")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }
            .frame(width: 120)
        case .repeatWhile, .ifThen, .ifElse:
            Picker("", selection: $block.condition) {
                ForEach(ConditionType.allCases, id: \.self) { cond in
                    Text(cond.displayName).tag(cond)
                }
            }
            .labelsHidden()
            .frame(width: 140)
        case .defineFunction:
            TextField("이름", text: $block.functionName)
                .textFieldStyle(.roundedBorder)
                .frame(width: 100)
        default:
            EmptyView()
        }
    }
}

// MARK: - Block Palette V2
struct BlockPaletteV2: View {
    let availableBlocks: [BlockKind]
    let onBlockTap: (BlockKind) -> Void
    var customBlockStore: CustomBlockStore? = nil
    var onCustomBlockTap: ((CustomBlockDefinition) -> Void)? = nil
    var onCreateCustomBlock: (() -> Void)? = nil
    @ObservedObject var dragState = DragState.shared
    
    var body: some View {
        VStack(spacing: 0) {
            // 헤더
            HStack {
                Text("블록")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            // 블록 목록 (스크롤)
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    // 동작 블록
                    let actionBlocks = availableBlocks.filter { $0.category == .action }
                    if !actionBlocks.isEmpty {
                        CategoryHeader(title: "동작", color: .blue)
                        ForEach(actionBlocks, id: \.rawValue) { kind in
                            PaletteBlockV2(kind: kind) { onBlockTap(kind) }
                        }
                    }
                    
                    // 제어 블록
                    let controlBlocks = availableBlocks.filter { $0.category == .control }
                    if !controlBlocks.isEmpty {
                        Divider().padding(.vertical, 4)
                        CategoryHeader(title: "제어", color: .orange)
                        ForEach(controlBlocks, id: \.rawValue) { kind in
                            PaletteBlockV2(kind: kind) { onBlockTap(kind) }
                        }
                    }
                    
                    // 함수 블록
                    let functionBlocks = availableBlocks.filter { $0.category == .function }
                    if !functionBlocks.isEmpty {
                        Divider().padding(.vertical, 4)
                        CategoryHeader(title: "함수", color: .pink)
                        ForEach(functionBlocks, id: \.rawValue) { kind in
                            PaletteBlockV2(kind: kind) { onBlockTap(kind) }
                        }
                    }
                    
                    // 변수 블록
                    let variableBlocks = availableBlocks.filter { $0.category == .variable }
                    if !variableBlocks.isEmpty {
                        Divider().padding(.vertical, 4)
                        CategoryHeader(title: "변수", color: .indigo)
                        ForEach(variableBlocks, id: \.rawValue) { kind in
                            PaletteBlockV2(kind: kind) { onBlockTap(kind) }
                        }
                    }
                    
                    // 기타 블록
                    let utilityBlocks = availableBlocks.filter { $0.category == .utility }
                    if !utilityBlocks.isEmpty {
                        Divider().padding(.vertical, 4)
                        CategoryHeader(title: "기타", color: .mint)
                        ForEach(utilityBlocks, id: \.rawValue) { kind in
                            PaletteBlockV2(kind: kind) { onBlockTap(kind) }
                        }
                    }
                    
                    // 커스텀 블록
                    if let store = customBlockStore {
                        Divider().padding(.vertical, 4)
                        
                        HStack {
                            CategoryHeader(title: "내 블록", color: .teal)
                            Spacer()
                            if let onCreate = onCreateCustomBlock {
                                Button(action: onCreate) {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.teal)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        
                        if store.definitions.isEmpty {
                            Text("커스텀 블록이 없습니다")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                                .padding(.vertical, 8)
                        } else {
                            ForEach(store.definitions) { definition in
                                CustomBlockPaletteItem(
                                    definition: definition,
                                    onTap: { onCustomBlockTap?(definition) }
                                )
                            }
                        }
                    }
                }
                .padding(10)
            }
            .background(Color(nsColor: .textBackgroundColor))
        }
    }
}

// MARK: - Category Header
struct CategoryHeader: View {
    let title: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Palette Block V2 (드래그 가능)
struct PaletteBlockV2: View {
    let kind: BlockKind
    let action: () -> Void
    @ObservedObject var dragState = DragState.shared
    
    @State private var isHovering = false
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: kind.icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(kind.color)
                .cornerRadius(6)
            
            Text(kind.displayName)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
            
            Image(systemName: "plus.circle.fill")
                .foregroundColor(kind.color)
                .opacity(isHovering ? 1 : 0.5)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isHovering ? kind.color.opacity(0.1) : Color.clear)
        )
        .onHover { isHovering = $0 }
        .onTapGesture { action() }
        .onDrag {
            dragState.startDragging(kind: kind)
            return NSItemProvider(object: kind.rawValue as NSString)
        }
    }
}

// MARK: - Custom Block Palette Item
struct CustomBlockPaletteItem: View {
    let definition: CustomBlockDefinition
    let onTap: () -> Void
    @ObservedObject var dragState = DragState.shared
    
    @State private var isHovering = false
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: definition.icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(definition.colorValue)
                .cornerRadius(6)
            
            Text(definition.name)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
            
            Text("\(definition.blocks.count)")
                .font(.system(size: 10))
                .foregroundColor(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.secondary.opacity(0.2))
                .cornerRadius(4)
            
            Image(systemName: "plus.circle.fill")
                .foregroundColor(definition.colorValue)
                .opacity(isHovering ? 1 : 0.5)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isHovering ? definition.colorValue.opacity(0.1) : Color.clear)
        )
        .onHover { isHovering = $0 }
        .onTapGesture { onTap() }
        .onDrag {
            dragState.startDraggingCustom(customId: definition.id)
            return NSItemProvider(object: definition.id.uuidString as NSString)
        }
    }
}

// MARK: - Block Code Area V2
struct BlockCodeAreaV2: View {
    @ObservedObject var program: BlockProgram
    @ObservedObject var dragState = DragState.shared
    var customBlockStore: CustomBlockStore? = nil
    
    @State private var isTargeted = false
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("코드")
                    .font(.system(size: 13, weight: .bold))
                
                Spacer()
                
                if !program.blocks.isEmpty {
                    Button(action: { program.clear() }) {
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
            
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    DropTargetArea(
                        program: program,
                        targetChildren: $program.blocks,
                        insertIndex: 0,
                        label: "여기에 드롭",
                        customBlockStore: customBlockStore
                    )
                    
                    if program.blocks.isEmpty && !dragState.isDragging {
                        VStack(spacing: 12) {
                            Image(systemName: "square.stack.3d.up.slash")
                                .font(.system(size: 32))
                                .foregroundColor(.secondary.opacity(0.5))
                            
                            Text("블록을 클릭하거나 드래그하세요")
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    } else {
                        ForEach(Array(program.blocks.enumerated()), id: \.element.id) { index, block in
                            if block.kind.isControl {
                                ControlBlockView(block: block, program: program, onRemove: {
                                    program.removeBlock(id: block.id)
                                }, customBlockStore: customBlockStore)
                            } else {
                                CommandBlockView(block: block, onRemove: {
                                    program.removeBlock(id: block.id)
                                })
                            }
                            
                            DropTargetArea(
                                program: program,
                                targetChildren: $program.blocks,
                                insertIndex: index + 1,
                                label: "여기에 드롭",
                                customBlockStore: customBlockStore
                            )
                        }
                    }
                }
                .padding(12)
            }
            .background(Color(nsColor: .textBackgroundColor))
            .onDrop(of: [.text], isTargeted: $isTargeted) { providers in
                handleDrop()
                return true
            }
        }
    }
    
    private func handleDrop() {
        if let existingId = dragState.draggingBlockId {
            if let block = program.findBlock(id: existingId) {
                program.removeBlock(id: existingId)
                program.blocks.append(block)
            }
        } else if let customId = dragState.draggingCustomBlockId,
                  let store = customBlockStore,
                  let definition = store.definitions.first(where: { $0.id == customId }) {
            for codableBlock in definition.blocks {
                program.blocks.append(codableBlock.toCommandBlock())
            }
        } else if let kind = dragState.draggingKind {
            program.addBlock(kind)
        }
        dragState.endDragging()
    }
}

// MARK: - Block Editor V2
struct BlockEditorV2: View {
    @ObservedObject var program: BlockProgram
    let availableBlocks: [BlockKind]
    let isRunning: Bool
    var customBlockStore: CustomBlockStore? = nil
    var onCreateCustomBlock: (() -> Void)? = nil
    
    init(program: BlockProgram, availableBlocks: [BlockKind] = [.moveForward, .turnLeft, .collectGem], isRunning: Bool = false, customBlockStore: CustomBlockStore? = nil, onCreateCustomBlock: (() -> Void)? = nil) {
        self.program = program
        self.availableBlocks = availableBlocks
        self.isRunning = isRunning
        self.customBlockStore = customBlockStore
        self.onCreateCustomBlock = onCreateCustomBlock
    }
    
    var body: some View {
        HSplitView {
            BlockPaletteV2(
                availableBlocks: availableBlocks,
                onBlockTap: { kind in
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        program.addBlock(kind)
                    }
                },
                customBlockStore: customBlockStore,
                onCustomBlockTap: { definition in
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        program.addCustomBlock(definition)
                    }
                },
                onCreateCustomBlock: onCreateCustomBlock
            )
            .frame(minWidth: 160, idealWidth: 200, maxWidth: 250)
            .disabled(isRunning)
            .opacity(isRunning ? 0.5 : 1)
            
            BlockCodeAreaV2(program: program, customBlockStore: customBlockStore)
                .frame(minWidth: 200)
                .disabled(isRunning)
                .opacity(isRunning ? 0.7 : 1)
        }
    }
}

// MARK: - Custom Block Editor View
struct CustomBlockEditorView: View {
    @ObservedObject var store: CustomBlockStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var isCreating = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("내 블록 관리")
                    .font(.headline)
                
                Spacer()
                
                Button(action: { isCreating = true }) {
                    Label("새 블록 만들기", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                
                Button("닫기") {
                    dismiss()
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            // 블록 목록
            if store.definitions.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "cube.box")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary.opacity(0.5))
                    
                    Text("커스텀 블록이 없습니다")
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                    
                    Text("여러 블록을 묶어서 하나의 새로운 블록으로 만들 수 있습니다.\n예: [왼쪽으로 돌기 × 3] → [오른쪽으로 돌기]")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary.opacity(0.7))
                        .multilineTextAlignment(.center)
                    
                    Button(action: { isCreating = true }) {
                        Label("첫 번째 블록 만들기", systemImage: "plus.circle.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 200, maximum: 300))], spacing: 16) {
                        ForEach(store.definitions) { definition in
                            CustomBlockCard(definition: definition, store: store)
                        }
                    }
                    .padding()
                }
            }
        }
        .sheet(isPresented: $isCreating) {
            CreateCustomBlockSheet(store: store, isPresented: $isCreating)
        }
        .frame(minWidth: 600, minHeight: 400)
    }
}

// MARK: - Custom Block Card
struct CustomBlockCard: View {
    let definition: CustomBlockDefinition
    @ObservedObject var store: CustomBlockStore
    
    @State private var isEditing = false
    @State private var showDeleteConfirm = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 헤더
            HStack(spacing: 10) {
                Image(systemName: definition.icon)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(definition.colorValue)
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(definition.name)
                        .font(.system(size: 15, weight: .semibold))
                    Text("\(definition.blocks.count)개 블록")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            Divider()
            
            // 포함된 블록 미리보기
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(definition.blocks.prefix(3).enumerated()), id: \.offset) { _, block in
                    HStack(spacing: 6) {
                        Image(systemName: block.kind.icon)
                            .font(.system(size: 10))
                            .foregroundColor(block.kind.color)
                        Text(block.kind.displayName)
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                }
                if definition.blocks.count > 3 {
                    Text("... 외 \(definition.blocks.count - 3)개")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary.opacity(0.7))
                }
            }
            
            Spacer()
            
            // 버튼
            HStack {
                Button(action: { isEditing = true }) {
                    Label("편집", systemImage: "pencil")
                        .font(.system(size: 11))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                
                Spacer()
                
                Button(action: { showDeleteConfirm = true }) {
                    Image(systemName: "trash")
                        .font(.system(size: 11))
                        .foregroundColor(.red)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
        .sheet(isPresented: $isEditing) {
            EditCustomBlockSheet(definition: definition, store: store, isPresented: $isEditing)
        }
        .alert("블록 삭제", isPresented: $showDeleteConfirm) {
            Button("취소", role: .cancel) {}
            Button("삭제", role: .destructive) {
                store.delete(definition)
            }
        } message: {
            Text("'\(definition.name)' 블록을 삭제하시겠습니까?")
        }
    }
}

// MARK: - Edit Custom Block Sheet
struct EditCustomBlockSheet: View {
    let definition: CustomBlockDefinition
    @ObservedObject var store: CustomBlockStore
    @Binding var isPresented: Bool
    
    @State private var name: String
    @State private var icon: String
    @State private var color: String
    @StateObject private var program = BlockProgram()
    
    let availableIcons = ["star.fill", "heart.fill", "bolt.fill", "flame.fill", "leaf.fill", "drop.fill", "moon.fill", "sun.max.fill", "cloud.fill", "snowflake"]
    let availableColors = ["teal", "red", "blue", "green", "orange", "purple", "pink", "indigo"]
    
    init(definition: CustomBlockDefinition, store: CustomBlockStore, isPresented: Binding<Bool>) {
        self.definition = definition
        self.store = store
        self._isPresented = isPresented
        _name = State(initialValue: definition.name)
        _icon = State(initialValue: definition.icon)
        _color = State(initialValue: definition.color)
    }
    
    var colorValue: Color {
        switch color {
        case "red": return .red
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "teal": return .teal
        case "indigo": return .indigo
        default: return .teal
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button("취소") { isPresented = false }
                    .buttonStyle(.bordered)
                
                Spacer()
                
                Text("블록 편집")
                    .font(.headline)
                
                Spacer()
                
                Button("저장") {
                    var updated = definition
                    updated.name = name.isEmpty ? "새 블록" : name
                    updated.icon = icon
                    updated.color = color
                    updated.blocks = program.toCodableBlocks()
                    store.update(updated)
                    isPresented = false
                }
                .buttonStyle(.borderedProminent)
                .disabled(program.blocks.isEmpty)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            HStack(spacing: 0) {
                // 왼쪽: 설정
                VStack(alignment: .leading, spacing: 16) {
                    // 이름
                    VStack(alignment: .leading, spacing: 4) {
                        Text("이름")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        TextField("블록 이름", text: $name)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    // 아이콘
                    VStack(alignment: .leading, spacing: 4) {
                        Text("아이콘")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        LazyVGrid(columns: Array(repeating: GridItem(.fixed(36)), count: 5), spacing: 8) {
                            ForEach(availableIcons, id: \.self) { iconName in
                                Button(action: { icon = iconName }) {
                                    Image(systemName: iconName)
                                        .font(.system(size: 16))
                                        .frame(width: 32, height: 32)
                                        .background(icon == iconName ? colorValue.opacity(0.3) : Color.clear)
                                        .cornerRadius(6)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    
                    // 색상
                    VStack(alignment: .leading, spacing: 4) {
                        Text("색상")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        HStack(spacing: 8) {
                            ForEach(availableColors, id: \.self) { colorName in
                                let c = colorForName(colorName)
                                Button(action: { color = colorName }) {
                                    Circle()
                                        .fill(c)
                                        .frame(width: 24, height: 24)
                                        .overlay(
                                            Circle()
                                                .stroke(color == colorName ? Color.primary : Color.clear, lineWidth: 2)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding()
                .frame(width: 220)
                .background(Color(nsColor: .controlBackgroundColor))
                
                Divider()
                
                // 오른쪽: 블록 에디터
                BlockEditorV2(
                    program: program,
                    availableBlocks: [.moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch, .repeatTimes, .ifThen],
                    isRunning: false
                )
            }
        }
        .frame(width: 750, height: 500)
        .onAppear {
            program.blocks = definition.blocks.map { $0.toCommandBlock() }
        }
    }
    
    func colorForName(_ name: String) -> Color {
        switch name {
        case "red": return .red
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "teal": return .teal
        case "indigo": return .indigo
        default: return .teal
        }
    }
}

// MARK: - Create Custom Block Sheet
struct CreateCustomBlockSheet: View {
    @ObservedObject var store: CustomBlockStore
    @Binding var isPresented: Bool
    
    @State private var name = ""
    @State private var icon = "star.fill"
    @State private var color = "teal"
    @StateObject private var program = BlockProgram()
    
    let availableIcons = ["star.fill", "heart.fill", "bolt.fill", "flame.fill", "leaf.fill", "drop.fill", "moon.fill", "sun.max.fill", "cloud.fill", "snowflake"]
    let availableColors = ["teal", "red", "blue", "green", "orange", "purple", "pink", "indigo"]
    
    var colorValue: Color {
        switch color {
        case "red": return .red
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "teal": return .teal
        case "indigo": return .indigo
        default: return .teal
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button("취소") { isPresented = false }
                    .buttonStyle(.bordered)
                
                Spacer()
                
                Text("새 블록 만들기")
                    .font(.headline)
                
                Spacer()
                
                Button("저장") {
                    let definition = CustomBlockDefinition(
                        name: name.isEmpty ? "새 블록" : name,
                        icon: icon,
                        color: color,
                        blocks: program.toCodableBlocks()
                    )
                    store.add(definition)
                    isPresented = false
                }
                .buttonStyle(.borderedProminent)
                .disabled(program.blocks.isEmpty)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            HStack(spacing: 0) {
                // 왼쪽: 설정
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // 이름
                        VStack(alignment: .leading, spacing: 6) {
                            Text("이름")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)
                            TextField("블록 이름", text: $name)
                                .textFieldStyle(.roundedBorder)
                        }
                        
                        // 아이콘
                        VStack(alignment: .leading, spacing: 6) {
                            Text("아이콘")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)
                            LazyVGrid(columns: Array(repeating: GridItem(.fixed(40)), count: 5), spacing: 8) {
                                ForEach(availableIcons, id: \.self) { iconName in
                                    Button(action: { icon = iconName }) {
                                        Image(systemName: iconName)
                                            .font(.system(size: 18))
                                            .frame(width: 36, height: 36)
                                            .background(icon == iconName ? colorValue.opacity(0.3) : Color.secondary.opacity(0.1))
                                            .cornerRadius(8)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        
                        // 색상
                        VStack(alignment: .leading, spacing: 6) {
                            Text("색상")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)
                            LazyVGrid(columns: Array(repeating: GridItem(.fixed(40)), count: 4), spacing: 8) {
                                ForEach(availableColors, id: \.self) { colorName in
                                    let c: Color = {
                                        switch colorName {
                                        case "red": return .red
                                        case "blue": return .blue
                                        case "green": return .green
                                        case "orange": return .orange
                                        case "purple": return .purple
                                        case "pink": return .pink
                                        case "teal": return .teal
                                        case "indigo": return .indigo
                                        default: return .teal
                                        }
                                    }()
                                    
                                    Button(action: { color = colorName }) {
                                        Circle()
                                            .fill(c)
                                            .frame(width: 32, height: 32)
                                            .overlay(
                                                Circle()
                                                    .stroke(color == colorName ? Color.primary : Color.clear, lineWidth: 3)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        
                        Divider()
                        
                        // 미리보기
                        VStack(alignment: .leading, spacing: 6) {
                            Text("미리보기")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)
                            
                            HStack(spacing: 10) {
                                Image(systemName: icon)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 32, height: 32)
                                    .background(colorValue)
                                    .cornerRadius(8)
                                
                                Text(name.isEmpty ? "새 블록" : name)
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(colorValue.opacity(0.1))
                            .cornerRadius(10)
                        }
                    }
                    .padding(16)
                }
                .frame(width: 240)
                .background(Color(nsColor: .controlBackgroundColor))
                
                Divider()
                
                // 블록 에디터
                BlockEditorV2(
                    program: program,
                    availableBlocks: [.moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch, .repeatTimes, .ifThen],
                    isRunning: false
                )
            }
        }
        .frame(width: 700, height: 500)
    }
}

// MARK: - Custom Block Detail View
struct CustomBlockDetailView: View {
    let definition: CustomBlockDefinition
    @ObservedObject var store: CustomBlockStore
    let onDismiss: () -> Void
    
    @State private var name: String
    @State private var icon: String
    @State private var color: String
    @StateObject private var program = BlockProgram()
    
    let availableIcons = ["star.fill", "heart.fill", "bolt.fill", "flame.fill", "leaf.fill", "drop.fill", "moon.fill", "sun.max.fill", "cloud.fill", "snowflake"]
    let availableColors = ["teal", "red", "blue", "green", "orange", "purple", "pink", "indigo"]
    
    init(definition: CustomBlockDefinition, store: CustomBlockStore, onDismiss: @escaping () -> Void) {
        self.definition = definition
        self.store = store
        self.onDismiss = onDismiss
        _name = State(initialValue: definition.name)
        _icon = State(initialValue: definition.icon)
        _color = State(initialValue: definition.color)
    }
    
    var colorValue: Color {
        switch color {
        case "red": return .red
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "teal": return .teal
        case "indigo": return .indigo
        default: return .teal
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("블록 편집")
                    .font(.headline)
                
                Spacer()
                
                Button("저장") {
                    var updated = definition
                    updated.name = name
                    updated.icon = icon
                    updated.color = color
                    updated.blocks = program.toCodableBlocks()
                    store.update(updated)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            HSplitView {
                // 설정
                VStack(alignment: .leading, spacing: 16) {
                    TextField("이름", text: $name)
                        .textFieldStyle(.roundedBorder)
                    
                    // 아이콘 선택
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(36)), count: 5), spacing: 8) {
                        ForEach(availableIcons, id: \.self) { iconName in
                            Button(action: { icon = iconName }) {
                                Image(systemName: iconName)
                                    .font(.system(size: 16))
                                    .frame(width: 32, height: 32)
                                    .background(icon == iconName ? colorValue.opacity(0.2) : Color.clear)
                                    .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    // 색상 선택
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(36)), count: 4), spacing: 8) {
                        ForEach(availableColors, id: \.self) { colorName in
                            let c: Color = {
                                switch colorName {
                                case "red": return .red
                                case "blue": return .blue
                                case "green": return .green
                                case "orange": return .orange
                                case "purple": return .purple
                                case "pink": return .pink
                                case "teal": return .teal
                                case "indigo": return .indigo
                                default: return .teal
                                }
                            }()
                            
                            Button(action: { color = colorName }) {
                                Circle()
                                    .fill(c)
                                    .frame(width: 28, height: 28)
                                    .overlay(
                                        Circle()
                                            .stroke(color == colorName ? Color.primary : Color.clear, lineWidth: 2)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    Spacer()
                    
                    Button(role: .destructive) {
                        store.delete(definition)
                        onDismiss()
                    } label: {
                        Label("삭제", systemImage: "trash")
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
                .frame(width: 200)
                
                // 블록 에디터
                BlockEditorV2(
                    program: program,
                    availableBlocks: [.moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch, .repeatTimes, .ifThen],
                    isRunning: false
                )
            }
        }
        .onAppear {
            // 기존 블록 로드
            program.blocks = definition.blocks.map { $0.toCommandBlock() }
        }
    }
}

// MARK: - Preview
#Preview {
    let program = BlockProgram()
    program.addBlock(.moveForward)
    program.addBlock(.repeatTimes)
    
    return BlockEditorV2(
        program: program,
        availableBlocks: [.moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch, .repeatTimes, .repeatWhile, .ifThen, .ifElse, .defineFunction, .callFunction, .setVariable, .wait, .printMessage],
        customBlockStore: CustomBlockStore()
    )
    .frame(width: 550, height: 500)
}
