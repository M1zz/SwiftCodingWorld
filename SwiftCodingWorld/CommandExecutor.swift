import Foundation
import SceneKit
import Combine

// MARK: - Command Types
enum Command: Equatable {
    case moveForward
    case turnLeft
    case collectGem
    case toggleSwitch
    
    var displayName: String {
        switch self {
        case .moveForward: return "moveForward()"
        case .turnLeft: return "turnLeft()"
        case .collectGem: return "collectGem()"
        case .toggleSwitch: return "toggleSwitch()"
        }
    }
}

// MARK: - Command Parser
class CommandParser {
    static func parse(_ code: String) -> [Command] {
        var commands: [Command] = []
        let lines = code.components(separatedBy: .newlines)
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("//") { continue }
            
            if trimmed.contains("moveForward") {
                commands.append(.moveForward)
            } else if trimmed.contains("turnLeft") {
                commands.append(.turnLeft)
            } else if trimmed.contains("collectGem") {
                commands.append(.collectGem)
            } else if trimmed.contains("toggleSwitch") {
                commands.append(.toggleSwitch)
            }
        }
        
        return commands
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
        
        commands = CommandParser.parse(code)
        if commands.isEmpty { return }
        
        world.isRunning = true
        isExecuting = true
        currentCommandIndex = -1
        
        executionTask = Task { @MainActor in
            // Reset world state visually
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
        case .collectGem:
            return await executeCollectGem()
        case .toggleSwitch:
            return await executeToggleSwitch()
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
}
