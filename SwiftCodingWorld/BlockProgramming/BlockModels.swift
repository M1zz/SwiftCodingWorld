import SwiftUI

// MARK: - Block Kind (명령어 종류)
enum BlockKind: String, CaseIterable, Codable {
    // 기본 동작
    case moveForward
    case turnLeft
    case turnRight
    case jump             // 점프 (장애물 넘기)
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
        case .jump: return "점프"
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
        case .jump: return "figure.jumprope"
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
        case .jump: return .orange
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
        case .moveForward, .turnLeft, .turnRight, .jump, .collectGem, .toggleSwitch:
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
    var color: String
    var blocks: [CodableCommandBlock]
    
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
        case .jump: return "\(pad)jump()"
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
