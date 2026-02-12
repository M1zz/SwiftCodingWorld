import SwiftUI
import Combine

// MARK: - Editor Tool
enum EditorTool: String, CaseIterable {
    case ground = "땅"
    case erase = "비우기"
    case wall = "벽"
    case stair = "계단"
    case gem = "보석"
    case switchTile = "스위치"
    case character = "캐릭터"
    case heightUp = "높이+"
    case heightDown = "높이-"

    var label: String { rawValue }

    var iconName: String {
        switch self {
        case .ground: return "square.fill"
        case .erase: return "eraser.fill"
        case .wall: return "brick.fill"
        case .stair: return "stairs"
        case .gem: return "diamond.fill"
        case .switchTile: return "switch.2"
        case .character: return "figure.stand"
        case .heightUp: return "arrow.up.square"
        case .heightDown: return "arrow.down.square"
        }
    }
}

// MARK: - Level Editor ViewModel
class LevelEditorViewModel: ObservableObject {
    // Metadata
    @Published var title: String = "새 문제"
    @Published var subtitle: String = ""
    @Published var goal: String = "모든 보석을 수집하세요."
    @Published var levelDescription: String = ""
    @Published var hints: [String] = []

    // Grid
    @Published var width: Int = 5
    @Published var depth: Int = 5
    @Published var gridSizeOption: Int = 5
    @Published var tiles: [[TileType]] = Array(repeating: Array(repeating: .empty, count: 5), count: 5)
    @Published var heights: [[Int]] = Array(repeating: Array(repeating: 0, count: 5), count: 5)

    // Objects
    @Published var gems: [CodablePoint] = []
    @Published var switches: [CodablePoint] = []
    @Published var startX: Int = 1
    @Published var startZ: Int = 3
    @Published var startDirection: Direction = .north

    // Tool
    @Published var selectedTool: EditorTool = .ground

    // Editing existing level
    var editingLevelId: String?

    // Preview debounce
    private let previewSubject = PassthroughSubject<Void, Never>()
    private var cancellables = Set<AnyCancellable>()
    var previewUpdatePublisher: AnyPublisher<Void, Never> {
        previewSubject
            .debounce(for: .milliseconds(200), scheduler: RunLoop.main)
            .eraseToAnyPublisher()
    }

    init() {
        setupObservers()
    }

    init(level: CodableLevelDefinition) {
        self.editingLevelId = level.id
        self.title = level.title
        self.subtitle = level.subtitle
        self.goal = level.goal
        self.levelDescription = level.description
        self.hints = level.hints
        self.width = level.width
        self.depth = level.depth
        self.gridSizeOption = level.width
        self.tiles = level.tiles
        self.heights = level.heights
        self.startX = level.startX
        self.startZ = level.startZ
        self.startDirection = level.startDirection
        self.gems = level.gems
        self.switches = level.switches
        setupObservers()
    }

    private func setupObservers() {
        // Observe any published property change -> trigger preview update
        objectWillChange
            .sink { [weak self] _ in
                self?.previewSubject.send()
            }
            .store(in: &cancellables)
    }

    // MARK: - Grid Resize
    func resizeGrid(to size: Int) {
        let oldWidth = width
        let oldDepth = depth
        width = size
        depth = size

        var newTiles = Array(repeating: Array(repeating: TileType.empty, count: size), count: size)
        var newHeights = Array(repeating: Array(repeating: 0, count: size), count: size)

        for z in 0..<min(oldDepth, size) {
            for x in 0..<min(oldWidth, size) {
                newTiles[z][x] = tiles[z][x]
                newHeights[z][x] = heights[z][x]
            }
        }

        tiles = newTiles
        heights = newHeights

        // Remove out-of-bounds objects
        gems.removeAll { $0.x >= size || $0.z >= size }
        switches.removeAll { $0.x >= size || $0.z >= size }
        if startX >= size || startZ >= size {
            startX = min(startX, size - 1)
            startZ = min(startZ, size - 1)
        }
    }

    // MARK: - Apply Tool
    func applyTool(at x: Int, z: Int) {
        switch selectedTool {
        case .ground:
            tiles[z][x] = .ground
        case .erase:
            tiles[z][x] = .empty
            heights[z][x] = 0
            gems.removeAll { $0.x == x && $0.z == z }
            switches.removeAll { $0.x == x && $0.z == z }
        case .wall:
            tiles[z][x] = .wall
        case .stair:
            tiles[z][x] = .stair
        case .gem:
            if tiles[z][x] == .empty { tiles[z][x] = .ground }
            if !gems.contains(where: { $0.x == x && $0.z == z }) {
                gems.append(CodablePoint(x, z))
            } else {
                gems.removeAll { $0.x == x && $0.z == z }
            }
        case .switchTile:
            if tiles[z][x] == .empty { tiles[z][x] = .ground }
            if !switches.contains(where: { $0.x == x && $0.z == z }) {
                switches.append(CodablePoint(x, z))
            } else {
                switches.removeAll { $0.x == x && $0.z == z }
            }
        case .character:
            if tiles[z][x] == .empty { tiles[z][x] = .ground }
            startX = x
            startZ = z
        case .heightUp:
            if tiles[z][x] != .empty {
                heights[z][x] = min(heights[z][x] + 1, 5)
            }
        case .heightDown:
            if tiles[z][x] != .empty {
                heights[z][x] = max(heights[z][x] - 1, 0)
            }
        }
    }

    // MARK: - Character Direction
    func rotateCharacterDirection() {
        startDirection = startDirection.right
    }

    // MARK: - Validation
    var validationErrors: [String] {
        var errors: [String] = []
        if title.trimmingCharacters(in: .whitespaces).isEmpty {
            errors.append("제목을 입력하세요.")
        }
        if gems.isEmpty && switches.isEmpty {
            errors.append("보석 또는 스위치를 하나 이상 배치하세요.")
        }
        if tiles[startZ][startX] == .empty {
            errors.append("캐릭터가 빈 타일 위에 있습니다.")
        }
        return errors
    }

    var isValid: Bool { validationErrors.isEmpty }

    // MARK: - Convert to CodableLevelDefinition
    func toCodableLevelDefinition() -> CodableLevelDefinition {
        CodableLevelDefinition(
            id: editingLevelId ?? UUID().uuidString,
            title: title,
            subtitle: subtitle,
            goal: goal,
            description: levelDescription,
            width: width,
            depth: depth,
            tiles: tiles,
            heights: heights,
            startX: startX,
            startZ: startZ,
            startDirection: startDirection,
            gems: gems,
            switches: switches,
            hints: hints.filter { !$0.isEmpty }
        )
    }

    func toLevelDefinition() -> LevelDefinition {
        toCodableLevelDefinition().toLevelDefinition()
    }
}

// MARK: - Level Editor View
struct LevelEditorView: View {
    @ObservedObject var store: CustomLevelStore
    @StateObject var viewModel: LevelEditorViewModel
    let onBack: () -> Void
    let onPlayTest: (LevelDefinition) -> Void

    @State private var showValidationAlert = false

    init(
        store: CustomLevelStore,
        editingLevel: CodableLevelDefinition? = nil,
        onBack: @escaping () -> Void,
        onPlayTest: @escaping (LevelDefinition) -> Void
    ) {
        self.store = store
        self.onBack = onBack
        self.onPlayTest = onPlayTest
        if let level = editingLevel {
            _viewModel = StateObject(wrappedValue: LevelEditorViewModel(level: level))
        } else {
            _viewModel = StateObject(wrappedValue: LevelEditorViewModel())
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header bar
            editorHeader

            Divider()

            // Main content
            HSplitView {
                // Left: metadata + tools + grid
                ScrollView {
                    VStack(spacing: 16) {
                        MetadataEditorView(viewModel: viewModel)
                        GridEditorToolbar(viewModel: viewModel)
                        GridEditorView(viewModel: viewModel)
                    }
                    .padding(16)
                }
                .frame(minWidth: 400, idealWidth: 500, maxWidth: 650)

                // Right: 3D preview
                LevelPreviewView(viewModel: viewModel)
                    .frame(minWidth: 400, idealWidth: 600)
            }
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .alert("유효성 검사 오류", isPresented: $showValidationAlert) {
            Button("확인", role: .cancel) {}
        } message: {
            Text(viewModel.validationErrors.joined(separator: "\n"))
        }
    }

    private var editorHeader: some View {
        HStack(spacing: 12) {
            Button(action: onBack) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                    Text("뒤로")
                        .font(.system(size: 13))
                }
            }
            .buttonStyle(.borderless)

            Divider()
                .frame(height: 20)

            Text("문제 에디터")
                .font(.system(size: 14, weight: .bold))

            Text(viewModel.title)
                .font(.system(size: 12))
                .foregroundColor(.secondary)

            Spacer()

            // Play test button
            Button(action: {
                if viewModel.isValid {
                    onPlayTest(viewModel.toLevelDefinition())
                } else {
                    showValidationAlert = true
                }
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "play.fill")
                    Text("테스트")
                        .font(.system(size: 13))
                }
            }
            .buttonStyle(.bordered)

            // Save button
            Button(action: saveLevel) {
                HStack(spacing: 4) {
                    Image(systemName: "square.and.arrow.down")
                    Text("저장")
                        .font(.system(size: 13))
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(nsColor: .controlBackgroundColor))
    }

    private func saveLevel() {
        if viewModel.isValid {
            store.save(viewModel.toCodableLevelDefinition())
            onBack()
        } else {
            showValidationAlert = true
        }
    }
}
