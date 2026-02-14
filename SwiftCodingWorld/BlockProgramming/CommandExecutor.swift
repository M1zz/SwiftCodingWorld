import Foundation
import SceneKit
import Combine

// MARK: - Command Types
enum Command: Equatable {
    // 동작
    case moveForward
    case turnLeft
    case turnRight
    case turnAround
    case jump
    // 상호작용
    case collectGem
    case toggleSwitch
    // 출력
    case say(String)
    case wait(Double)
    // 자원 명령어 (레거시)
    case chopTree
    case mineStone
    case mineIron
    case craftPlanks
    case craftBricks
    case craftGear
    case build
    
    var displayName: String {
        switch self {
        case .moveForward: return "moveForward()"
        case .turnLeft: return "turnLeft()"
        case .turnRight: return "turnRight()"
        case .turnAround: return "turnAround()"
        case .jump: return "jump()"
        case .collectGem: return "collectGem()"
        case .toggleSwitch: return "toggleSwitch()"
        case .say(let msg): return "say(\"\(msg)\")"
        case .wait(let sec): return "wait(\(sec))"
        case .chopTree: return "chopTree()"
        case .mineStone: return "mineStone()"
        case .mineIron: return "mineIron()"
        case .craftPlanks: return "craftPlanks()"
        case .craftBricks: return "craftBricks()"
        case .craftGear: return "craftGear()"
        case .build: return "build()"
        }
    }
}

// MARK: - Command Parser (Legacy - 단순 명령어용)
class CommandParser {
    static func parse(_ code: String) -> [Command] {
        var commands: [Command] = []
        let lines = code.components(separatedBy: .newlines)
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("//") { continue }
            
            // 기본 명령어
            if trimmed.contains("moveForward") {
                commands.append(.moveForward)
            } else if trimmed.contains("turnAround") {
                commands.append(.turnAround)
            } else if trimmed.contains("turnLeft") {
                commands.append(.turnLeft)
            } else if trimmed.contains("turnRight") {
                commands.append(.turnRight)
            } else if trimmed.contains("jump") {
                commands.append(.jump)
            } else if trimmed.contains("collectGem") {
                commands.append(.collectGem)
            } else if trimmed.contains("toggleSwitch") {
                commands.append(.toggleSwitch)
            }
            // 자원 명령어
            else if trimmed.contains("chopTree") {
                commands.append(.chopTree)
            } else if trimmed.contains("mineStone") {
                commands.append(.mineStone)
            } else if trimmed.contains("mineIron") {
                commands.append(.mineIron)
            } else if trimmed.contains("craftPlanks") {
                commands.append(.craftPlanks)
            } else if trimmed.contains("craftBricks") {
                commands.append(.craftBricks)
            } else if trimmed.contains("craftGear") {
                commands.append(.craftGear)
            } else if trimmed.contains("build") {
                commands.append(.build)
            }
        }
        
        return commands
    }
    
    // 제어문이 포함된 코드인지 확인
    static func hasControlFlow(_ code: String) -> Bool {
        let keywords = ["for ", "while ", "if ", "func "]
        return keywords.contains { code.contains($0) }
    }
}

// MARK: - Command Executor
class CommandExecutor: ObservableObject {
    @Published var currentCommandIndex: Int = -1
    @Published var isExecuting: Bool = false
    
    private var commands: [Command] = []
    private var world: WorldModel
    private var sceneManager: SceneManager?
    private var executionTask: Task<Void, Never>?
    
    init(world: WorldModel) {
        self.world = world
    }
    
    func setSceneManager(_ manager: SceneManager) {
        self.sceneManager = manager
    }
    
    func execute(code: String) {
        guard !isExecuting else { return }
        
        world.isRunning = true
        isExecuting = true
        currentCommandIndex = -1
        
        // 제어문이 있으면 인터프리터 사용, 아니면 단순 파서
        if CommandParser.hasControlFlow(code) {
            executeWithInterpreter(code: code)
        } else {
            executeSimple(code: code)
        }
    }
    
    // 새 인터프리터 기반 실행 (for, while, if 지원)
    private func executeWithInterpreter(code: String) {
        executionTask = Task { @MainActor in
            sceneManager?.resetCharacterPosition()
            try? await Task.sleep(nanoseconds: 500_000_000)
            
            let interpreter = Interpreter()
            
            // 조건 평가 콜백 설정
            interpreter.evaluateCondition = { [weak self] condition in
                guard let self = self else { return false }
                return self.evaluateCondition(condition)
            }
            
            // 명령 실행 콜백 설정
            interpreter.executeCommand = { [weak self] cmdType in
                guard let self = self else { return false }
                
                // CommandType -> Command 변환
                let command = self.convertCommand(cmdType)
                let success = await self.executeCommand(command)
                
                try? await Task.sleep(nanoseconds: 200_000_000)
                return success
            }
            
            let success = await interpreter.run(code: code)
            
            if !success {
                world.hasError = true
            }
            
            // Check completion
            if world.gemsCollected == world.totalGems &&
               world.switchesActivated == world.totalSwitches {
                world.isComplete = true
            }
            
            world.isRunning = false
            isExecuting = false
        }
    }
    
    // 기존 단순 실행 (호환성 유지)
    private func executeSimple(code: String) {
        commands = CommandParser.parse(code)
        if commands.isEmpty {
            world.isRunning = false
            isExecuting = false
            return
        }
        
        executionTask = Task { @MainActor in
            sceneManager?.resetCharacterPosition()
            try? await Task.sleep(nanoseconds: 500_000_000)
            
            for (index, command) in commands.enumerated() {
                if Task.isCancelled { break }
                
                currentCommandIndex = index
                
                let success = await executeCommand(command)
                if !success {
                    world.hasError = true
                    break
                }
                
                try? await Task.sleep(nanoseconds: 200_000_000)
            }
            
            // Check completion
            if world.gemsCollected == world.totalGems &&
               world.switchesActivated == world.totalSwitches {
                world.isComplete = true
            }
            
            world.isRunning = false
            isExecuting = false
        }
    }
    
    // CommandType (Interpreter) -> Command 변환
    private func convertCommand(_ cmdType: CommandType) -> Command {
        switch cmdType {
        case .moveForward: return .moveForward
        case .turnLeft: return .turnLeft
        case .turnRight: return .turnRight
        case .turnAround: return .turnAround
        case .jump: return .jump
        case .collectGem: return .collectGem
        case .toggleSwitch: return .toggleSwitch
        case .breakLoop: return .moveForward // break는 인터프리터에서 처리
        case .say: return .say("")
        case .wait: return .wait(1.0)
        case .printMessage: return .say("")
        case .chopTree: return .chopTree
        case .mineStone: return .mineStone
        case .mineIron: return .mineIron
        case .craftPlanks: return .craftPlanks
        case .craftBricks: return .craftBricks
        case .craftGear: return .craftGear
        case .build: return .build
        }
    }
    
    // 조건 평가
    private func evaluateCondition(_ condition: Condition) -> Bool {
        switch condition {
        case .isOnGem:
            return world.gems.contains { $0.x == world.characterX && $0.z == world.characterZ && !$0.collected }
        case .isOnSwitch:
            return world.switches.contains { $0.x == world.characterX && $0.z == world.characterZ }
        case .isOnOpenSwitch:
            return world.switches.contains { $0.x == world.characterX && $0.z == world.characterZ && $0.isOpen }
        case .isOnClosedSwitch:
            return world.switches.contains { $0.x == world.characterX && $0.z == world.characterZ && !$0.isOpen }
        case .isBlocked:
            let (nx, nz) = world.nextPosition()
            return !world.canMoveTo(x: nx, z: nz)
        case .isBlockedLeft:
            let leftDir = world.characterDirection.left
            let (nx, nz) = world.positionInDirection(leftDir)
            return !world.canMoveTo(x: nx, z: nz)
        case .isBlockedRight:
            let rightDir = world.characterDirection.right
            let (nx, nz) = world.positionInDirection(rightDir)
            return !world.canMoveTo(x: nx, z: nz)
        case .isOnTree:
            return world.worldObjects.contains { $0.x == world.characterX && $0.z == world.characterZ && $0.type == .tree && !$0.isHarvested }
        case .isOnRock:
            return world.worldObjects.contains { $0.x == world.characterX && $0.z == world.characterZ && $0.type == .rock && !$0.isHarvested }
        case .true:
            return true
        case .false:
            return false
        case .not(let inner):
            return !evaluateCondition(inner)
        case .and(let left, let right):
            return evaluateCondition(left) && evaluateCondition(right)
        case .or(let left, let right):
            return evaluateCondition(left) || evaluateCondition(right)
        }
    }
    
    func stop() {
        executionTask?.cancel()
        isExecuting = false
        world.isRunning = false
    }
    
    @MainActor
    private func executeCommand(_ command: Command) async -> Bool {
        switch command {
        case .moveForward:
            return await executeMoveForward()
        case .turnLeft:
            return await executeTurnLeft()
        case .turnRight:
            return await executeTurnRight()
        case .turnAround:
            return await executeTurnAround()
        case .jump:
            return await executeJump()
        case .collectGem:
            return await executeCollectGem()
        case .toggleSwitch:
            return await executeToggleSwitch()
        case .say(let message):
            return await executeSay(message: message)
        case .wait(let seconds):
            return await executeWait(seconds: seconds)
        // 자원 명령어
        case .chopTree:
            return await executeChopTree()
        case .mineStone:
            return await executeMineStone()
        case .mineIron:
            return await executeMineIron()
        case .craftPlanks:
            return await executeCraft(recipe: .planks)
        case .craftBricks:
            return await executeCraft(recipe: .bricks)
        case .craftGear:
            return await executeCraft(recipe: .gear)
        case .build:
            return await executeBuild()
        }
    }
    
    @MainActor
    private func executeMoveForward() async -> Bool {
        let (nx, nz) = world.nextPosition()
        
        guard world.canMoveTo(x: nx, z: nz) else {
            world.errorMessage = "앞에 길이 없습니다! Byte가 이동할 수 없습니다."
            // Bump animation
            await sceneManager?.animateBump(direction: world.characterDirection)
            return false
        }
        
        world.characterX = nx
        world.characterZ = nz
        
        await sceneManager?.animateMove(toX: nx, toZ: nz)
        return true
    }
    
    @MainActor
    private func executeTurnLeft() async -> Bool {
        world.characterDirection = world.characterDirection.left
        await sceneManager?.animateTurn(to: world.characterDirection)
        return true
    }
    
    @MainActor
    private func executeTurnRight() async -> Bool {
        world.characterDirection = world.characterDirection.right
        await sceneManager?.animateTurn(to: world.characterDirection)
        return true
    }
    
    @MainActor
    private func executeJump() async -> Bool {
        // 점프는 앞으로 2칸 이동 (중간 장애물 무시)
        let (nx, nz) = world.nextPosition()
        let (nnx, nnz) = world.positionInDirection(world.characterDirection, from: (nx, nz))
        
        // 착지 지점이 유효한지 확인
        guard world.canMoveTo(x: nnx, z: nnz) else {
            world.errorMessage = "점프할 수 없습니다! 착지 지점에 타일이 없습니다."
            await sceneManager?.animateBump(direction: world.characterDirection)
            return false
        }
        
        world.characterX = nnx
        world.characterZ = nnz
        
        // 점프 애니메이션 (일단 일반 이동으로 대체)
        await sceneManager?.animateMove(toX: nnx, toZ: nnz)
        return true
    }
    
    @MainActor
    private func executeTurnAround() async -> Bool {
        // 180도 회전 (뒤돌기)
        world.characterDirection = world.characterDirection.left.left
        await sceneManager?.animateTurn(to: world.characterDirection)
        return true
    }
    
    @MainActor
    private func executeSay(message: String) async -> Bool {
        // 캐릭터 말풍선 (콘솔 출력으로 대체)
        print("💬 Byte: \(message)")
        // TODO: 씬에 말풍선 UI 추가
        return true
    }
    
    @MainActor
    private func executeWait(seconds: Double) async -> Bool {
        // 지정된 시간 대기
        try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
        return true
    }
    
    @MainActor
    private func executeCollectGem() async -> Bool {
        // 디버깅: 현재 위치 출력
        print("🔍 Trying to collect gem at (\(world.characterX), \(world.characterZ))")
        print("🔍 Available gems: \(world.gems.map { "(\($0.x),\($0.z)) collected:\($0.collected)" })")

        if let index = world.gems.firstIndex(where: {
            $0.x == world.characterX && $0.z == world.characterZ && !$0.collected
        }) {
            world.gems[index].collected = true
            world.gemsCollected += 1
            print("✅ Gem collected successfully at index \(index)")
            await sceneManager?.animateCollectGem(at: world.characterX, z: world.characterZ)
            return true
        } else {
            // 더 자세한 에러 메시지
            let gemsAtPosition = world.gems.filter { $0.x == world.characterX && $0.z == world.characterZ }
            if !gemsAtPosition.isEmpty && gemsAtPosition.allSatisfy({ $0.collected }) {
                world.errorMessage = "이 위치의 보석은 이미 수집했습니다."
            } else {
                world.errorMessage = "이 위치에 수집할 보석이 없습니다. 현재 위치: (\(world.characterX), \(world.characterZ))"
            }
            print("❌ \(world.errorMessage)")
            return false
        }
    }
    
    @MainActor
    private func executeToggleSwitch() async -> Bool {
        if let index = world.switches.firstIndex(where: {
            $0.x == world.characterX && $0.z == world.characterZ
        }) {
            world.switches[index].isOpen.toggle()
            if world.switches[index].isOpen {
                world.switchesActivated += 1
            } else {
                world.switchesActivated -= 1
            }
            await sceneManager?.animateToggleSwitch(at: world.characterX, z: world.characterZ, isOpen: world.switches[index].isOpen)
            return true
        } else {
            world.errorMessage = "이 위치에 스위치가 없습니다."
            return false
        }
    }
    
    // MARK: - Resource Commands
    
    @MainActor
    private func executeChopTree() async -> Bool {
        // 현재 위치에 나무가 있는지 확인
        if let index = world.worldObjects.firstIndex(where: {
            $0.x == world.characterX && $0.z == world.characterZ &&
            $0.type == .tree && !$0.isHarvested
        }) {
            world.worldObjects[index].health -= 1
            
            // 벌목 애니메이션
            await sceneManager?.animateChop(at: world.characterX, z: world.characterZ)
            
            if world.worldObjects[index].health <= 0 {
                // 나무 쓰러짐!
                world.worldObjects[index].isHarvested = true
                let yield = world.worldObjects[index].resourceYield
                world.inventory.add(yield.type, amount: yield.amount)
                await sceneManager?.animateTreeFall(at: world.characterX, z: world.characterZ)
                print("🪵 나무 벌목 완료! +\(yield.amount) \(yield.type.rawValue)")
            } else {
                print("🪓 나무 벌목 중... 남은 체력: \(world.worldObjects[index].health)")
            }
            return true
        } else {
            world.errorMessage = "이 위치에 벨 수 있는 나무가 없습니다."
            return false
        }
    }
    
    @MainActor
    private func executeMineStone() async -> Bool {
        if let index = world.worldObjects.firstIndex(where: {
            $0.x == world.characterX && $0.z == world.characterZ &&
            $0.type == .rock && !$0.isHarvested
        }) {
            world.worldObjects[index].health -= 1
            
            await sceneManager?.animateMine(at: world.characterX, z: world.characterZ)
            
            if world.worldObjects[index].health <= 0 {
                world.worldObjects[index].isHarvested = true
                let yield = world.worldObjects[index].resourceYield
                world.inventory.add(yield.type, amount: yield.amount)
                await sceneManager?.animateRockBreak(at: world.characterX, z: world.characterZ)
                print("🪨 바위 채굴 완료! +\(yield.amount) \(yield.type.rawValue)")
            }
            return true
        } else {
            world.errorMessage = "이 위치에 캘 수 있는 바위가 없습니다."
            return false
        }
    }
    
    @MainActor
    private func executeMineIron() async -> Bool {
        if let index = world.worldObjects.firstIndex(where: {
            $0.x == world.characterX && $0.z == world.characterZ &&
            $0.type == .oreDeposit && !$0.isHarvested
        }) {
            world.worldObjects[index].health -= 1
            
            await sceneManager?.animateMine(at: world.characterX, z: world.characterZ)
            
            if world.worldObjects[index].health <= 0 {
                world.worldObjects[index].isHarvested = true
                let yield = world.worldObjects[index].resourceYield
                world.inventory.add(yield.type, amount: yield.amount)
                print("⛏️ 철광석 채굴 완료! +\(yield.amount) \(yield.type.rawValue)")
            }
            return true
        } else {
            world.errorMessage = "이 위치에 캘 수 있는 철광석이 없습니다."
            return false
        }
    }
    
    @MainActor
    private func executeCraft(recipe: Recipe) async -> Bool {
        // 재료 확인
        guard world.inventory.hasAll(recipe.inputs) else {
            let missing = recipe.inputs.filter { !world.inventory.has($0.key, amount: $0.value) }
            let missingStr = missing.map { "\($0.key.rawValue) \($0.value)개" }.joined(separator: ", ")
            world.errorMessage = "재료가 부족합니다. 필요: \(missingStr)"
            return false
        }
        
        // 재료 소모
        _ = world.inventory.removeAll(recipe.inputs)
        
        // 결과물 생성
        world.inventory.add(recipe.output, amount: recipe.outputAmount)
        
        await sceneManager?.animateCraft()
        print("🔨 제작 완료! +\(recipe.outputAmount) \(recipe.output.rawValue)")
        return true
    }
    
    @MainActor
    private func executeBuild() async -> Bool {
        // 현재 위치에 건설 지점이 있는지 확인
        if let index = world.buildSites.firstIndex(where: {
            $0.x == world.characterX && $0.z == world.characterZ && !$0.isComplete
        }) {
            let site = world.buildSites[index]
            
            // 필요한 자원 확인 (매 build마다 일부 소모)
            let requiredPerBuild = site.structureType.requiredResources.mapValues { max(1, $0 / 5) }
            
            guard world.inventory.hasAll(requiredPerBuild) else {
                let needed = site.structureType.requiredResources
                let neededStr = needed.map { "\($0.key.rawValue) \($0.value)개" }.joined(separator: ", ")
                world.errorMessage = "\(site.structureType.rawValue) 건설에 필요: \(neededStr)"
                return false
            }
            
            // 자원 소모
            _ = world.inventory.removeAll(requiredPerBuild)
            
            // 진행도 증가
            world.buildSites[index].progress += site.progressPerBuild
            
            await sceneManager?.animateBuild(at: world.characterX, z: world.characterZ, progress: world.buildSites[index].progress)
            
            if world.buildSites[index].isComplete {
                print("🏗️ \(site.structureType.rawValue) 건설 완료!")
                await sceneManager?.animateBuildComplete(at: world.characterX, z: world.characterZ, type: site.structureType)
            } else {
                print("🔧 건설 중... \(world.buildSites[index].progress)%")
            }
            return true
        } else {
            world.errorMessage = "이 위치에 건설 지점이 없습니다."
            return false
        }
    }
}
