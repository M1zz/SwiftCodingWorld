import Foundation
import SwiftUI

// MARK: - Map Category
enum MapCategory: String, CaseIterable, Codable {
    case mini = "미니"           // 3x3, 3x4
    case small = "소형"          // 4x4, 5x5
    case medium = "중형"         // 6x6, 5x8
    case large = "대형"          // 8x8, 10x10
    case stairs = "계단"         // 높이 변화
    case island = "섬"           // 물+섬
    case maze = "미로"           // 미로형
    case custom = "커스텀"
    
    var icon: String {
        switch self {
        case .mini: return "square.grid.2x2"
        case .small: return "square.grid.3x3"
        case .medium: return "rectangle.grid.3x2"
        case .large: return "square.grid.4x3.fill"
        case .stairs: return "stairs"
        case .island: return "drop.fill"
        case .maze: return "rectangle.3.group"
        case .custom: return "pencil"
        }
    }
    
    var color: Color {
        switch self {
        case .mini: return .green
        case .small: return .blue
        case .medium: return .purple
        case .large: return .orange
        case .stairs: return .brown
        case .island: return .cyan
        case .maze: return .pink
        case .custom: return .gray
        }
    }
}

// MARK: - Decoration Type
enum DecorationType: String, Codable, CaseIterable {
    case tree = "나무"
    case oakTree = "참나무"
    case cactus = "선인장"
    case rock = "바위"
    case smallRock = "작은돌"
    case flower = "꽃"
    case grass = "풀"
    case mushroom = "버섯"
    case crystal = "수정"
    case lilyPad = "연잎"
    case reed = "갈대"
    case vine = "덩굴"
    case rune = "룬"
    
    var emoji: String {
        switch self {
        case .tree: return "🌲"
        case .oakTree: return "🌳"
        case .cactus: return "🌵"
        case .rock: return "🪨"
        case .smallRock: return "🪨"
        case .flower: return "🌸"
        case .grass: return "🌿"
        case .mushroom: return "🍄"
        case .crystal: return "💎"
        case .lilyPad: return "🪷"
        case .reed: return "🌾"
        case .vine: return "🌿"
        case .rune: return "✨"
        }
    }
}

// MARK: - Decoration
struct Decoration: Codable, Identifiable {
    let id: String
    let type: DecorationType
    let x: Float
    let z: Float
    let scale: Float
    let rotation: Float
    
    init(type: DecorationType, x: Float, z: Float, scale: Float = 1.0, rotation: Float = 0) {
        self.id = UUID().uuidString
        self.type = type
        self.x = x
        self.z = z
        self.scale = scale
        self.rotation = rotation
    }
}

// MARK: - Map Template
struct MapTemplate: Identifiable, Codable {
    let id: String
    let name: String
    let category: MapCategory
    let difficulty: Int  // 1-5
    let width: Int
    let depth: Int
    let tiles: [[Int]]   // 0=empty(water), 1=ground
    let heights: [[Int]]
    let decorations: [Decoration]
    let description: String
    
    var size: String {
        "\(width)×\(depth)"
    }
    
    var totalTiles: Int {
        tiles.flatMap { $0 }.filter { $0 == 1 }.count
    }
    
    // Convert to TileType array for WorldModel
    func toTileTypes() -> [[TileType]] {
        tiles.map { row in
            row.map { $0 == 0 ? TileType.empty : TileType.ground }
        }
    }
}

// MARK: - Map Template Library
class MapTemplateLibrary {
    static let shared = MapTemplateLibrary()
    
    let templates: [MapTemplate]
    
    private init() {
        templates = Self.createAllTemplates()
    }
    
    func templates(for category: MapCategory) -> [MapTemplate] {
        templates.filter { $0.category == category }
    }
    
    func template(byId id: String) -> MapTemplate? {
        templates.first { $0.id == id }
    }
    
    // MARK: - Template Definitions
    private static func createAllTemplates() -> [MapTemplate] {
        var all: [MapTemplate] = []
        
        // ========== MINI (3x3, 3x4) ==========
        all.append(contentsOf: createMiniTemplates())
        
        // ========== SMALL (4x4, 5x5) ==========
        all.append(contentsOf: createSmallTemplates())
        
        // ========== MEDIUM (6x6, 5x8) ==========
        all.append(contentsOf: createMediumTemplates())
        
        // ========== LARGE (8x8, 10x10) ==========
        all.append(contentsOf: createLargeTemplates())
        
        // ========== STAIRS ==========
        all.append(contentsOf: createStairsTemplates())
        
        // ========== ISLAND ==========
        all.append(contentsOf: createIslandTemplates())
        
        // ========== MAZE ==========
        all.append(contentsOf: createMazeTemplates())
        
        return all
    }
    
    // MARK: - Mini Templates
    private static func createMiniTemplates() -> [MapTemplate] {
        [
            // 3x3 직선
            MapTemplate(
                id: "mini-line-3",
                name: "직선 3칸",
                category: .mini,
                difficulty: 1,
                width: 3, depth: 3,
                tiles: [
                    [0, 0, 0],
                    [1, 1, 1],
                    [0, 0, 0],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 3), count: 3),
                decorations: [],
                description: "가장 기본적인 3칸 직선"
            ),
            
            // 3x3 ㄱ자
            MapTemplate(
                id: "mini-L-3x3",
                name: "ㄱ자 코너",
                category: .mini,
                difficulty: 1,
                width: 3, depth: 3,
                tiles: [
                    [0, 1, 0],
                    [0, 1, 0],
                    [0, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 3), count: 3),
                decorations: [],
                description: "방향 전환 연습용 ㄱ자"
            ),
            
            // 3x4 직선
            MapTemplate(
                id: "mini-line-4",
                name: "직선 4칸",
                category: .mini,
                difficulty: 1,
                width: 3, depth: 4,
                tiles: [
                    [0, 0, 0],
                    [0, 1, 0],
                    [0, 1, 0],
                    [0, 1, 0],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 3), count: 4),
                decorations: [],
                description: "4칸 직선 이동"
            ),
            
            // 3x3 T자
            MapTemplate(
                id: "mini-T-3x3",
                name: "T자 갈림길",
                category: .mini,
                difficulty: 2,
                width: 3, depth: 3,
                tiles: [
                    [1, 1, 1],
                    [0, 1, 0],
                    [0, 1, 0],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 3), count: 3),
                decorations: [],
                description: "선택이 필요한 T자 갈림길"
            ),
            
            // 3x3 십자
            MapTemplate(
                id: "mini-cross-3x3",
                name: "십자 교차로",
                category: .mini,
                difficulty: 2,
                width: 3, depth: 3,
                tiles: [
                    [0, 1, 0],
                    [1, 1, 1],
                    [0, 1, 0],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 3), count: 3),
                decorations: [],
                description: "4방향 교차로"
            ),
        ]
    }
    
    // MARK: - Small Templates
    private static func createSmallTemplates() -> [MapTemplate] {
        [
            // 4x4 사각 외곽
            MapTemplate(
                id: "small-square-4x4",
                name: "사각 트랙",
                category: .small,
                difficulty: 2,
                width: 4, depth: 4,
                tiles: [
                    [1, 1, 1, 1],
                    [1, 0, 0, 1],
                    [1, 0, 0, 1],
                    [1, 1, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 4), count: 4),
                decorations: [],
                description: "외곽을 따라 한 바퀴"
            ),
            
            // 5x5 사각 외곽
            MapTemplate(
                id: "small-square-5x5",
                name: "큰 사각 트랙",
                category: .small,
                difficulty: 2,
                width: 5, depth: 5,
                tiles: [
                    [1, 1, 1, 1, 1],
                    [1, 0, 0, 0, 1],
                    [1, 0, 0, 0, 1],
                    [1, 0, 0, 0, 1],
                    [1, 1, 1, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 5), count: 5),
                decorations: [],
                description: "5x5 외곽 트랙"
            ),
            
            // 5x5 ㄹ자
            MapTemplate(
                id: "small-zigzag-5x5",
                name: "지그재그",
                category: .small,
                difficulty: 3,
                width: 5, depth: 5,
                tiles: [
                    [1, 1, 1, 0, 0],
                    [0, 0, 1, 0, 0],
                    [0, 0, 1, 1, 1],
                    [0, 0, 0, 0, 1],
                    [0, 0, 1, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 5), count: 5),
                decorations: [],
                description: "방향 전환이 많은 지그재그"
            ),
            
            // 4x4 대각선
            MapTemplate(
                id: "small-diagonal-4x4",
                name: "대각선 경로",
                category: .small,
                difficulty: 2,
                width: 4, depth: 4,
                tiles: [
                    [1, 0, 0, 0],
                    [1, 1, 0, 0],
                    [0, 1, 1, 0],
                    [0, 0, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 4), count: 4),
                decorations: [],
                description: "대각선으로 이동"
            ),
            
            // 5x5 스파이럴
            MapTemplate(
                id: "small-spiral-5x5",
                name: "소용돌이",
                category: .small,
                difficulty: 3,
                width: 5, depth: 5,
                tiles: [
                    [1, 1, 1, 1, 1],
                    [0, 0, 0, 0, 1],
                    [1, 1, 1, 0, 1],
                    [1, 0, 0, 0, 1],
                    [1, 1, 1, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 5), count: 5),
                decorations: [],
                description: "안쪽으로 말려 들어가는 소용돌이"
            ),
            
            // 5x5 H자
            MapTemplate(
                id: "small-H-5x5",
                name: "H자 구조",
                category: .small,
                difficulty: 2,
                width: 5, depth: 5,
                tiles: [
                    [1, 0, 0, 0, 1],
                    [1, 0, 0, 0, 1],
                    [1, 1, 1, 1, 1],
                    [1, 0, 0, 0, 1],
                    [1, 0, 0, 0, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 5), count: 5),
                decorations: [],
                description: "H자 형태의 대칭 구조"
            ),
        ]
    }
    
    // MARK: - Medium Templates
    private static func createMediumTemplates() -> [MapTemplate] {
        [
            // 6x6 외곽 + 내부
            MapTemplate(
                id: "medium-ring-6x6",
                name: "이중 고리",
                category: .medium,
                difficulty: 3,
                width: 6, depth: 6,
                tiles: [
                    [1, 1, 1, 1, 1, 1],
                    [1, 0, 0, 0, 0, 1],
                    [1, 0, 1, 1, 0, 1],
                    [1, 0, 1, 1, 0, 1],
                    [1, 0, 0, 0, 0, 1],
                    [1, 1, 1, 1, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 6), count: 6),
                decorations: [],
                description: "내부에 섬이 있는 이중 구조"
            ),
            
            // 5x8 긴 통로
            MapTemplate(
                id: "medium-corridor-5x8",
                name: "긴 복도",
                category: .medium,
                difficulty: 3,
                width: 5, depth: 8,
                tiles: [
                    [0, 0, 1, 0, 0],
                    [0, 0, 1, 0, 0],
                    [0, 1, 1, 1, 0],
                    [0, 1, 0, 1, 0],
                    [0, 1, 0, 1, 0],
                    [0, 1, 1, 1, 0],
                    [0, 0, 1, 0, 0],
                    [0, 0, 1, 0, 0],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 5), count: 8),
                decorations: [],
                description: "긴 복도와 중앙 홀"
            ),
            
            // 6x6 미로형
            MapTemplate(
                id: "medium-maze-6x6",
                name: "단순 미로",
                category: .medium,
                difficulty: 4,
                width: 6, depth: 6,
                tiles: [
                    [1, 1, 1, 1, 0, 0],
                    [0, 0, 0, 1, 0, 0],
                    [1, 1, 0, 1, 1, 1],
                    [1, 0, 0, 0, 0, 1],
                    [1, 0, 1, 1, 0, 1],
                    [1, 1, 1, 1, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 6), count: 6),
                decorations: [],
                description: "출구를 찾아가는 미로"
            ),
            
            // 3x8 긴 직선
            MapTemplate(
                id: "medium-long-3x8",
                name: "마라톤 코스",
                category: .medium,
                difficulty: 2,
                width: 3, depth: 8,
                tiles: [
                    [0, 1, 0],
                    [0, 1, 0],
                    [0, 1, 0],
                    [0, 1, 0],
                    [0, 1, 0],
                    [0, 1, 0],
                    [0, 1, 0],
                    [0, 1, 0],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 3), count: 8),
                decorations: [],
                description: "반복문 학습용 긴 직선"
            ),
            
            // 6x6 십자가
            MapTemplate(
                id: "medium-cross-6x6",
                name: "대형 십자",
                category: .medium,
                difficulty: 3,
                width: 6, depth: 6,
                tiles: [
                    [0, 0, 1, 1, 0, 0],
                    [0, 0, 1, 1, 0, 0],
                    [1, 1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1, 1],
                    [0, 0, 1, 1, 0, 0],
                    [0, 0, 1, 1, 0, 0],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 6), count: 6),
                decorations: [],
                description: "넓은 십자 형태"
            ),
        ]
    }
    
    // MARK: - Large Templates
    private static func createLargeTemplates() -> [MapTemplate] {
        [
            // 8x8 외곽
            MapTemplate(
                id: "large-square-8x8",
                name: "대형 트랙",
                category: .large,
                difficulty: 4,
                width: 8, depth: 8,
                tiles: [
                    [1, 1, 1, 1, 1, 1, 1, 1],
                    [1, 0, 0, 0, 0, 0, 0, 1],
                    [1, 0, 0, 0, 0, 0, 0, 1],
                    [1, 0, 0, 0, 0, 0, 0, 1],
                    [1, 0, 0, 0, 0, 0, 0, 1],
                    [1, 0, 0, 0, 0, 0, 0, 1],
                    [1, 0, 0, 0, 0, 0, 0, 1],
                    [1, 1, 1, 1, 1, 1, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 8), count: 8),
                decorations: [],
                description: "8x8 대형 외곽 트랙"
            ),
            
            // 8x8 복잡한 미로
            MapTemplate(
                id: "large-maze-8x8",
                name: "복잡한 미로",
                category: .large,
                difficulty: 5,
                width: 8, depth: 8,
                tiles: [
                    [1, 1, 1, 1, 1, 1, 1, 1],
                    [1, 0, 0, 1, 0, 0, 0, 1],
                    [1, 0, 1, 1, 1, 1, 0, 1],
                    [1, 0, 1, 0, 0, 1, 0, 1],
                    [1, 0, 1, 0, 1, 1, 0, 1],
                    [1, 0, 0, 0, 1, 0, 0, 1],
                    [1, 1, 1, 0, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1, 1, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 8), count: 8),
                decorations: [],
                description: "길찾기가 필요한 복잡한 미로"
            ),
            
            // 10x10 거대 맵
            MapTemplate(
                id: "large-arena-10x10",
                name: "아레나",
                category: .large,
                difficulty: 5,
                width: 10, depth: 10,
                tiles: [
                    [0, 0, 1, 1, 1, 1, 1, 1, 0, 0],
                    [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                    [1, 1, 1, 0, 0, 0, 0, 1, 1, 1],
                    [1, 1, 0, 0, 1, 1, 0, 0, 1, 1],
                    [1, 1, 0, 1, 1, 1, 1, 0, 1, 1],
                    [1, 1, 0, 1, 1, 1, 1, 0, 1, 1],
                    [1, 1, 0, 0, 1, 1, 0, 0, 1, 1],
                    [1, 1, 1, 0, 0, 0, 0, 1, 1, 1],
                    [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                    [0, 0, 1, 1, 1, 1, 1, 1, 0, 0],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 10), count: 10),
                decorations: [],
                description: "원형 아레나 형태의 거대 맵"
            ),
        ]
    }
    
    // MARK: - Stairs Templates
    private static func createStairsTemplates() -> [MapTemplate] {
        [
            // 5x5 2단 계단
            MapTemplate(
                id: "stairs-2level-5x5",
                name: "2단 계단",
                category: .stairs,
                difficulty: 3,
                width: 5, depth: 5,
                tiles: [
                    [0, 0, 0, 0, 0],
                    [0, 1, 1, 1, 0],
                    [0, 1, 1, 1, 0],
                    [0, 1, 1, 1, 0],
                    [0, 0, 0, 0, 0],
                ],
                heights: [
                    [0, 0, 0, 0, 0],
                    [0, 2, 2, 2, 0],
                    [0, 1, 1, 1, 0],
                    [0, 0, 0, 0, 0],
                    [0, 0, 0, 0, 0],
                ],
                decorations: [],
                description: "높이가 다른 2단 구조"
            ),
            
            // 5x5 피라미드
            MapTemplate(
                id: "stairs-pyramid-5x5",
                name: "피라미드",
                category: .stairs,
                difficulty: 4,
                width: 5, depth: 5,
                tiles: [
                    [1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1],
                ],
                heights: [
                    [0, 0, 0, 0, 0],
                    [0, 1, 1, 1, 0],
                    [0, 1, 2, 1, 0],
                    [0, 1, 1, 1, 0],
                    [0, 0, 0, 0, 0],
                ],
                decorations: [],
                description: "중앙이 높은 피라미드"
            ),
            
            // 6x6 계단식 테라스
            MapTemplate(
                id: "stairs-terrace-6x6",
                name: "테라스",
                category: .stairs,
                difficulty: 4,
                width: 6, depth: 6,
                tiles: [
                    [1, 1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1, 1],
                ],
                heights: [
                    [0, 0, 0, 0, 0, 0],
                    [0, 1, 1, 1, 1, 0],
                    [0, 1, 2, 2, 1, 0],
                    [0, 1, 2, 2, 1, 0],
                    [0, 1, 1, 1, 1, 0],
                    [0, 0, 0, 0, 0, 0],
                ],
                decorations: [],
                description: "3단 테라스 구조"
            ),
            
            // 4x6 오르막 경사
            MapTemplate(
                id: "stairs-slope-4x6",
                name: "오르막길",
                category: .stairs,
                difficulty: 3,
                width: 4, depth: 6,
                tiles: [
                    [0, 1, 1, 0],
                    [0, 1, 1, 0],
                    [0, 1, 1, 0],
                    [0, 1, 1, 0],
                    [0, 1, 1, 0],
                    [0, 1, 1, 0],
                ],
                heights: [
                    [0, 0, 0, 0],
                    [0, 1, 1, 0],
                    [0, 2, 2, 0],
                    [0, 3, 3, 0],
                    [0, 4, 4, 0],
                    [0, 5, 5, 0],
                ],
                decorations: [],
                description: "점점 높아지는 오르막길"
            ),
            
            // 5x5 절벽
            MapTemplate(
                id: "stairs-cliff-5x5",
                name: "절벽",
                category: .stairs,
                difficulty: 3,
                width: 5, depth: 5,
                tiles: [
                    [1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1],
                    [0, 0, 0, 0, 0],
                    [1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1],
                ],
                heights: [
                    [2, 2, 2, 2, 2],
                    [2, 2, 2, 2, 2],
                    [0, 0, 0, 0, 0],
                    [0, 0, 0, 0, 0],
                    [0, 0, 0, 0, 0],
                ],
                decorations: [],
                description: "높은 곳과 낮은 곳이 분리된 절벽"
            ),
        ]
    }
    
    // MARK: - Island Templates
    private static func createIslandTemplates() -> [MapTemplate] {
        [
            // 5x5 중앙 섬
            MapTemplate(
                id: "island-center-5x5",
                name: "외딴 섬",
                category: .island,
                difficulty: 2,
                width: 5, depth: 5,
                tiles: [
                    [0, 0, 0, 0, 0],
                    [0, 1, 1, 1, 0],
                    [0, 1, 1, 1, 0],
                    [0, 1, 1, 1, 0],
                    [0, 0, 0, 0, 0],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 5), count: 5),
                decorations: [],
                description: "물에 둘러싸인 작은 섬"
            ),
            
            // 7x7 두 섬
            MapTemplate(
                id: "island-twin-7x7",
                name: "쌍둥이 섬",
                category: .island,
                difficulty: 3,
                width: 7, depth: 7,
                tiles: [
                    [0, 0, 0, 0, 0, 0, 0],
                    [0, 1, 1, 0, 1, 1, 0],
                    [0, 1, 1, 1, 1, 1, 0],
                    [0, 0, 0, 1, 0, 0, 0],
                    [0, 1, 1, 1, 1, 1, 0],
                    [0, 1, 1, 0, 1, 1, 0],
                    [0, 0, 0, 0, 0, 0, 0],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 7), count: 7),
                decorations: [],
                description: "다리로 연결된 두 섬"
            ),
            
            // 6x6 섬 체인
            MapTemplate(
                id: "island-chain-6x6",
                name: "섬 사슬",
                category: .island,
                difficulty: 4,
                width: 6, depth: 6,
                tiles: [
                    [1, 1, 0, 0, 0, 0],
                    [1, 1, 1, 0, 0, 0],
                    [0, 0, 1, 1, 0, 0],
                    [0, 0, 0, 1, 1, 0],
                    [0, 0, 0, 1, 1, 1],
                    [0, 0, 0, 0, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 6), count: 6),
                decorations: [],
                description: "대각선으로 연결된 섬 체인"
            ),
            
            // 7x7 중앙 호수
            MapTemplate(
                id: "island-lake-7x7",
                name: "호수 둘레",
                category: .island,
                difficulty: 3,
                width: 7, depth: 7,
                tiles: [
                    [1, 1, 1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1, 1, 1],
                    [1, 1, 0, 0, 0, 1, 1],
                    [1, 1, 0, 0, 0, 1, 1],
                    [1, 1, 0, 0, 0, 1, 1],
                    [1, 1, 1, 1, 1, 1, 1],
                    [1, 1, 1, 1, 1, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 7), count: 7),
                decorations: [],
                description: "중앙에 호수가 있는 섬"
            ),
            
            // 8x5 다도해
            MapTemplate(
                id: "island-archipelago-8x5",
                name: "다도해",
                category: .island,
                difficulty: 4,
                width: 8, depth: 5,
                tiles: [
                    [1, 1, 0, 0, 1, 0, 0, 1],
                    [1, 1, 1, 0, 1, 1, 0, 1],
                    [0, 1, 1, 1, 0, 1, 1, 0],
                    [0, 0, 1, 1, 0, 1, 1, 1],
                    [0, 0, 0, 1, 0, 0, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 8), count: 5),
                decorations: [],
                description: "여러 작은 섬으로 이루어진 다도해"
            ),
        ]
    }
    
    // MARK: - Maze Templates
    private static func createMazeTemplates() -> [MapTemplate] {
        [
            // 5x5 간단 미로
            MapTemplate(
                id: "maze-simple-5x5",
                name: "입문 미로",
                category: .maze,
                difficulty: 3,
                width: 5, depth: 5,
                tiles: [
                    [1, 1, 1, 1, 1],
                    [0, 0, 0, 0, 1],
                    [1, 1, 1, 0, 1],
                    [1, 0, 0, 0, 1],
                    [1, 1, 1, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 5), count: 5),
                decorations: [],
                description: "미로 입문용 간단한 구조"
            ),
            
            // 7x7 복잡 미로
            MapTemplate(
                id: "maze-complex-7x7",
                name: "복잡한 미로",
                category: .maze,
                difficulty: 5,
                width: 7, depth: 7,
                tiles: [
                    [1, 0, 1, 1, 1, 0, 1],
                    [1, 0, 1, 0, 1, 0, 1],
                    [1, 1, 1, 0, 1, 1, 1],
                    [0, 0, 0, 0, 0, 0, 1],
                    [1, 1, 1, 1, 1, 0, 1],
                    [1, 0, 0, 0, 1, 0, 1],
                    [1, 1, 1, 1, 1, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 7), count: 7),
                decorations: [],
                description: "길찾기 알고리즘이 필요한 복잡한 미로"
            ),
            
            // 6x6 나선 미로
            MapTemplate(
                id: "maze-spiral-6x6",
                name: "나선 미로",
                category: .maze,
                difficulty: 4,
                width: 6, depth: 6,
                tiles: [
                    [1, 1, 1, 1, 1, 1],
                    [0, 0, 0, 0, 0, 1],
                    [1, 1, 1, 1, 0, 1],
                    [1, 0, 0, 1, 0, 1],
                    [1, 0, 1, 1, 0, 1],
                    [1, 1, 1, 0, 0, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 6), count: 6),
                decorations: [],
                description: "안쪽으로 말려드는 나선형"
            ),
            
            // 8x8 고급 미로
            MapTemplate(
                id: "maze-advanced-8x8",
                name: "미궁",
                category: .maze,
                difficulty: 5,
                width: 8, depth: 8,
                tiles: [
                    [1, 1, 1, 1, 1, 1, 1, 1],
                    [1, 0, 0, 0, 1, 0, 0, 1],
                    [1, 1, 1, 0, 1, 0, 1, 1],
                    [0, 0, 1, 0, 0, 0, 1, 0],
                    [1, 0, 1, 1, 1, 1, 1, 0],
                    [1, 0, 0, 0, 0, 0, 1, 1],
                    [1, 1, 1, 1, 1, 0, 0, 1],
                    [1, 1, 1, 1, 1, 1, 1, 1],
                ],
                heights: Array(repeating: Array(repeating: 0, count: 8), count: 8),
                decorations: [],
                description: "출구를 찾기 어려운 고급 미궁"
            ),
        ]
    }
}

// MARK: - Preview
#Preview {
    let templates = MapTemplateLibrary.shared.templates
    List(templates) { template in
        HStack {
            Image(systemName: template.category.icon)
                .foregroundColor(template.category.color)
            VStack(alignment: .leading) {
                Text(template.name)
                    .font(.headline)
                Text("\(template.size) • \(template.category.rawValue)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}
