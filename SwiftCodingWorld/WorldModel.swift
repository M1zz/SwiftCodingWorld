import Foundation
import SceneKit

// MARK: - Tile Types
enum TileType: Int, Codable {
    case empty = 0
    case ground = 1
    case groundWithGem = 2
    case groundWithSwitch = 3
    case wall = 4
    case stair = 5
}

// MARK: - Direction
enum Direction: Int, CaseIterable, Codable {
    case north = 0  // -Z
    case east = 1   // +X
    case south = 2  // +Z
    case west = 3   // -X
    
    var vector: (Int, Int) {
        switch self {
        case .north: return (0, -1)
        case .east: return (1, 0)
        case .south: return (0, 1)
        case .west: return (-1, 0)
        }
    }
    
    var angle: CGFloat {
        switch self {
        case .north: return 0
        case .east: return -.pi / 2
        case .south: return .pi
        case .west: return .pi / 2
        }
    }
    
    var left: Direction {
        Direction(rawValue: (rawValue + 3) % 4)!
    }
    
    var right: Direction {
        Direction(rawValue: (rawValue + 1) % 4)!
    }
}

// MARK: - Game Object State
struct GemState: Identifiable {
    let id = UUID()
    var x: Int
    var z: Int
    var collected: Bool = false
    var node: SCNNode?
}

struct SwitchState: Identifiable {
    let id = UUID()
    var x: Int
    var z: Int
    var isOpen: Bool = false
    var node: SCNNode?
    var lightNode: SCNNode?
}

// MARK: - World Model
class WorldModel: ObservableObject {
    @Published var characterX: Int
    @Published var characterZ: Int
    @Published var characterDirection: Direction
    @Published var gems: [GemState]
    @Published var switches: [SwitchState]
    @Published var gemsCollected: Int = 0
    @Published var switchesActivated: Int = 0
    @Published var totalGems: Int
    @Published var totalSwitches: Int
    @Published var isRunning: Bool = false
    @Published var isComplete: Bool = false
    @Published var hasError: Bool = false
    @Published var errorMessage: String = ""
    
    let width: Int
    let depth: Int
    let tiles: [[TileType]]
    let heights: [[Int]]
    
    // Starting position
    let startX: Int
    let startZ: Int
    let startDirection: Direction
    
    init() {
        // Default level layout (matching Swift Playgrounds "Toggle Switch" level)
        self.width = 5
        self.depth = 5

        // Tile layout: character starts bottom-left, gem in middle, switch at end
        self.tiles = [
            [.empty,  .empty,   .empty,      .empty,  .empty],
            [.empty,  .ground,  .ground,     .ground, .empty],
            [.empty,  .ground,  .empty,      .ground, .empty],
            [.empty,  .ground,  .ground,     .ground, .empty],
            [.empty,  .empty,   .empty,      .empty,  .empty],
        ]

        self.heights = [
            [0, 0, 0, 0, 0],
            [0, 0, 0, 0, 0],
            [0, 0, 0, 0, 0],
            [0, 0, 0, 0, 0],
            [0, 0, 0, 0, 0],
        ]

        self.startX = 1
        self.startZ = 3
        self.startDirection = .north

        self.characterX = 1
        self.characterZ = 3
        self.characterDirection = .north

        self.gems = [
            GemState(x: 1, z: 1)
        ]

        self.switches = [
            SwitchState(x: 3, z: 1)
        ]

        self.totalGems = 1
        self.totalSwitches = 1
    }

    init(level: LevelDefinition) {
        self.width = level.width
        self.depth = level.depth
        self.tiles = level.tiles
        self.heights = level.heights

        self.startX = level.startX
        self.startZ = level.startZ
        self.startDirection = level.startDirection

        self.characterX = level.startX
        self.characterZ = level.startZ
        self.characterDirection = level.startDirection

        self.gems = level.gems.map { GemState(x: $0.0, z: $0.1) }
        self.switches = level.switches.map { SwitchState(x: $0.0, z: $0.1) }

        self.totalGems = level.gems.count
        self.totalSwitches = level.switches.count
    }
    
    func reset() {
        characterX = startX
        characterZ = startZ
        characterDirection = startDirection
        gemsCollected = 0
        switchesActivated = 0
        isComplete = false
        hasError = false
        errorMessage = ""
        
        for i in gems.indices {
            gems[i].collected = false
        }
        for i in switches.indices {
            switches[i].isOpen = false
        }
    }
    
    func canMoveTo(x: Int, z: Int) -> Bool {
        guard x >= 0, x < width, z >= 0, z < depth else { return false }
        return tiles[z][x] != .empty
    }
    
    func nextPosition() -> (Int, Int) {
        let (dx, dz) = characterDirection.vector
        return (characterX + dx, characterZ + dz)
    }
}

// MARK: - Level Definitions
struct LevelDefinition {
    let title: String
    let subtitle: String
    let goal: String
    let description: String
    let width: Int
    let depth: Int
    let tiles: [[TileType]]
    let heights: [[Int]]
    let startX: Int
    let startZ: Int
    let startDirection: Direction
    let gems: [(Int, Int)]
    let switches: [(Int, Int)]
    let hints: [String]
}

let levels: [LevelDefinition] = [
    // Level 1: Simple forward + collect gem
    LevelDefinition(
        title: "보석 수집하기",
        subtitle: "코딩 배우기 1",
        goal: "보석을 수집하세요.",
        description: "Byte를 앞으로 움직여서 보석을 수집하세요.\nmoveForward()와 collectGem() 명령을 사용합니다.",
        width: 5, depth: 5,
        tiles: [
            [.empty, .empty,  .empty, .empty, .empty],
            [.empty, .ground, .empty, .empty, .empty],
            [.empty, .ground, .empty, .empty, .empty],
            [.empty, .ground, .empty, .empty, .empty],
            [.empty, .empty,  .empty, .empty, .empty],
        ],
        heights: Array(repeating: Array(repeating: 0, count: 5), count: 5),
        startX: 1, startZ: 3, startDirection: .north,
        gems: [(1, 1)],
        switches: [],
        hints: ["moveForward()를 두 번 사용한 뒤 collectGem()을 사용하세요."]
    ),
    // Level 2: Turn + collect
    LevelDefinition(
        title: "방향 전환하기",
        subtitle: "코딩 배우기 2",
        goal: "방향을 바꿔서 보석을 수집하세요.",
        description: "turnLeft() 명령으로 방향을 바꿀 수 있습니다.\n보석이 있는 곳까지 이동하세요.",
        width: 5, depth: 5,
        tiles: [
            [.empty, .empty,  .empty,  .empty, .empty],
            [.empty, .ground, .ground, .empty, .empty],
            [.empty, .ground, .empty,  .empty, .empty],
            [.empty, .ground, .empty,  .empty, .empty],
            [.empty, .empty,  .empty,  .empty, .empty],
        ],
        heights: Array(repeating: Array(repeating: 0, count: 5), count: 5),
        startX: 1, startZ: 3, startDirection: .north,
        gems: [(2, 1)],
        switches: [],
        hints: ["위로 이동한 후 turnLeft()로 오른쪽을... 아, turnRight가 없으니 turnLeft를 세 번 하세요!"]
    ),
    // Level 3: Toggle switch (matches the screenshot)
    LevelDefinition(
        title: "스위치 작동시키기",
        subtitle: "코딩 배우기 3",
        goal: "보석을 수집한 다음 스위치를 켜세요.",
        description: "Byte를 움직이고 보석을 수집하게 하는 방법을 배워봤습니다.\n이번 퍼즐에서는 새로운 명령인 toggleSwitch()를 배웁니다.",
        width: 5, depth: 5,
        tiles: [
            [.empty, .empty,  .empty,  .empty,  .empty],
            [.empty, .ground, .ground, .ground, .empty],
            [.empty, .ground, .empty,  .ground, .empty],
            [.empty, .ground, .ground, .ground, .empty],
            [.empty, .empty,  .empty,  .empty,  .empty],
        ],
        heights: Array(repeating: Array(repeating: 0, count: 5), count: 5),
        startX: 1, startZ: 3, startDirection: .north,
        gems: [(1, 1)],
        switches: [(3, 1)],
        hints: [
            "1. Byte를 보석이 있는 곳까지 움직이고 보석을 수집하는 명령을 입력합니다.",
            "2. Byte를 스위치가 있는 곳까지 움직이고 스위치를 작동시키는 명령을 추가로 입력합니다.",
            "3. 코드를 실행합니다."
        ]
    ),
    // Level 4: More complex
    LevelDefinition(
        title: "복합 퍼즐",
        subtitle: "코딩 배우기 4",
        goal: "모든 보석을 수집하고 모든 스위치를 켜세요.",
        description: "여러 보석과 스위치가 있는 복합 퍼즐입니다.\n지금까지 배운 모든 명령을 활용하세요.",
        width: 7, depth: 7,
        tiles: [
            [.empty, .empty,  .empty,  .empty,  .empty,  .empty,  .empty],
            [.empty, .ground, .ground, .ground, .ground, .ground, .empty],
            [.empty, .ground, .empty,  .empty,  .empty,  .ground, .empty],
            [.empty, .ground, .empty,  .empty,  .empty,  .ground, .empty],
            [.empty, .ground, .empty,  .empty,  .empty,  .ground, .empty],
            [.empty, .ground, .ground, .ground, .ground, .ground, .empty],
            [.empty, .empty,  .empty,  .empty,  .empty,  .empty,  .empty],
        ],
        heights: Array(repeating: Array(repeating: 0, count: 7), count: 7),
        startX: 1, startZ: 5, startDirection: .north,
        gems: [(1, 1), (5, 1)],
        switches: [(5, 5)],
        hints: ["외곽을 따라 이동하면서 보석과 스위치를 찾으세요."]
    ),
]
