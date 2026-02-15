import Foundation
import SceneKit

// MARK: - Legacy Tile Types (호환용)
enum TileType: Int, Codable {
    case empty = 0
    case ground = 1
    case groundWithGem = 2
    case groundWithSwitch = 3
    case wall = 4
    case stair = 5
}

// MARK: - New Type System

/// 바닥 타입 (모두 이동 가능, 시각적 차이만)
enum GroundType: String, Codable, CaseIterable {
    // 🌱 잔디 타일 (12종)
    case grass          // 일반 잔디 - 기본 초록 (기존 호환성)
    case grassShort     // 짧은 잔디 - 밝은 초록, 골프장 느낌
    case grassLush      // 무성한 잔디 - 진한 초록, 풍성한 텍스처
    case grassDry       // 마른 잔디 - 황갈색, 건조한 느낌
    case grassMoss      // 이끼 잔디 - 청록색, 촉촉한 느낌
    case grassFlowery   // 꽃핀 잔디 - 초록 + 작은 꽃들
    case grassPatchy    // 패치진 잔디 - 군데군데 벗겨진 느낌
    case grassJungle    // 정글 잔디 - 진하고 울창한 열대 느낌
    case grassSpring    // 봄 잔디 - 밝고 신선한 연두색
    case grassAutumn    // 가을 잔디 - 붉은 기운 도는 가을 느낌
    case grassSwamp     // 늪지 잔디 - 어둡고 축축한 느낌
    case grassRocky     // 바위 잔디 - 돌 틈새의 성긴 잔디

    // 기본 지형
    case dirt       // 흙 - 갈색
    case stone      // 돌바닥 - 회색
    case path       // 포장길 - 밝은 돌 (룬 발광)
    case water      // 물 - 이동 불가 (유일한 예외)

    // 🆕 다양한 길 종류
    case cobblestone  // 자갈길 - 둥근 돌들
    case brickPath    // 벽돌길 - 붉은 벽돌
    case woodPath     // 나무길 - 판자
    
    // 🆕 PBR 텍스처 기반 고퀄리티 타일
    case metalTile    // 금속 타일 - PBR 텍스처
    case leatherTile  // 가죽 타일 - PBR 텍스처
    case stonePBR     // 돌 타일 (고퀄) - PBR 텍스처
    case woodPBR      // 나무 타일 (고퀄) - PBR 텍스처
    
    var isWalkable: Bool {
        self != .water
    }
    
    /// PBR 텍스처 사용 여부
    var usesPBRTexture: Bool {
        switch self {
        case .metalTile, .leatherTile, .stonePBR, .woodPBR:
            return true
        default:
            return false
        }
    }
    
    /// PBR 텍스처 폴더명
    var pbrTextureName: String? {
        switch self {
        case .metalTile:  return "Metal"
        case .leatherTile: return "Leather"
        case .stonePBR:   return "Stone"
        case .woodPBR:    return "Wood"
        default: return nil
        }
    }
    
    var color: NSColor {
        switch self {
        // 🌱 잔디 타일 색상
        case .grass: return NSColor(red: 0.35, green: 0.55, blue: 0.25, alpha: 1.0)
        case .grassShort: return NSColor(red: 0.45, green: 0.65, blue: 0.35, alpha: 1.0)
        case .grassLush: return NSColor(red: 0.25, green: 0.45, blue: 0.25, alpha: 1.0)
        case .grassDry: return NSColor(red: 0.55, green: 0.5, blue: 0.3, alpha: 1.0)
        case .grassMoss: return NSColor(red: 0.25, green: 0.55, blue: 0.45, alpha: 1.0)
        case .grassFlowery: return NSColor(red: 0.35, green: 0.6, blue: 0.3, alpha: 1.0)
        case .grassPatchy: return NSColor(red: 0.35, green: 0.50, blue: 0.25, alpha: 1.0)
        case .grassJungle: return NSColor(red: 0.20, green: 0.40, blue: 0.20, alpha: 1.0)
        case .grassSpring: return NSColor(red: 0.55, green: 0.70, blue: 0.40, alpha: 1.0)
        case .grassAutumn: return NSColor(red: 0.50, green: 0.45, blue: 0.25, alpha: 1.0)
        case .grassSwamp: return NSColor(red: 0.20, green: 0.35, blue: 0.25, alpha: 1.0)
        case .grassRocky: return NSColor(red: 0.40, green: 0.55, blue: 0.35, alpha: 1.0)

        // 기본 지형
        case .dirt:  return NSColor(red: 0.45, green: 0.32, blue: 0.2, alpha: 1.0)
        case .stone: return NSColor(red: 0.5, green: 0.5, blue: 0.52, alpha: 1.0)
        case .path:  return NSColor(red: 0.7, green: 0.68, blue: 0.6, alpha: 1.0)
        case .water: return NSColor(red: 0.2, green: 0.5, blue: 0.7, alpha: 1.0)
        case .cobblestone: return NSColor(red: 0.55, green: 0.52, blue: 0.48, alpha: 1.0)
        case .brickPath: return NSColor(red: 0.65, green: 0.35, blue: 0.25, alpha: 1.0)
        case .woodPath: return NSColor(red: 0.55, green: 0.4, blue: 0.25, alpha: 1.0)
        // PBR 타일 (폴백 색상)
        case .metalTile: return NSColor(red: 0.7, green: 0.72, blue: 0.75, alpha: 1.0)
        case .leatherTile: return NSColor(red: 0.45, green: 0.3, blue: 0.2, alpha: 1.0)
        case .stonePBR: return NSColor(red: 0.5, green: 0.5, blue: 0.52, alpha: 1.0)
        case .woodPBR: return NSColor(red: 0.55, green: 0.4, blue: 0.28, alpha: 1.0)
        }
    }
}

/// 오브젝트 타입 (타일 위에 배치)
enum ObjectType: String, Codable {
    case none           // 없음
    case rock           // 바위 (blocking)
    case tree           // 나무 (blocking)
    case grassTuft      // 풀숲 (non-blocking, 장식)
    case flower         // 꽃 (non-blocking, 장식)
    case gem            // 보석 (non-blocking, 수집)
    case switchObj      // 스위치 (non-blocking, 상호작용)
    case stairNorth     // 북쪽 계단
    case stairEast      // 동쪽 계단
    case stairSouth     // 남쪽 계단
    case stairWest      // 서쪽 계단
    
    var isBlocking: Bool {
        switch self {
        case .rock, .tree:
            return true
        default:
            return false
        }
    }
    
    var isStair: Bool {
        switch self {
        case .stairNorth, .stairEast, .stairSouth, .stairWest:
            return true
        default:
            return false
        }
    }
    
    var stairDirection: Direction? {
        switch self {
        case .stairNorth: return .north
        case .stairEast:  return .east
        case .stairSouth: return .south
        case .stairWest:  return .west
        default: return nil
        }
    }
}

/// 새로운 타일 구조 (바닥 + 오브젝트)
struct Tile: Codable {
    var ground: GroundType
    var object: ObjectType
    
    init(ground: GroundType = .grass, object: ObjectType = .none) {
        self.ground = ground
        self.object = object
    }
    
    var isWalkable: Bool {
        ground.isWalkable && !object.isBlocking
    }
    
    // 기존 TileType에서 변환
    static func from(legacy: TileType) -> Tile {
        switch legacy {
        case .empty:
            return Tile(ground: .water, object: .none)
        case .ground:
            return Tile(ground: .grass, object: .none)
        case .groundWithGem:
            return Tile(ground: .path, object: .gem)
        case .groundWithSwitch:
            return Tile(ground: .stone, object: .switchObj)
        case .wall:
            return Tile(ground: .stone, object: .rock)
        case .stair:
            return Tile(ground: .stone, object: .stairNorth)
        }
    }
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

// MARK: - Showcase Mode (개발자 모드용)
enum ShowcaseMode {
    case none           // 일반 모드
    case tiles          // 타일 쇼케이스
    case objects        // 오브젝트 쇼케이스
    case blocks         // 블록 쇼케이스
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

struct NPCInstance: Identifiable {
    let id = UUID()
    let npcId: String  // StorySystem의 NPC id 참조
    var x: Int
    var z: Int
    var node: SCNNode?
}

// MARK: - World Model
class WorldModel: ObservableObject {
    @Published var characterX: Int
    @Published var characterZ: Int
    @Published var characterDirection: Direction
    @Published var gems: [GemState]
    @Published var switches: [SwitchState]
    @Published var npcInstances: [NPCInstance] = []
    @Published var gemsCollected: Int = 0
    @Published var switchesActivated: Int = 0
    @Published var totalGems: Int
    @Published var totalSwitches: Int
    @Published var isRunning: Bool = false
    @Published var isComplete: Bool = false
    @Published var hasError: Bool = false
    @Published var errorMessage: String = ""
    
    // 변수 시스템 (블록 프로그래밍용)
    @Published var variables: [String: Int] = [:]
    @Published var speechBubble: String? = nil  // 캐릭터 말풍선
    
    // 함수 저장소 (사용자 정의 함수)
    var userFunctions: [String: [Any]] = [:]  // 함수명 -> 블록 배열
    
    // 자원 시스템
    @Published var worldObjects: [WorldObject] = []
    @Published var buildSites: [BuildSite] = []
    let inventory = Inventory()
    
    // 🛠️ 개발자 쇼케이스 모드
    var showcaseMode: ShowcaseMode = .none
    var groundTypeMap: [[GroundType]]? = nil  // 커스텀 바닥 타입 맵
    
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

        // NPC 초기화 (LevelDefinition에는 npcs가 없으므로 빈 배열)
        // Episode를 통해 초기화하는 경우에만 NPC가 설정됨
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
        
        // 변수/함수 초기화
        variables.removeAll()
        userFunctions.removeAll()
        speechBubble = nil
        
        for i in gems.indices {
            gems[i].collected = false
        }
        for i in switches.indices {
            switches[i].isOpen = false
        }
    }
    
    func clearError() {
        hasError = false
        errorMessage = ""
    }
    
    func canMoveTo(x: Int, z: Int) -> Bool {
        guard x >= 0, x < width, z >= 0, z < depth else { return false }
        return tiles[z][x] != .empty
    }
    
    func nextPosition() -> (Int, Int) {
        let (dx, dz) = characterDirection.vector
        return (characterX + dx, characterZ + dz)
    }
    
    func positionInDirection(_ direction: Direction) -> (Int, Int) {
        let (dx, dz) = direction.vector
        return (characterX + dx, characterZ + dz)
    }
    
    func positionInDirection(_ direction: Direction, from position: (Int, Int)) -> (Int, Int) {
        let (dx, dz) = direction.vector
        return (position.0 + dx, position.1 + dz)
    }

    // MARK: - NPC Interaction

    /// 캐릭터 인접 타일에 NPC가 있는지 확인
    func getNearbyNPC() -> NPCInstance? {
        let adjacentPositions = [
            (characterX - 1, characterZ),     // 왼쪽
            (characterX + 1, characterZ),     // 오른쪽
            (characterX, characterZ - 1),     // 위
            (characterX, characterZ + 1),     // 아래
        ]

        for npc in npcInstances {
            if adjacentPositions.contains(where: { $0.0 == npc.x && $0.1 == npc.z }) {
                return npc
            }
        }
        return nil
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

// MARK: - CodeRuins 레벨 정의
let levels: [LevelDefinition] = [
    // Level 1: 태초의 정원 - 깨어남
    LevelDefinition(
        title: "깨어남",
        subtitle: "태초의 정원",
        goal: "코어 조각을 회수하세요.",
        description: """
눈을 떴다. 어디인지 모르겠다.
오래된 돌 위에 빛나는 무언가가 보인다...

바이트가 속삭인다:
"코어 조각이야. 회수해줘. 세계를 복원하는 열쇠야."

moveForward()로 앞으로 나아가고,
collectGem()으로 조각을 회수해.
""",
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
        hints: ["moveForward()를 두 번 써서 앞으로 가고, collectGem()으로 코어 조각을 회수해."]
    ),
    // Level 2: 갈림길
    LevelDefinition(
        title: "잊힌 갈림길",
        subtitle: "태초의 정원",
        goal: "방향을 바꿔 코어 조각을 찾으세요.",
        description: """
길이 꺾여 있다. 그냥 앞으로만 갈 수 없어.

바이트가 말한다:
"turnLeft() — 왼쪽으로 돌 수 있어. 방향을 바꿔봐."

새로운 명령을 배웠다. 세계가 조금씩 떠오른다.
""",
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
    // Level 3: 게이트 활성화
    LevelDefinition(
        title: "잠든 게이트",
        subtitle: "태초의 정원",
        goal: "코어 조각을 모으고 게이트를 활성화하세요.",
        description: """
오래된 게이트가 보인다. 빛을 잃은 채 잠들어 있다.

바이트가 설명한다:
"toggleSwitch() — 게이트를 깨울 수 있어.
코어 조각을 먼저 모으고, 게이트를 활성화해."

게이트가 켜지면, 새로운 길이 열릴지도 몰라.
""",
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
            "1. 바이트를 코어 조각이 있는 곳까지 이동시키고 collectGem()으로 회수해.",
            "2. 게이트가 있는 곳까지 이동한 뒤 toggleSwitch()로 활성화해.",
            "3. 코드를 실행해서 확인해봐."
        ]
    ),
    // Level 4: 순환의 길
    LevelDefinition(
        title: "순환의 유적",
        subtitle: "태초의 정원",
        goal: "모든 코어 조각을 회수하고 게이트를 활성화하세요.",
        description: """
거대한 순환 구조의 유적이 나타났다.
여러 개의 코어 조각이 흩어져 있다.

바이트가 중얼거린다:
"이곳은 '루프'의 수호자가 지키던 곳이야.
반복의 힘... 언젠가 배우게 될 거야."

지금은 하나씩, 차근차근.
""",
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
        hints: ["유적의 외곽을 따라 이동하며 코어 조각과 게이트를 찾아봐."]
    ),
]
