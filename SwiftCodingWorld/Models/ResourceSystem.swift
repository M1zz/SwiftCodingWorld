import Foundation
import SwiftUI

// MARK: - Resource Types
enum ResourceType: String, Codable, CaseIterable {
    case wood = "나무"
    case stone = "돌"
    case iron = "철"
    case plank = "판자"
    case brick = "벽돌"
    case gear = "톱니바퀴"
    
    var icon: String {
        switch self {
        case .wood: return "leaf.fill"
        case .stone: return "mountain.2.fill"
        case .iron: return "bolt.fill"
        case .plank: return "rectangle.split.3x1"
        case .brick: return "square.grid.2x2.fill"
        case .gear: return "gearshape.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .wood: return .brown
        case .stone: return .gray
        case .iron: return .orange
        case .plank: return Color(red: 0.6, green: 0.4, blue: 0.2)
        case .brick: return Color(red: 0.7, green: 0.3, blue: 0.2)
        case .gear: return .cyan
        }
    }
}

// MARK: - Crafting Recipe
struct Recipe: Identifiable {
    let id: String
    let name: String
    let inputs: [ResourceType: Int]  // 필요 재료
    let output: ResourceType
    let outputAmount: Int
    let description: String
    
    static let planks = Recipe(
        id: "planks",
        name: "판자 만들기",
        inputs: [.wood: 1],
        output: .plank,
        outputAmount: 2,
        description: "나무 1개 → 판자 2개"
    )
    
    static let bricks = Recipe(
        id: "bricks",
        name: "벽돌 만들기",
        inputs: [.stone: 2],
        output: .brick,
        outputAmount: 3,
        description: "돌 2개 → 벽돌 3개"
    )
    
    static let gear = Recipe(
        id: "gear",
        name: "톱니바퀴 만들기",
        inputs: [.iron: 1, .stone: 1],
        output: .gear,
        outputAmount: 1,
        description: "철 1개 + 돌 1개 → 톱니바퀴 1개"
    )
    
    static let all: [Recipe] = [.planks, .bricks, .gear]
}

// MARK: - Structure Types (건축물)
enum StructureType: String, Codable, CaseIterable {
    case bridge = "다리"
    case house = "집"
    case windmill = "풍차"
    case well = "우물"
    case fence = "울타리"
    case tower = "망루"
    
    var icon: String {
        switch self {
        case .bridge: return "arrow.left.arrow.right"
        case .house: return "house.fill"
        case .windmill: return "wind"
        case .well: return "drop.fill"
        case .fence: return "rectangle.split.3x1.fill"
        case .tower: return "building.2.fill"
        }
    }
    
    var requiredResources: [ResourceType: Int] {
        switch self {
        case .bridge: return [.plank: 10]
        case .house: return [.plank: 8, .brick: 6]
        case .windmill: return [.plank: 6, .gear: 2]
        case .well: return [.stone: 8]
        case .fence: return [.plank: 3]
        case .tower: return [.brick: 12, .plank: 4]
        }
    }
    
    var description: String {
        switch self {
        case .bridge: return "다른 섬으로 건너갈 수 있는 다리"
        case .house: return "마을 주민이 살 수 있는 집"
        case .windmill: return "곡식을 가공하는 풍차"
        case .well: return "물을 얻을 수 있는 우물"
        case .fence: return "영역을 구분하는 울타리"
        case .tower: return "멀리 볼 수 있는 망루"
        }
    }
}

// MARK: - World Object (맵에 있는 자원)
struct WorldObject: Identifiable {
    let id: String
    let type: WorldObjectType
    var x: Int
    var z: Int
    var health: Int  // 벌목/채굴 진행도
    var isHarvested: Bool = false
    
    enum WorldObjectType: String, Codable {
        case tree       // 나무 (chopTree)
        case rock       // 바위 (mineStone)
        case oreDeposit // 철광석 (mineIron)
        case bush       // 덤불 (clear)
        case rubble     // 잔해 (clear)
    }
    
    var resourceYield: (type: ResourceType, amount: Int) {
        switch type {
        case .tree: return (.wood, 2)
        case .rock: return (.stone, 2)
        case .oreDeposit: return (.iron, 1)
        case .bush, .rubble: return (.wood, 0)  // 정리만
        }
    }
    
    var requiredHits: Int {
        switch type {
        case .tree: return 3
        case .rock: return 4
        case .oreDeposit: return 5
        case .bush: return 1
        case .rubble: return 2
        }
    }
}

// MARK: - Build Site (건설 예정 지점)
struct BuildSite: Identifiable {
    let id: String
    let structureType: StructureType
    var x: Int
    var z: Int
    var progress: Int = 0  // 건설 진행도 (0-100)
    var isComplete: Bool { progress >= 100 }
    
    var progressPerBuild: Int {
        switch structureType {
        case .fence: return 50   // 2번
        case .well: return 25    // 4번
        case .bridge, .house: return 20  // 5번
        case .windmill, .tower: return 10  // 10번
        }
    }
}

// MARK: - Inventory
class Inventory: ObservableObject {
    @Published var resources: [ResourceType: Int] = [:]
    
    func add(_ type: ResourceType, amount: Int = 1) {
        resources[type, default: 0] += amount
    }
    
    func remove(_ type: ResourceType, amount: Int = 1) -> Bool {
        guard (resources[type] ?? 0) >= amount else { return false }
        resources[type, default: 0] -= amount
        return true
    }
    
    func has(_ type: ResourceType, amount: Int = 1) -> Bool {
        (resources[type] ?? 0) >= amount
    }
    
    func hasAll(_ requirements: [ResourceType: Int]) -> Bool {
        requirements.allSatisfy { has($0.key, amount: $0.value) }
    }
    
    func removeAll(_ requirements: [ResourceType: Int]) -> Bool {
        guard hasAll(requirements) else { return false }
        for (type, amount) in requirements {
            _ = remove(type, amount: amount)
        }
        return true
    }
    
    func count(_ type: ResourceType) -> Int {
        resources[type] ?? 0
    }
    
    func totalItems() -> Int {
        resources.values.reduce(0, +)
    }
}

// MARK: - Mission Types
enum MissionType {
    case collect(resource: ResourceType, amount: Int)
    case craft(recipe: Recipe, times: Int)
    case build(structure: StructureType)
    case clear(objectType: WorldObject.WorldObjectType, count: Int)
    case reach(x: Int, z: Int)  // 특정 위치 도달
}

struct Mission: Identifiable {
    let id: String
    let title: String
    let description: String
    let type: MissionType
    let reward: String
    var isComplete: Bool = false
    
    func checkCompletion(inventory: Inventory, structures: [BuildSite], playerPos: (x: Int, z: Int)) -> Bool {
        switch type {
        case .collect(let resource, let amount):
            return inventory.count(resource) >= amount
        case .build(let structure):
            return structures.contains { $0.structureType == structure && $0.isComplete }
        case .reach(let x, let z):
            return playerPos.x == x && playerPos.z == z
        default:
            return false
        }
    }
}

// MARK: - Resource World Model Extension
extension WorldModel {
    // 이 확장은 나중에 WorldModel에 통합
}

// MARK: - Inventory View
struct InventoryView: View {
    @ObservedObject var inventory: Inventory
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("인벤토리", systemImage: "bag.fill")
                    .font(.system(size: 13, weight: .bold))
                
                Spacer()
                
                Text("\(inventory.totalItems())개")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            
            Divider()
            
            if inventory.resources.isEmpty {
                Text("비어있음")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 8) {
                    ForEach(ResourceType.allCases, id: \.self) { type in
                        if let count = inventory.resources[type], count > 0 {
                            ResourceBadge(type: type, count: count)
                        }
                    }
                }
            }
        }
        .padding(12)
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(10)
    }
}

struct ResourceBadge: View {
    let type: ResourceType
    let count: Int
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: type.icon)
                .font(.system(size: 16))
                .foregroundColor(type.color)
            
            Text("\(count)")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
        }
        .frame(width: 50, height: 50)
        .background(type.color.opacity(0.15))
        .cornerRadius(8)
    }
}

// MARK: - Build Progress View
struct BuildProgressView: View {
    let site: BuildSite
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: site.structureType.icon)
                    .foregroundColor(.orange)
                
                Text(site.structureType.rawValue)
                    .font(.system(size: 13, weight: .medium))
                
                Spacer()
                
                Text("\(site.progress)%")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(site.isComplete ? .green : .secondary)
            }
            
            ProgressView(value: Double(site.progress), total: 100)
                .tint(site.isComplete ? .green : .orange)
        }
        .padding(10)
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }
}

// MARK: - Mission Card View
struct MissionCardView: View {
    let mission: Mission
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: mission.isComplete ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 20))
                .foregroundColor(mission.isComplete ? .green : .secondary)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(mission.title)
                    .font(.system(size: 14, weight: .medium))
                    .strikethrough(mission.isComplete)
                
                Text(mission.description)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if !mission.isComplete {
                Text(mission.reward)
                    .font(.system(size: 11))
                    .foregroundColor(.orange)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.15))
                    .cornerRadius(6)
            }
        }
        .padding(12)
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(10)
        .opacity(mission.isComplete ? 0.6 : 1.0)
    }
}
