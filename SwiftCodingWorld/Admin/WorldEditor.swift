import SwiftUI
import SceneKit

// MARK: - Editable World
struct EditableWorld: Codable, Identifiable {
    let id: String
    var name: String
    var width: Int
    var height: Int
    var tiles: [[EditableTile]]
    var objects: [PlacedObject]
    var npcs: [PlacedNPC]
    var playerStart: GridPosition
    var createdAt: Date
    var modifiedAt: Date
    
    init(name: String, width: Int = 7, height: Int = 7) {
        self.id = UUID().uuidString
        self.name = name
        self.width = width
        self.height = height
        self.tiles = Array(repeating: Array(repeating: EditableTile(type: .grass), count: width), count: height)
        self.objects = []
        self.npcs = []
        self.playerStart = GridPosition(x: width / 2, y: height / 2)
        self.createdAt = Date()
        self.modifiedAt = Date()
    }
}

struct EditableTile: Codable {
    var type: TileType
    var elevation: Int = 0
    
    enum TileType: String, Codable, CaseIterable {
        case grass = "잔디"
        case dirt = "흙"
        case stone = "돌"
        case water = "물"
        case sand = "모래"
        case bridge = "다리"
        
        var color: Color {
            switch self {
            case .grass: return .green
            case .dirt: return .brown
            case .stone: return .gray
            case .water: return .blue
            case .sand: return .yellow
            case .bridge: return .orange
            }
        }
        
        var emoji: String {
            switch self {
            case .grass: return "🌿"
            case .dirt: return "🟤"
            case .stone: return "🪨"
            case .water: return "🌊"
            case .sand: return "🏖️"
            case .bridge: return "🌉"
            }
        }
        
        var isWalkable: Bool {
            switch self {
            case .water: return false
            default: return true
            }
        }
    }
}

struct PlacedObject: Codable, Identifiable {
    let id: String
    var type: ObjectType
    var position: GridPosition
    
    enum ObjectType: String, Codable, CaseIterable {
        case gem = "보석"
        case switch_ = "스위치"
        case tree = "나무"
        case rock = "바위"
        case flower = "꽃"
        case chest = "상자"
        
        var emoji: String {
            switch self {
            case .gem: return "💎"
            case .switch_: return "🔲"
            case .tree: return "🌲"
            case .rock: return "🪨"
            case .flower: return "🌸"
            case .chest: return "📦"
            }
        }
    }
    
    init(type: ObjectType, position: GridPosition) {
        self.id = UUID().uuidString
        self.type = type
        self.position = position
    }
}

struct PlacedNPC: Codable, Identifiable {
    let id: String
    var npcId: String  // Reference to NPC definition
    var position: GridPosition
    
    init(npcId: String, position: GridPosition) {
        self.id = UUID().uuidString
        self.npcId = npcId
        self.position = position
    }
}

struct GridPosition: Codable, Hashable {
    var x: Int
    var y: Int
}

// MARK: - World Editor View
struct WorldEditorView: View {
    @State private var world: EditableWorld
    @State private var selectedTool: EditorTool = .tile
    @State private var selectedTileType: EditableTile.TileType = .grass
    @State private var selectedObjectType: PlacedObject.ObjectType = .gem
    @State private var showSaveDialog = false
    @State private var showLoadDialog = false
    @State private var showTestPlay = false
    
    let onSave: (EditableWorld) -> Void
    let onClose: () -> Void
    
    init(world: EditableWorld? = nil, onSave: @escaping (EditableWorld) -> Void, onClose: @escaping () -> Void) {
        _world = State(initialValue: world ?? EditableWorld(name: "새 월드"))
        self.onSave = onSave
        self.onClose = onClose
    }
    
    enum EditorTool: String, CaseIterable {
        case tile = "타일"
        case object = "오브젝트"
        case npc = "NPC"
        case erase = "지우기"
        case player = "시작점"
    }
    
    var body: some View {
        HSplitView {
            // Left - Tool Palette
            toolPalette
                .frame(minWidth: 200, maxWidth: 250)
            
            // Center - Grid Editor
            gridEditor
            
            // Right - Preview (optional)
            if showTestPlay {
                // 3D Preview would go here
                Color.gray
                    .frame(minWidth: 300)
            }
        }
    }
    
    // MARK: - Tool Palette
    var toolPalette: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                TextField("월드 이름", text: $world.name)
                    .textFieldStyle(.roundedBorder)
                
                Button(action: onClose) {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.borderless)
            }
            .padding()
            .background(Color.appSurface)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Tool Selection
                    VStack(alignment: .leading, spacing: 8) {
                        Text("도구")
                            .font(.headline)
                            .foregroundColor(.appTextPrimary)
                        
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 8) {
                            ForEach(EditorTool.allCases, id: \.self) { tool in
                                ToolButton(
                                    title: tool.rawValue,
                                    icon: toolIcon(for: tool),
                                    isSelected: selectedTool == tool,
                                    action: { selectedTool = tool }
                                )
                            }
                        }
                    }
                    
                    Divider()
                    
                    // Tool Options
                    switch selectedTool {
                    case .tile:
                        tileOptions
                    case .object:
                        objectOptions
                    case .npc:
                        npcOptions
                    case .erase:
                        eraseOptions
                    case .player:
                        playerOptions
                    }
                    
                    Divider()
                    
                    // World Info
                    worldInfo
                }
                .padding()
            }
            
            Divider()
            
            // Bottom Actions
            HStack {
                Button(action: { showTestPlay.toggle() }) {
                    Label("테스트", systemImage: "play.fill")
                }
                .buttonStyle(.bordered)
                
                Spacer()
                
                Button(action: { onSave(world) }) {
                    Label("저장", systemImage: "square.and.arrow.down")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .background(Color.appBackground)
    }
    
    // MARK: - Grid Editor
    var gridEditor: some View {
        ScrollView([.horizontal, .vertical]) {
            VStack(spacing: 1) {
                ForEach(0..<world.height, id: \.self) { y in
                    HStack(spacing: 1) {
                        ForEach(0..<world.width, id: \.self) { x in
                            gridCell(x: x, y: y)
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color.appSurface)
    }
    
    func gridCell(x: Int, y: Int) -> some View {
        let tile = world.tiles[y][x]
        let object = world.objects.first { $0.position.x == x && $0.position.y == y }
        let npc = world.npcs.first { $0.position.x == x && $0.position.y == y }
        let isPlayerStart = world.playerStart.x == x && world.playerStart.y == y
        
        return ZStack {
            // Tile background
            Rectangle()
                .fill(tile.type.color.opacity(0.6))
            
            // Content
            VStack(spacing: 2) {
                if isPlayerStart {
                    Text("🧑‍💻")
                        .font(.title2)
                } else if let npc = npc {
                    Text(getNPCEmoji(npc.npcId))
                        .font(.title2)
                } else if let object = object {
                    Text(object.type.emoji)
                        .font(.title2)
                } else {
                    Text(tile.type.emoji)
                        .font(.caption)
                        .opacity(0.5)
                }
            }
        }
        .frame(width: 50, height: 50)
        .border(Color.white.opacity(0.3), width: 1)
        .onTapGesture {
            handleTap(x: x, y: y)
        }
    }
    
    // MARK: - Tool Options
    var tileOptions: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("타일 종류")
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], spacing: 8) {
                ForEach(EditableTile.TileType.allCases, id: \.self) { type in
                    Button(action: { selectedTileType = type }) {
                        VStack(spacing: 4) {
                            Text(type.emoji)
                                .font(.title2)
                            Text(type.rawValue)
                                .font(.caption2)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(8)
                        .background(selectedTileType == type ? Color.appAccent.opacity(0.3) : Color.clear)
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(selectedTileType == type ? Color.appAccent : Color.clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    var objectOptions: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("오브젝트 종류")
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], spacing: 8) {
                ForEach(PlacedObject.ObjectType.allCases, id: \.self) { type in
                    Button(action: { selectedObjectType = type }) {
                        VStack(spacing: 4) {
                            Text(type.emoji)
                                .font(.title2)
                            Text(type.rawValue)
                                .font(.caption2)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(8)
                        .background(selectedObjectType == type ? Color.appAccent.opacity(0.3) : Color.clear)
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(selectedObjectType == type ? Color.appAccent : Color.clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    var npcOptions: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("NPC")
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)
            
            ForEach(SampleStory.npcs) { npc in
                HStack {
                    Text(npc.emoji)
                    Text(npc.name)
                        .font(.caption)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.appSurface)
                .cornerRadius(8)
            }
        }
    }
    
    var eraseOptions: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("지우기")
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)

            Text("타일을 클릭하면 오브젝트/NPC가 삭제됩니다")
                .font(.caption)
                .foregroundColor(.appTextSecondary)
        }
    }
    
    var playerOptions: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("시작 위치")
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)

            Text("타일을 클릭해서 플레이어 시작 위치를 설정하세요")
                .font(.caption)
                .foregroundColor(.appTextSecondary)
            
            HStack {
                Text("현재: (\(world.playerStart.x), \(world.playerStart.y))")
                    .font(.caption.monospacedDigit())
            }
        }
    }
    
    var worldInfo: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("월드 정보")
                .font(.subheadline.bold())
                .foregroundColor(.appTextPrimary)
            
            HStack {
                Text("크기:")
                Spacer()
                Text("\(world.width) × \(world.height)")
                    .font(.caption.monospacedDigit())
            }
            
            HStack {
                Text("오브젝트:")
                Spacer()
                Text("\(world.objects.count)개")
                    .font(.caption.monospacedDigit())
            }
            
            HStack {
                Text("NPC:")
                Spacer()
                Text("\(world.npcs.count)명")
                    .font(.caption.monospacedDigit())
            }
            
            // Resize buttons
            HStack {
                Button("-") { resizeWorld(widthDelta: -1, heightDelta: 0) }
                    .disabled(world.width <= 3)
                Text("\(world.width)")
                Button("+") { resizeWorld(widthDelta: 1, heightDelta: 0) }
                    .disabled(world.width >= 15)
                
                Text("×")
                
                Button("-") { resizeWorld(widthDelta: 0, heightDelta: -1) }
                    .disabled(world.height <= 3)
                Text("\(world.height)")
                Button("+") { resizeWorld(widthDelta: 0, heightDelta: 1) }
                    .disabled(world.height >= 15)
            }
            .font(.caption)
        }
    }
    
    // MARK: - Helper Functions
    private func toolIcon(for tool: EditorTool) -> String {
        switch tool {
        case .tile: return "square.grid.3x3"
        case .object: return "cube"
        case .npc: return "person.fill"
        case .erase: return "trash"
        case .player: return "figure.walk"
        }
    }
    
    private func getNPCEmoji(_ npcId: String) -> String {
        SampleStory.npcs.first { $0.id == npcId }?.emoji ?? "👤"
    }
    
    private func handleTap(x: Int, y: Int) {
        switch selectedTool {
        case .tile:
            world.tiles[y][x].type = selectedTileType
            
        case .object:
            // Remove existing object at position
            world.objects.removeAll { $0.position.x == x && $0.position.y == y }
            // Add new object
            world.objects.append(PlacedObject(type: selectedObjectType, position: GridPosition(x: x, y: y)))
            
        case .npc:
            // For simplicity, cycle through NPCs
            world.npcs.removeAll { $0.position.x == x && $0.position.y == y }
            if let npc = SampleStory.npcs.first {
                world.npcs.append(PlacedNPC(npcId: npc.id, position: GridPosition(x: x, y: y)))
            }
            
        case .erase:
            world.objects.removeAll { $0.position.x == x && $0.position.y == y }
            world.npcs.removeAll { $0.position.x == x && $0.position.y == y }
            
        case .player:
            world.playerStart = GridPosition(x: x, y: y)
        }
        
        world.modifiedAt = Date()
    }
    
    private func resizeWorld(widthDelta: Int, heightDelta: Int) {
        let newWidth = world.width + widthDelta
        let newHeight = world.height + heightDelta
        
        guard newWidth >= 3, newWidth <= 15, newHeight >= 3, newHeight <= 15 else { return }
        
        // Resize tiles array
        var newTiles: [[EditableTile]] = []
        for y in 0..<newHeight {
            var row: [EditableTile] = []
            for x in 0..<newWidth {
                if y < world.height && x < world.width {
                    row.append(world.tiles[y][x])
                } else {
                    row.append(EditableTile(type: .grass))
                }
            }
            newTiles.append(row)
        }
        
        world.width = newWidth
        world.height = newHeight
        world.tiles = newTiles
        
        // Remove objects outside new bounds
        world.objects.removeAll { $0.position.x >= newWidth || $0.position.y >= newHeight }
        world.npcs.removeAll { $0.position.x >= newWidth || $0.position.y >= newHeight }
        
        // Adjust player start if needed
        if world.playerStart.x >= newWidth {
            world.playerStart.x = newWidth - 1
        }
        if world.playerStart.y >= newHeight {
            world.playerStart.y = newHeight - 1
        }
    }
}

// MARK: - Tool Button
struct ToolButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .font(.caption2)
            }
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(isSelected ? Color.appAccent : Color.appSurface)
            .foregroundColor(isSelected ? .white : .appTextPrimary)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - World Storage
class WorldStorage: ObservableObject {
    @Published var savedWorlds: [EditableWorld] = []
    
    private let saveKey = "savedWorlds"
    
    init() {
        load()
    }
    
    func save(_ world: EditableWorld) {
        if let index = savedWorlds.firstIndex(where: { $0.id == world.id }) {
            savedWorlds[index] = world
        } else {
            savedWorlds.append(world)
        }
        persist()
    }
    
    func delete(_ world: EditableWorld) {
        savedWorlds.removeAll { $0.id == world.id }
        persist()
    }
    
    private func persist() {
        if let data = try? JSONEncoder().encode(savedWorlds) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }
    
    private func load() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let worlds = try? JSONDecoder().decode([EditableWorld].self, from: data) {
            savedWorlds = worlds
        }
    }
}

#Preview {
    WorldEditorView(onSave: { _ in }, onClose: {})
        .frame(width: 900, height: 600)
}
