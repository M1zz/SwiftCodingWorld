import SwiftUI

// MARK: - Admin Map Selector View
struct AdminMapSelectorView: View {
    @State private var selectedCategory: MapCategory? = nil
    @State private var selectedTemplate: MapTemplate? = nil
    @State private var searchText: String = ""
    
    let onSelect: (MapTemplate) -> Void
    let onClose: () -> Void
    
    private let library = MapTemplateLibrary.shared
    
    var filteredTemplates: [MapTemplate] {
        var templates = library.templates
        
        if let category = selectedCategory {
            templates = templates.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            templates = templates.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return templates
    }
    
    var body: some View {
        HSplitView {
            // Left: Category + Template List
            VStack(spacing: 0) {
                // Header
                HStack {
                    Image(systemName: "map")
                    Text("맵 템플릿")
                        .font(.headline)
                    Spacer()
                    Text("\(library.templates.count)개")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(nsColor: .controlBackgroundColor))
                
                Divider()
                
                // Search
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("검색...", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding(8)
                .background(Color(nsColor: .textBackgroundColor))
                .cornerRadius(6)
                .padding(.horizontal)
                .padding(.vertical, 8)
                
                // Category Filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        CategoryChip(
                            title: "전체",
                            icon: "square.grid.3x3",
                            color: .gray,
                            isSelected: selectedCategory == nil
                        ) {
                            selectedCategory = nil
                        }
                        
                        ForEach(MapCategory.allCases.filter { $0 != .custom }, id: \.self) { category in
                            CategoryChip(
                                title: category.rawValue,
                                icon: category.icon,
                                color: category.color,
                                isSelected: selectedCategory == category
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 8)
                
                Divider()
                
                // Template List
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(filteredTemplates) { template in
                            TemplateRow(
                                template: template,
                                isSelected: selectedTemplate?.id == template.id
                            ) {
                                selectedTemplate = template
                            }
                        }
                    }
                    .padding()
                }
            }
            .frame(minWidth: 300, idealWidth: 350, maxWidth: 400)
            
            // Right: Preview
            VStack(spacing: 0) {
                if let template = selectedTemplate {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Image(systemName: template.category.icon)
                                    .foregroundColor(template.category.color)
                                Text(template.name)
                                    .font(.title2.bold())
                            }
                            Text(template.description)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color(nsColor: .controlBackgroundColor))
                    
                    Divider()
                    
                    // Grid Preview
                    MapGridPreview(template: template)
                        .padding()
                    
                    Divider()
                    
                    // Info & Actions
                    HStack {
                        // Stats
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 16) {
                                StatBadge(icon: "square.grid.3x3", label: "크기", value: template.size)
                                StatBadge(icon: "cube.fill", label: "타일", value: "\(template.totalTiles)칸")
                                StatBadge(icon: "star.fill", label: "난이도", value: "\(template.difficulty)/5")
                            }
                        }
                        
                        Spacer()
                        
                        // Actions
                        HStack(spacing: 12) {
                            Button("취소") {
                                onClose()
                            }
                            .buttonStyle(.bordered)
                            
                            Button("선택") {
                                onSelect(template)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    .padding()
                    .background(Color(nsColor: .controlBackgroundColor))
                } else {
                    // Empty State
                    VStack(spacing: 16) {
                        Image(systemName: "map")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary.opacity(0.5))
                        Text("템플릿을 선택하세요")
                            .font(.title3)
                            .foregroundColor(.secondary)
                        Text("왼쪽 목록에서 맵 템플릿을 선택하면\n미리보기가 표시됩니다")
                            .font(.subheadline)
                            .foregroundColor(.secondary.opacity(0.7))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(nsColor: .windowBackgroundColor))
                }
            }
        }
        .frame(minWidth: 800, minHeight: 500)
    }
}

// MARK: - Category Chip
struct CategoryChip: View {
    let title: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.caption.bold())
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isSelected ? color.opacity(0.2) : Color.gray.opacity(0.1))
            .foregroundColor(isSelected ? color : .secondary)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? color : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Template Row
struct TemplateRow: View {
    let template: MapTemplate
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Mini Grid Preview
                MiniGridView(template: template)
                    .frame(width: 48, height: 48)
                    .background(Color(nsColor: .textBackgroundColor))
                    .cornerRadius(6)
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(template.name)
                            .font(.system(size: 14, weight: .semibold))
                        Spacer()
                        Text(template.size)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack(spacing: 8) {
                        Label(template.category.rawValue, systemImage: template.category.icon)
                            .font(.caption)
                            .foregroundColor(template.category.color)
                        
                        Spacer()
                        
                        // Difficulty stars
                        HStack(spacing: 2) {
                            ForEach(0..<5) { i in
                                Image(systemName: i < template.difficulty ? "star.fill" : "star")
                                    .font(.system(size: 8))
                                    .foregroundColor(i < template.difficulty ? .yellow : .gray.opacity(0.3))
                            }
                        }
                    }
                }
            }
            .padding(10)
            .background(isSelected ? Color.accentColor.opacity(0.15) : Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Mini Grid View (for list)
struct MiniGridView: View {
    let template: MapTemplate
    
    var body: some View {
        GeometryReader { geometry in
            let cellSize = min(
                geometry.size.width / CGFloat(template.width),
                geometry.size.height / CGFloat(template.depth)
            )
            
            VStack(spacing: 0) {
                ForEach(0..<template.depth, id: \.self) { z in
                    HStack(spacing: 0) {
                        ForEach(0..<template.width, id: \.self) { x in
                            let isGround = template.tiles[z][x] == 1
                            let height = template.heights[z][x]
                            
                            Rectangle()
                                .fill(isGround ? groundColor(height: height) : Color.blue.opacity(0.3))
                                .frame(width: cellSize, height: cellSize)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private func groundColor(height: Int) -> Color {
        let base = Color(red: 0.35, green: 0.55, blue: 0.25)
        let factor = Double(height) * 0.1
        return base.opacity(1.0 - factor)
    }
}

// MARK: - Map Grid Preview (detailed)
struct MapGridPreview: View {
    let template: MapTemplate
    
    var body: some View {
        GeometryReader { geometry in
            let maxSize = min(geometry.size.width, geometry.size.height) - 40
            let cellSize = maxSize / CGFloat(max(template.width, template.depth))
            
            VStack(spacing: 1) {
                ForEach(0..<template.depth, id: \.self) { z in
                    HStack(spacing: 1) {
                        ForEach(0..<template.width, id: \.self) { x in
                            let isGround = template.tiles[z][x] == 1
                            let height = template.heights[z][x]
                            
                            ZStack {
                                // Base tile
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(isGround ? groundColor(height: height) : Color.blue.opacity(0.4))
                                
                                // Height indicator
                                if isGround && height > 0 {
                                    Text("\(height)")
                                        .font(.system(size: cellSize * 0.4, weight: .bold, design: .rounded))
                                        .foregroundColor(.white.opacity(0.8))
                                }
                                
                                // Water waves
                                if !isGround {
                                    Image(systemName: "water.waves")
                                        .font(.system(size: cellSize * 0.3))
                                        .foregroundColor(.white.opacity(0.4))
                                }
                            }
                            .frame(width: cellSize, height: cellSize)
                            .shadow(color: .black.opacity(0.1), radius: 1, x: 0, y: 1)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private func groundColor(height: Int) -> Color {
        switch height {
        case 0: return Color(red: 0.35, green: 0.55, blue: 0.25)
        case 1: return Color(red: 0.45, green: 0.60, blue: 0.30)
        case 2: return Color(red: 0.55, green: 0.65, blue: 0.35)
        case 3: return Color(red: 0.60, green: 0.68, blue: 0.40)
        case 4: return Color(red: 0.65, green: 0.70, blue: 0.45)
        default: return Color(red: 0.70, green: 0.72, blue: 0.50)
        }
    }
}

// MARK: - Stat Badge
struct StatBadge: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.secondary)
            VStack(alignment: .leading, spacing: 0) {
                Text(label)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.system(size: 13, weight: .semibold))
            }
        }
    }
}

// MARK: - Stage Builder View (Admin)
struct StageBuilderView: View {
    @State private var selectedTemplate: MapTemplate?
    @State private var showTemplateSelector = false
    
    // Stage Configuration
    @State private var stageTitle: String = ""
    @State private var stageSubtitle: String = ""
    @State private var stageGoal: String = ""
    @State private var stageDescription: String = ""
    @State private var stageHints: [String] = [""]
    
    // Dialogue
    @State private var dialogueLines: [(speaker: String, text: String)] = []
    @State private var showDialogueEditor = false
    
    // Object Placement
    @State private var gems: [(Int, Int)] = []
    @State private var switches: [(Int, Int)] = []
    @State private var startPosition: (Int, Int) = (0, 0)
    @State private var startDirection: Direction = .north
    
    @State private var placementMode: PlacementMode = .gem
    
    enum PlacementMode: String, CaseIterable {
        case gem = "보석"
        case switchObj = "스위치"
        case start = "시작점"
        case erase = "지우기"
        
        var icon: String {
            switch self {
            case .gem: return "diamond.fill"
            case .switchObj: return "switch.2"
            case .start: return "figure.stand"
            case .erase: return "eraser.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .gem: return .red
            case .switchObj: return .blue
            case .start: return .green
            case .erase: return .gray
            }
        }
    }
    
    var body: some View {
        HSplitView {
            // Left: Configuration
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Template Selection
                    GroupBox("맵 템플릿") {
                        if let template = selectedTemplate {
                            HStack {
                                MiniGridView(template: template)
                                    .frame(width: 60, height: 60)
                                    .background(Color(nsColor: .textBackgroundColor))
                                    .cornerRadius(8)
                                
                                VStack(alignment: .leading) {
                                    Text(template.name)
                                        .font(.headline)
                                    Text("\(template.size) • \(template.category.rawValue)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Button("변경") {
                                    showTemplateSelector = true
                                }
                            }
                        } else {
                            Button {
                                showTemplateSelector = true
                            } label: {
                                Label("템플릿 선택", systemImage: "plus.square.dashed")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    
                    // Stage Info
                    GroupBox("스테이지 정보") {
                        VStack(alignment: .leading, spacing: 12) {
                            TextField("제목", text: $stageTitle)
                                .textFieldStyle(.roundedBorder)
                            
                            TextField("부제목", text: $stageSubtitle)
                                .textFieldStyle(.roundedBorder)
                            
                            TextField("목표", text: $stageGoal)
                                .textFieldStyle(.roundedBorder)
                            
                            Text("설명")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            TextEditor(text: $stageDescription)
                                .frame(height: 80)
                                .border(Color.gray.opacity(0.2))
                        }
                    }
                    
                    // Hints
                    GroupBox("힌트") {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(stageHints.indices, id: \.self) { index in
                                HStack {
                                    Text("\(index + 1).")
                                        .foregroundColor(.secondary)
                                    TextField("힌트", text: $stageHints[index])
                                        .textFieldStyle(.roundedBorder)
                                    
                                    if stageHints.count > 1 {
                                        Button {
                                            stageHints.remove(at: index)
                                        } label: {
                                            Image(systemName: "minus.circle.fill")
                                                .foregroundColor(.red)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                            
                            Button {
                                stageHints.append("")
                            } label: {
                                Label("힌트 추가", systemImage: "plus")
                                    .font(.caption)
                            }
                        }
                    }
                    
                    // Dialogue
                    GroupBox("대화") {
                        VStack(alignment: .leading, spacing: 8) {
                            if dialogueLines.isEmpty {
                                Text("대화 없음")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(dialogueLines.indices, id: \.self) { index in
                                    HStack(alignment: .top, spacing: 8) {
                                        Text("\(index + 1).")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .frame(width: 20)
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            TextField("화자", text: Binding(
                                                get: { dialogueLines[index].speaker },
                                                set: { dialogueLines[index].speaker = $0 }
                                            ))
                                            .textFieldStyle(.roundedBorder)
                                            .frame(width: 100)
                                            
                                            TextField("대사", text: Binding(
                                                get: { dialogueLines[index].text },
                                                set: { dialogueLines[index].text = $0 }
                                            ))
                                            .textFieldStyle(.roundedBorder)
                                        }
                                        
                                        VStack {
                                            if index > 0 {
                                                Button {
                                                    dialogueLines.swapAt(index, index - 1)
                                                } label: {
                                                    Image(systemName: "chevron.up")
                                                        .font(.caption)
                                                }
                                                .buttonStyle(.plain)
                                            }
                                            
                                            Button {
                                                dialogueLines.remove(at: index)
                                            } label: {
                                                Image(systemName: "minus.circle.fill")
                                                    .foregroundColor(.red)
                                            }
                                            .buttonStyle(.plain)
                                            
                                            if index < dialogueLines.count - 1 {
                                                Button {
                                                    dialogueLines.swapAt(index, index + 1)
                                                } label: {
                                                    Image(systemName: "chevron.down")
                                                        .font(.caption)
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                    }
                                    .padding(.vertical, 4)
                                    
                                    if index < dialogueLines.count - 1 {
                                        Divider()
                                    }
                                }
                            }
                            
                            HStack {
                                Button {
                                    dialogueLines.append((speaker: "바이트", text: ""))
                                } label: {
                                    Label("바이트 대사", systemImage: "plus")
                                        .font(.caption)
                                }
                                
                                Button {
                                    dialogueLines.append((speaker: "나레이션", text: ""))
                                } label: {
                                    Label("나레이션", systemImage: "plus")
                                        .font(.caption)
                                }
                                
                                Button {
                                    dialogueLines.append((speaker: "???", text: ""))
                                } label: {
                                    Label("???", systemImage: "plus")
                                        .font(.caption)
                                }
                            }
                        }
                    }
                    
                    // Summary
                    if selectedTemplate != nil {
                        GroupBox("배치 요약") {
                            HStack(spacing: 20) {
                                Label("\(gems.count) 보석", systemImage: "diamond.fill")
                                    .foregroundColor(.red)
                                Label("\(switches.count) 스위치", systemImage: "switch.2")
                                    .foregroundColor(.blue)
                            }
                            .font(.subheadline)
                        }
                    }
                }
                .padding()
            }
            .frame(minWidth: 280, idealWidth: 320, maxWidth: 380)
            
            // Right: Map Editor
            if let template = selectedTemplate {
                VStack(spacing: 0) {
                    // Toolbar
                    HStack {
                        ForEach(PlacementMode.allCases, id: \.self) { mode in
                            Button {
                                placementMode = mode
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: mode.icon)
                                        .font(.title3)
                                    Text(mode.rawValue)
                                        .font(.caption2)
                                }
                                .frame(width: 60, height: 50)
                                .background(placementMode == mode ? mode.color.opacity(0.2) : Color.clear)
                                .cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                            .foregroundColor(placementMode == mode ? mode.color : .secondary)
                        }
                        
                        Spacer()
                        
                        // Direction picker (for start)
                        if placementMode == .start {
                            Picker("방향", selection: $startDirection) {
                                Text("↑ 북").tag(Direction.north)
                                Text("→ 동").tag(Direction.east)
                                Text("↓ 남").tag(Direction.south)
                                Text("← 서").tag(Direction.west)
                            }
                            .pickerStyle(.segmented)
                            .frame(width: 200)
                        }
                    }
                    .padding()
                    .background(Color(nsColor: .controlBackgroundColor))
                    
                    Divider()
                    
                    // Interactive Grid
                    InteractiveMapGrid(
                        template: template,
                        gems: $gems,
                        switches: $switches,
                        startPosition: $startPosition,
                        startDirection: startDirection,
                        placementMode: placementMode
                    )
                    .padding()
                    
                    Divider()
                    
                    // Actions
                    HStack {
                        Button("초기화") {
                            gems = []
                            switches = []
                            startPosition = (template.width / 2, template.depth / 2)
                        }
                        .buttonStyle(.bordered)
                        
                        Spacer()
                        
                        Button("코드 생성") {
                            generateStageCode()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                    .background(Color(nsColor: .controlBackgroundColor))
                }
            } else {
                VStack {
                    Image(systemName: "square.grid.3x3.topleft.filled")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary.opacity(0.5))
                    Text("먼저 맵 템플릿을 선택하세요")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .sheet(isPresented: $showTemplateSelector) {
            AdminMapSelectorView(
                onSelect: { template in
                    selectedTemplate = template
                    // Reset placements
                    gems = []
                    switches = []
                    startPosition = (template.width / 2, template.depth / 2)
                    showTemplateSelector = false
                },
                onClose: {
                    showTemplateSelector = false
                }
            )
        }
    }
    
    private func generateStageCode() {
        guard let template = selectedTemplate else { return }
        
        // 타일 배열 문자열 생성
        let tilesStr = template.tiles.map { row in
            "[" + row.map { String($0) }.joined(separator: ", ") + "]"
        }.joined(separator: ",\n                    ")
        
        // 대화 배열 문자열 생성
        let dialogueStr = dialogueLines.isEmpty ? "nil" : """
[
\(dialogueLines.map { "                        DialogueLine(speaker: \"\($0.speaker)\", text: \"\($0.text)\")" }.joined(separator: ",\n"))
                    ]
"""
        
        let code = """
        // Episode 코드 (ChapterSystem.swift에 추가)
        Episode(
            id: "episode-new",
            number: 1,
            title: "\(stageTitle)",
            subtitle: "\(stageSubtitle)",
            goal: "\(stageGoal)",
            story: \"\"\"
        \(stageDescription)
        \"\"\",
            dialogue: \(dialogueStr),
            hints: [\(stageHints.filter { !$0.isEmpty }.map { "\"\($0)\"" }.joined(separator: ", "))],
            newCommands: [],
            conceptsToLearn: [],
            width: \(template.width), depth: \(template.depth),
            tiles: [
                    \(tilesStr)
                ],
            startX: \(startPosition.0), startZ: \(startPosition.1),
            gems: [\(gems.map { "(\($0.0), \($0.1))" }.joined(separator: ", "))],
            switches: [\(switches.map { "(\($0.0), \($0.1))" }.joined(separator: ", "))],
            isLocked: false
        )
        """
        
        // Copy to clipboard
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(code, forType: .string)
        
        print("📋 코드가 클립보드에 복사되었습니다!")
        print(code)
    }
}

// MARK: - Interactive Map Grid
struct InteractiveMapGrid: View {
    let template: MapTemplate
    @Binding var gems: [(Int, Int)]
    @Binding var switches: [(Int, Int)]
    @Binding var startPosition: (Int, Int)
    let startDirection: Direction
    let placementMode: StageBuilderView.PlacementMode
    
    var body: some View {
        GeometryReader { geometry in
            let maxSize = min(geometry.size.width, geometry.size.height) - 20
            let cellSize = maxSize / CGFloat(max(template.width, template.depth))
            
            VStack(spacing: 2) {
                ForEach(0..<template.depth, id: \.self) { z in
                    HStack(spacing: 2) {
                        ForEach(0..<template.width, id: \.self) { x in
                            let isGround = template.tiles[z][x] == 1
                            let height = template.heights[z][x]
                            let hasGem = gems.contains { $0.0 == x && $0.1 == z }
                            let hasSwitch = switches.contains { $0.0 == x && $0.1 == z }
                            let isStart = startPosition.0 == x && startPosition.1 == z
                            
                            Button {
                                if isGround {
                                    handleTap(x: x, z: z, hasGem: hasGem, hasSwitch: hasSwitch)
                                }
                            } label: {
                                ZStack {
                                    // Base
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(isGround ? groundColor(height: height) : Color.blue.opacity(0.4))
                                    
                                    // Objects
                                    if isGround {
                                        if hasGem {
                                            Image(systemName: "diamond.fill")
                                                .foregroundColor(.red)
                                                .font(.system(size: cellSize * 0.4))
                                        } else if hasSwitch {
                                            Image(systemName: "switch.2")
                                                .foregroundColor(.blue)
                                                .font(.system(size: cellSize * 0.4))
                                        }
                                        
                                        if isStart {
                                            Image(systemName: directionIcon)
                                                .foregroundColor(.green)
                                                .font(.system(size: cellSize * 0.5, weight: .bold))
                                        }
                                    } else {
                                        Image(systemName: "water.waves")
                                            .foregroundColor(.white.opacity(0.3))
                                            .font(.system(size: cellSize * 0.3))
                                    }
                                }
                                .frame(width: cellSize, height: cellSize)
                            }
                            .buttonStyle(.plain)
                            .disabled(!isGround)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private var directionIcon: String {
        switch startDirection {
        case .north: return "arrow.up.circle.fill"
        case .east: return "arrow.right.circle.fill"
        case .south: return "arrow.down.circle.fill"
        case .west: return "arrow.left.circle.fill"
        }
    }
    
    private func groundColor(height: Int) -> Color {
        switch height {
        case 0: return Color(red: 0.35, green: 0.55, blue: 0.25)
        case 1: return Color(red: 0.45, green: 0.60, blue: 0.30)
        case 2: return Color(red: 0.55, green: 0.65, blue: 0.35)
        default: return Color(red: 0.60, green: 0.68, blue: 0.40)
        }
    }
    
    private func handleTap(x: Int, z: Int, hasGem: Bool, hasSwitch: Bool) {
        switch placementMode {
        case .gem:
            if hasGem {
                gems.removeAll { $0.0 == x && $0.1 == z }
            } else {
                // Remove switch if exists
                switches.removeAll { $0.0 == x && $0.1 == z }
                gems.append((x, z))
            }
        case .switchObj:
            if hasSwitch {
                switches.removeAll { $0.0 == x && $0.1 == z }
            } else {
                // Remove gem if exists
                gems.removeAll { $0.0 == x && $0.1 == z }
                switches.append((x, z))
            }
        case .start:
            startPosition = (x, z)
        case .erase:
            gems.removeAll { $0.0 == x && $0.1 == z }
            switches.removeAll { $0.0 == x && $0.1 == z }
        }
    }
}

// MARK: - Preview
#Preview("Map Selector") {
    AdminMapSelectorView(
        onSelect: { _ in },
        onClose: {}
    )
}

#Preview("Stage Builder") {
    StageBuilderView()
}
