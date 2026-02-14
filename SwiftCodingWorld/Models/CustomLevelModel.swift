import Foundation

// MARK: - Codable Point (replaces (Int, Int) tuples)
struct CodablePoint: Codable, Equatable {
    let x: Int
    let z: Int

    init(_ x: Int, _ z: Int) {
        self.x = x
        self.z = z
    }
}

// MARK: - Codable Level Definition
struct CodableLevelDefinition: Codable, Identifiable {
    var id: String
    var title: String
    var subtitle: String
    var goal: String
    var description: String
    var width: Int
    var depth: Int
    var tiles: [[TileType]]
    var heights: [[Int]]
    var startX: Int
    var startZ: Int
    var startDirection: Direction
    var gems: [CodablePoint]
    var switches: [CodablePoint]
    var hints: [String]
    var createdAt: Date
    var updatedAt: Date

    init(
        id: String = UUID().uuidString,
        title: String = "새 문제",
        subtitle: String = "",
        goal: String = "모든 보석을 수집하세요.",
        description: String = "",
        width: Int = 5,
        depth: Int = 5,
        tiles: [[TileType]]? = nil,
        heights: [[Int]]? = nil,
        startX: Int = 1,
        startZ: Int = 3,
        startDirection: Direction = .north,
        gems: [CodablePoint] = [],
        switches: [CodablePoint] = [],
        hints: [String] = []
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.goal = goal
        self.description = description
        self.width = width
        self.depth = depth
        self.tiles = tiles ?? Array(repeating: Array(repeating: TileType.empty, count: width), count: depth)
        self.heights = heights ?? Array(repeating: Array(repeating: 0, count: width), count: depth)
        self.startX = startX
        self.startZ = startZ
        self.startDirection = startDirection
        self.gems = gems
        self.switches = switches
        self.hints = hints
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    func toLevelDefinition() -> LevelDefinition {
        LevelDefinition(
            title: title,
            subtitle: subtitle,
            goal: goal,
            description: description,
            width: width,
            depth: depth,
            tiles: tiles,
            heights: heights,
            startX: startX,
            startZ: startZ,
            startDirection: startDirection,
            gems: gems.map { ($0.x, $0.z) },
            switches: switches.map { ($0.x, $0.z) },
            hints: hints
        )
    }
}

// MARK: - Custom Level Store
class CustomLevelStore: ObservableObject {
    @Published var levels: [CodableLevelDefinition] = []

    private let saveDirectory: URL

    init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        saveDirectory = appSupport.appendingPathComponent("SwiftCodingWorld/CustomLevels", isDirectory: true)

        try? FileManager.default.createDirectory(at: saveDirectory, withIntermediateDirectories: true)
        loadAll()
    }

    // MARK: - CRUD

    func save(_ level: CodableLevelDefinition) {
        var updated = level
        updated.updatedAt = Date()

        if let index = levels.firstIndex(where: { $0.id == updated.id }) {
            levels[index] = updated
        } else {
            levels.append(updated)
        }

        let fileURL = saveDirectory.appendingPathComponent("\(updated.id).json")
        if let data = try? JSONEncoder().encode(updated) {
            try? data.write(to: fileURL)
        }
    }

    func delete(_ level: CodableLevelDefinition) {
        levels.removeAll { $0.id == level.id }
        let fileURL = saveDirectory.appendingPathComponent("\(level.id).json")
        try? FileManager.default.removeItem(at: fileURL)
    }

    func loadAll() {
        guard let files = try? FileManager.default.contentsOfDirectory(at: saveDirectory, includingPropertiesForKeys: nil)
            .filter({ $0.pathExtension == "json" }) else { return }

        levels = files.compactMap { url in
            guard let data = try? Data(contentsOf: url) else { return nil }
            return try? JSONDecoder().decode(CodableLevelDefinition.self, from: data)
        }
        .sorted { $0.createdAt < $1.createdAt }
    }

    // MARK: - Stage Conversion

    func toStages() -> [Stage] {
        levels.enumerated().map { index, level in
            Stage(
                id: "custom-\(level.id)",
                number: index + 1,
                title: level.title,
                subtitle: level.subtitle.isEmpty ? "내 문제 \(index + 1)" : level.subtitle,
                goal: level.goal,
                description: level.description,
                hints: level.hints,
                isCompleted: false,
                isLocked: false
            )
        }
    }

    func levelDefinition(for stage: Stage) -> LevelDefinition? {
        let levelId = stage.id.replacingOccurrences(of: "custom-", with: "")
        return levels.first(where: { $0.id == levelId })?.toLevelDefinition()
    }

    func codableLevel(for stage: Stage) -> CodableLevelDefinition? {
        let levelId = stage.id.replacingOccurrences(of: "custom-", with: "")
        return levels.first(where: { $0.id == levelId })
    }
}
