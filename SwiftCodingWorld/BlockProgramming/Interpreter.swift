import Foundation

// MARK: - AST Node Types
indirect enum ASTNode {
    // 기본 명령어
    case command(CommandType)
    
    // 제어문
    case forLoop(times: Int, body: [ASTNode])
    case whileLoop(condition: Condition, body: [ASTNode])
    case ifStatement(condition: Condition, thenBody: [ASTNode], elseBody: [ASTNode]?)
    
    // 함수 정의 및 호출 (추후 확장용)
    case functionDef(name: String, body: [ASTNode])
    case functionCall(name: String)
    
    // 블록
    case block([ASTNode])
}

// MARK: - Command Types
enum CommandType: String, CaseIterable {
    // 동작
    case moveForward = "moveForward"
    case turnLeft = "turnLeft"
    case turnRight = "turnRight"
    case turnAround = "turnAround"
    case jump = "jump"
    // 상호작용
    case collectGem = "collectGem"
    case toggleSwitch = "toggleSwitch"
    // 변수
    case setVariable = "setVariable"
    case changeVariable = "changeVariable"
    case randomNumber = "randomNumber"
    // 제어
    case breakLoop = "break"
    // 출력
    case say = "say"
    case wait = "wait"
    case printMessage = "print"
    // 자원 (레거시)
    case chopTree = "chopTree"
    case mineStone = "mineStone"
    case mineIron = "mineIron"
    case craftPlanks = "craftPlanks"
    case craftBricks = "craftBricks"
    case craftGear = "craftGear"
    case build = "build"
    
    var displayName: String {
        return "\(rawValue)()"
    }
}

// MARK: - Conditions
indirect enum Condition {
    // 감지 조건
    case isOnGem
    case isOnSwitch
    case isOnOpenSwitch
    case isOnClosedSwitch
    case isBlocked
    case isBlockedLeft
    case isBlockedRight
    case isOnTree
    case isOnRock
    
    // 논리 연산
    case not(Condition)
    case and(Condition, Condition)
    case or(Condition, Condition)
    
    // 리터럴
    case `true`
    case `false`
    
    static func parse(_ str: String) -> Condition? {
        let trimmed = str.trimmingCharacters(in: .whitespaces)
        
        // NOT 연산
        if trimmed.hasPrefix("!") {
            let inner = String(trimmed.dropFirst())
            if let cond = parse(inner) {
                return .not(cond)
            }
        }
        
        // 기본 조건들
        switch trimmed {
        case "isOnGem", "isOnGem()": return .isOnGem
        case "isOnSwitch", "isOnSwitch()": return .isOnSwitch
        case "isOnOpenSwitch", "isOnOpenSwitch()": return .isOnOpenSwitch
        case "isOnClosedSwitch", "isOnClosedSwitch()": return .isOnClosedSwitch
        case "isBlocked", "isBlocked()": return .isBlocked
        case "isBlockedLeft", "isBlockedLeft()": return .isBlockedLeft
        case "isBlockedRight", "isBlockedRight()": return .isBlockedRight
        case "isOnTree", "isOnTree()": return .isOnTree
        case "isOnRock", "isOnRock()": return .isOnRock
        case "true": return .true
        case "false": return .false
        default: return nil
        }
    }
}

// MARK: - Token Types
enum Token {
    case command(CommandType)
    case forKeyword
    case whileKeyword
    case ifKeyword
    case elseKeyword
    case funcKeyword
    case inKeyword
    case number(Int)
    case range         // ...
    case identifier(String)
    case leftBrace     // {
    case rightBrace    // }
    case leftParen     // (
    case rightParen    // )
    case conditionToken(String)  // 조건은 문자열로 저장, 나중에 파싱
    case newline
    case eof
}

// MARK: - Lexer (토큰화)
class Lexer {
    private let input: String
    private var position: String.Index
    
    init(input: String) {
        self.input = input
        self.position = input.startIndex
    }
    
    private var currentChar: Character? {
        guard position < input.endIndex else { return nil }
        return input[position]
    }
    
    private func advance() {
        if position < input.endIndex {
            position = input.index(after: position)
        }
    }
    
    private func skipWhitespace() {
        while let ch = currentChar, ch == " " || ch == "\t" {
            advance()
        }
    }
    
    private func skipComment() {
        if currentChar == "/" {
            let next = input.index(after: position)
            if next < input.endIndex && input[next] == "/" {
                // 줄 끝까지 스킵
                while let ch = currentChar, ch != "\n" {
                    advance()
                }
            }
        }
    }
    
    private func readIdentifier() -> String {
        var result = ""
        while let ch = currentChar, ch.isLetter || ch.isNumber || ch == "_" {
            result.append(ch)
            advance()
        }
        return result
    }
    
    private func readNumber() -> Int {
        var result = ""
        while let ch = currentChar, ch.isNumber {
            result.append(ch)
            advance()
        }
        return Int(result) ?? 0
    }
    
    func tokenize() -> [Token] {
        var tokens: [Token] = []
        
        while position < input.endIndex {
            skipWhitespace()
            skipComment()
            
            guard let ch = currentChar else { break }
            
            switch ch {
            case "\n", "\r":
                tokens.append(.newline)
                advance()
                
            case "{":
                tokens.append(.leftBrace)
                advance()
                
            case "}":
                tokens.append(.rightBrace)
                advance()
                
            case "(":
                tokens.append(.leftParen)
                advance()
                
            case ")":
                tokens.append(.rightParen)
                advance()
                
            case ".":
                // ... 체크
                if input.index(position, offsetBy: 2, limitedBy: input.endIndex) != nil {
                    let nextTwo = input[position...input.index(position, offsetBy: 2)]
                    if nextTwo == "..." {
                        tokens.append(.range)
                        advance(); advance(); advance()
                        continue
                    }
                }
                advance()
                
            case _ where ch.isNumber:
                tokens.append(.number(readNumber()))
                
            case _ where ch.isLetter:
                let ident = readIdentifier()
                
                // 키워드 체크
                switch ident {
                case "for": tokens.append(.forKeyword)
                case "while": tokens.append(.whileKeyword)
                case "if": tokens.append(.ifKeyword)
                case "else": tokens.append(.elseKeyword)
                case "func": tokens.append(.funcKeyword)
                case "in": tokens.append(.inKeyword)
                default:
                    // 명령어 체크
                    if let cmd = CommandType(rawValue: ident) {
                        tokens.append(.command(cmd))
                    }
                    // 조건 체크 (문자열로 저장)
                    else if Condition.parse(ident) != nil {
                        tokens.append(.conditionToken(ident))
                    }
                    else {
                        tokens.append(.identifier(ident))
                    }
                }
                
            default:
                advance()
            }
        }
        
        tokens.append(.eof)
        return tokens
    }
}

// MARK: - Parser (구문 분석)
class Parser {
    private var tokens: [Token]
    private var position: Int = 0
    
    init(tokens: [Token]) {
        self.tokens = tokens
    }
    
    private var currentToken: Token {
        guard position < tokens.count else { return .eof }
        return tokens[position]
    }
    
    private func advance() {
        position += 1
    }
    
    private func skipNewlines() {
        while case .newline = currentToken {
            advance()
        }
    }
    
    func parse() -> [ASTNode] {
        var nodes: [ASTNode] = []
        
        while case let token = currentToken, !(token == .eof) {
            skipNewlines()
            if case .eof = currentToken { break }
            if case .rightBrace = currentToken { break }
            
            if let node = parseStatement() {
                nodes.append(node)
            } else {
                advance() // 파싱 실패시 스킵
            }
        }
        
        return nodes
    }
    
    private func parseStatement() -> ASTNode? {
        skipNewlines()
        
        switch currentToken {
        case .command(let cmd):
            advance()
            // () 스킵
            if case .leftParen = currentToken { advance() }
            if case .rightParen = currentToken { advance() }
            return .command(cmd)
            
        case .forKeyword:
            return parseForLoop()
            
        case .whileKeyword:
            return parseWhileLoop()
            
        case .ifKeyword:
            return parseIfStatement()
            
        case .funcKeyword:
            return parseFunctionDef()
            
        case .identifier(let name):
            advance()
            // 함수 호출로 처리
            if case .leftParen = currentToken { advance() }
            if case .rightParen = currentToken { advance() }
            return .functionCall(name: name)
            
        default:
            return nil
        }
    }
    
    // for i in 1...n { body }
    private func parseForLoop() -> ASTNode? {
        guard case .forKeyword = currentToken else { return nil }
        advance() // 'for'
        
        // 변수명 (i 등) 스킵
        if case .identifier = currentToken { advance() }
        
        // 'in'
        if case .inKeyword = currentToken { advance() }
        
        // 시작 숫자
        var startNum = 1
        if case .number(let n) = currentToken {
            startNum = n
            advance()
        }
        
        // '...'
        if case .range = currentToken { advance() }
        
        // 끝 숫자
        var endNum = 1
        if case .number(let n) = currentToken {
            endNum = n
            advance()
        }
        
        let times = max(1, endNum - startNum + 1)
        
        skipNewlines()
        
        // '{'
        guard case .leftBrace = currentToken else { return nil }
        advance()
        
        // body 파싱
        let body = parse()
        
        // '}'
        if case .rightBrace = currentToken { advance() }
        
        return .forLoop(times: times, body: body)
    }
    
    // while condition { body }
    private func parseWhileLoop() -> ASTNode? {
        guard case .whileKeyword = currentToken else { return nil }
        advance() // 'while'
        
        // 조건
        var condition: Condition = .true
        if case .conditionToken(let str) = currentToken {
            if let cond = Condition.parse(str) {
                condition = cond
            }
            advance()
        } else if case .identifier(let ident) = currentToken {
            if let cond = Condition.parse(ident) {
                condition = cond
            }
            advance()
        }
        
        skipNewlines()
        
        // '{'
        guard case .leftBrace = currentToken else { return nil }
        advance()
        
        // body
        let body = parse()
        
        // '}'
        if case .rightBrace = currentToken { advance() }
        
        return .whileLoop(condition: condition, body: body)
    }
    
    // if condition { then } else { else }
    private func parseIfStatement() -> ASTNode? {
        guard case .ifKeyword = currentToken else { return nil }
        advance() // 'if'
        
        // 조건
        var condition: Condition = .true
        if case .conditionToken(let str) = currentToken {
            if let cond = Condition.parse(str) {
                condition = cond
            }
            advance()
        } else if case .identifier(let ident) = currentToken {
            if let cond = Condition.parse(ident) {
                condition = cond
            }
            advance()
        }
        
        skipNewlines()
        
        // '{'
        guard case .leftBrace = currentToken else { return nil }
        advance()
        
        // then body
        let thenBody = parse()
        
        // '}'
        if case .rightBrace = currentToken { advance() }
        
        skipNewlines()
        
        // else 파트 (옵션)
        var elseBody: [ASTNode]? = nil
        if case .elseKeyword = currentToken {
            advance()
            skipNewlines()
            
            if case .leftBrace = currentToken {
                advance()
                elseBody = parse()
                if case .rightBrace = currentToken { advance() }
            }
        }
        
        return .ifStatement(condition: condition, thenBody: thenBody, elseBody: elseBody)
    }
    
    // func name() { body }
    private func parseFunctionDef() -> ASTNode? {
        guard case .funcKeyword = currentToken else { return nil }
        advance() // 'func'
        
        var name = "unnamed"
        if case .identifier(let n) = currentToken {
            name = n
            advance()
        }
        
        // () 스킵
        if case .leftParen = currentToken { advance() }
        if case .rightParen = currentToken { advance() }
        
        skipNewlines()
        
        // '{'
        guard case .leftBrace = currentToken else { return nil }
        advance()
        
        let body = parse()
        
        if case .rightBrace = currentToken { advance() }
        
        return .functionDef(name: name, body: body)
    }
}

// MARK: - Interpreter
class Interpreter {
    private var functions: [String: [ASTNode]] = [:]
    private var maxIterations = 1000  // 무한 루프 방지
    private var iterationCount = 0
    
    // 조건 평가를 위한 콜백
    var evaluateCondition: ((Condition) -> Bool)?
    
    // 명령 실행 콜백 (async)
    var executeCommand: ((CommandType) async -> Bool)?
    
    func run(code: String) async -> Bool {
        iterationCount = 0
        functions.removeAll()
        
        let lexer = Lexer(input: code)
        let tokens = lexer.tokenize()
        
        print("🔤 Tokens: \(tokens)")
        
        let parser = Parser(tokens: tokens)
        let ast = parser.parse()
        
        print("🌳 AST: \(ast)")
        
        // 함수 정의 먼저 수집
        for node in ast {
            if case .functionDef(let name, let body) = node {
                functions[name] = body
            }
        }
        
        // 실행
        return await executeNodes(ast)
    }
    
    private func executeNodes(_ nodes: [ASTNode]) async -> Bool {
        for node in nodes {
            iterationCount += 1
            if iterationCount > maxIterations {
                print("⚠️ 최대 반복 횟수 초과!")
                return false
            }
            
            let success = await executeNode(node)
            if !success {
                return false
            }
        }
        return true
    }
    
    private func executeNode(_ node: ASTNode) async -> Bool {
        switch node {
        case .command(let cmd):
            print("▶️ Executing: \(cmd.rawValue)")
            return await executeCommand?(cmd) ?? true
            
        case .forLoop(let times, let body):
            print("🔁 For loop: \(times) times")
            for i in 1...times {
                print("  iteration \(i)")
                let success = await executeNodes(body)
                if !success { return false }
            }
            return true
            
        case .whileLoop(let condition, let body):
            print("🔄 While loop: \(condition)")
            while evaluate(condition) {
                iterationCount += 1
                if iterationCount > maxIterations {
                    print("⚠️ while 루프 최대 반복 초과!")
                    return false
                }
                let success = await executeNodes(body)
                if !success { return false }
            }
            return true
            
        case .ifStatement(let condition, let thenBody, let elseBody):
            print("❓ If: \(condition)")
            if evaluate(condition) {
                return await executeNodes(thenBody)
            } else if let elseBody = elseBody {
                return await executeNodes(elseBody)
            }
            return true
            
        case .functionDef(_, _):
            // 함수 정의는 실행 시 스킵 (이미 수집함)
            return true
            
        case .functionCall(let name):
            print("📞 Calling function: \(name)")
            if let body = functions[name] {
                return await executeNodes(body)
            } else {
                print("⚠️ 정의되지 않은 함수: \(name)")
                return false
            }
            
        case .block(let nodes):
            return await executeNodes(nodes)
        }
    }
    
    private func evaluate(_ condition: Condition) -> Bool {
        switch condition {
        case .true: return true
        case .false: return false
        case .not(let inner): return !evaluate(inner)
        case .and(let left, let right): return evaluate(left) && evaluate(right)
        case .or(let left, let right): return evaluate(left) || evaluate(right)
        default:
            return evaluateCondition?(condition) ?? false
        }
    }
}

// MARK: - Token Equatable
extension Token: Equatable {
    static func == (lhs: Token, rhs: Token) -> Bool {
        switch (lhs, rhs) {
        case (.command(let a), .command(let b)): return a == b
        case (.forKeyword, .forKeyword): return true
        case (.whileKeyword, .whileKeyword): return true
        case (.ifKeyword, .ifKeyword): return true
        case (.elseKeyword, .elseKeyword): return true
        case (.funcKeyword, .funcKeyword): return true
        case (.inKeyword, .inKeyword): return true
        case (.number(let a), .number(let b)): return a == b
        case (.range, .range): return true
        case (.identifier(let a), .identifier(let b)): return a == b
        case (.leftBrace, .leftBrace): return true
        case (.rightBrace, .rightBrace): return true
        case (.leftParen, .leftParen): return true
        case (.rightParen, .rightParen): return true
        case (.conditionToken(let a), .conditionToken(let b)): return a == b
        case (.newline, .newline): return true
        case (.eof, .eof): return true
        default: return false
        }
    }
}
