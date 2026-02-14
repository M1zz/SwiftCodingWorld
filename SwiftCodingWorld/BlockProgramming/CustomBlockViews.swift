import SwiftUI

// MARK: - Custom Block Editor View
struct CustomBlockEditorView: View {
    @ObservedObject var store: CustomBlockStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var isCreating = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("내 블록 관리")
                    .font(.headline)
                
                Spacer()
                
                Button(action: { isCreating = true }) {
                    Label("새 블록 만들기", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                
                Button("닫기") {
                    dismiss()
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            // 블록 목록
            if store.definitions.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "cube.box")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary.opacity(0.5))
                    
                    Text("커스텀 블록이 없습니다")
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                    
                    Text("여러 블록을 묶어서 하나의 새로운 블록으로 만들 수 있습니다.\n예: [왼쪽으로 돌기 × 3] → [오른쪽으로 돌기]")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary.opacity(0.7))
                        .multilineTextAlignment(.center)
                    
                    Button(action: { isCreating = true }) {
                        Label("첫 번째 블록 만들기", systemImage: "plus.circle.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 200, maximum: 300))], spacing: 16) {
                        ForEach(store.definitions) { definition in
                            CustomBlockCard(definition: definition, store: store)
                        }
                    }
                    .padding()
                }
            }
        }
        .sheet(isPresented: $isCreating) {
            CreateCustomBlockSheet(store: store, isPresented: $isCreating)
        }
        .frame(minWidth: 600, minHeight: 400)
    }
}

// MARK: - Custom Block Card
struct CustomBlockCard: View {
    let definition: CustomBlockDefinition
    @ObservedObject var store: CustomBlockStore
    
    @State private var isEditing = false
    @State private var showDeleteConfirm = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 헤더
            HStack(spacing: 10) {
                Image(systemName: definition.icon)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(definition.colorValue)
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(definition.name)
                        .font(.system(size: 15, weight: .semibold))
                    Text("\(definition.blocks.count)개 블록")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            Divider()
            
            // 포함된 블록 미리보기
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(definition.blocks.prefix(3).enumerated()), id: \.offset) { _, block in
                    HStack(spacing: 6) {
                        Image(systemName: block.kind.icon)
                            .font(.system(size: 10))
                            .foregroundColor(block.kind.color)
                        Text(block.kind.displayName)
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                }
                if definition.blocks.count > 3 {
                    Text("... 외 \(definition.blocks.count - 3)개")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary.opacity(0.7))
                }
            }
            
            Spacer()
            
            // 버튼
            HStack {
                Button(action: { isEditing = true }) {
                    Label("편집", systemImage: "pencil")
                        .font(.system(size: 11))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                
                Spacer()
                
                Button(action: { showDeleteConfirm = true }) {
                    Image(systemName: "trash")
                        .font(.system(size: 11))
                        .foregroundColor(.red)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
        .sheet(isPresented: $isEditing) {
            EditCustomBlockSheet(definition: definition, store: store, isPresented: $isEditing)
        }
        .alert("블록 삭제", isPresented: $showDeleteConfirm) {
            Button("취소", role: .cancel) {}
            Button("삭제", role: .destructive) {
                store.delete(definition)
            }
        } message: {
            Text("'\(definition.name)' 블록을 삭제하시겠습니까?")
        }
    }
}

// MARK: - Edit Custom Block Sheet
struct EditCustomBlockSheet: View {
    let definition: CustomBlockDefinition
    @ObservedObject var store: CustomBlockStore
    @Binding var isPresented: Bool
    
    @State private var name: String
    @State private var icon: String
    @State private var color: String
    @StateObject private var program = BlockProgram()
    
    let availableIcons = ["star.fill", "heart.fill", "bolt.fill", "flame.fill", "leaf.fill", "drop.fill", "moon.fill", "sun.max.fill", "cloud.fill", "snowflake"]
    let availableColors = ["teal", "red", "blue", "green", "orange", "purple", "pink", "indigo"]
    
    init(definition: CustomBlockDefinition, store: CustomBlockStore, isPresented: Binding<Bool>) {
        self.definition = definition
        self.store = store
        self._isPresented = isPresented
        _name = State(initialValue: definition.name)
        _icon = State(initialValue: definition.icon)
        _color = State(initialValue: definition.color)
    }
    
    var colorValue: Color {
        colorForName(color)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button("취소") { isPresented = false }
                    .buttonStyle(.bordered)
                
                Spacer()
                
                Text("블록 편집")
                    .font(.headline)
                
                Spacer()
                
                Button("저장") {
                    var updated = definition
                    updated.name = name.isEmpty ? "새 블록" : name
                    updated.icon = icon
                    updated.color = color
                    updated.blocks = program.toCodableBlocks()
                    store.update(updated)
                    isPresented = false
                }
                .buttonStyle(.borderedProminent)
                .disabled(program.blocks.isEmpty)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            HStack(spacing: 0) {
                // 왼쪽: 설정
                VStack(alignment: .leading, spacing: 16) {
                    // 이름
                    VStack(alignment: .leading, spacing: 4) {
                        Text("이름")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        TextField("블록 이름", text: $name)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    // 아이콘
                    VStack(alignment: .leading, spacing: 4) {
                        Text("아이콘")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        LazyVGrid(columns: Array(repeating: GridItem(.fixed(36)), count: 5), spacing: 8) {
                            ForEach(availableIcons, id: \.self) { iconName in
                                Button(action: { icon = iconName }) {
                                    Image(systemName: iconName)
                                        .font(.system(size: 16))
                                        .frame(width: 32, height: 32)
                                        .background(icon == iconName ? colorValue.opacity(0.3) : Color.clear)
                                        .cornerRadius(6)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    
                    // 색상
                    VStack(alignment: .leading, spacing: 4) {
                        Text("색상")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        HStack(spacing: 8) {
                            ForEach(availableColors, id: \.self) { colorName in
                                let c = colorForName(colorName)
                                Button(action: { color = colorName }) {
                                    Circle()
                                        .fill(c)
                                        .frame(width: 24, height: 24)
                                        .overlay(
                                            Circle()
                                                .stroke(color == colorName ? Color.primary : Color.clear, lineWidth: 2)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding()
                .frame(width: 220)
                .background(Color(nsColor: .controlBackgroundColor))
                
                Divider()
                
                // 오른쪽: 블록 에디터
                BlockEditorV2(
                    program: program,
                    availableBlocks: [
                        // 동작
                        .moveForward, .turnLeft, .turnAround, .jump, .collectGem, .toggleSwitch,
                        // 제어
                        .repeatTimes, .repeatWhile, .repeatForever, .ifThen, .ifElse, .breakLoop, .setVariable, .changeVariable, .say, .wait
                    ],
                    isRunning: false
                )
            }
        }
        .frame(width: 750, height: 520)
        .onAppear {
            program.blocks = definition.blocks.map { $0.toCommandBlock() }
        }
    }
    
    func colorForName(_ name: String) -> Color {
        switch name {
        case "red": return .red
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "teal": return .teal
        case "indigo": return .indigo
        default: return .teal
        }
    }
}

// MARK: - Create Custom Block Sheet
struct CreateCustomBlockSheet: View {
    @ObservedObject var store: CustomBlockStore
    @Binding var isPresented: Bool
    
    @State private var name = ""
    @State private var icon = "star.fill"
    @State private var color = "teal"
    @StateObject private var program = BlockProgram()
    
    let availableIcons = ["star.fill", "heart.fill", "bolt.fill", "flame.fill", "leaf.fill", "drop.fill", "moon.fill", "sun.max.fill", "cloud.fill", "snowflake"]
    let availableColors = ["teal", "red", "blue", "green", "orange", "purple", "pink", "indigo"]
    
    var colorValue: Color {
        colorForName(color)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button("취소") { isPresented = false }
                    .buttonStyle(.bordered)
                
                Spacer()
                
                Text("새 블록 만들기")
                    .font(.headline)
                
                Spacer()
                
                Button("저장") {
                    let definition = CustomBlockDefinition(
                        name: name.isEmpty ? "새 블록" : name,
                        icon: icon,
                        color: color,
                        blocks: program.toCodableBlocks()
                    )
                    store.add(definition)
                    isPresented = false
                }
                .buttonStyle(.borderedProminent)
                .disabled(program.blocks.isEmpty)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            HStack(spacing: 0) {
                // 왼쪽: 설정
                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        // 이름
                        VStack(alignment: .leading, spacing: 12) {
                            Text("이름")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.secondary)
                            TextField("블록 이름", text: $name)
                                .textFieldStyle(.roundedBorder)
                        }
                        
                        // 아이콘
                        VStack(alignment: .leading, spacing: 14) {
                            Text("아이콘")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.secondary)
                            LazyVGrid(columns: Array(repeating: GridItem(.fixed(48)), count: 5), spacing: 12) {
                                ForEach(availableIcons, id: \.self) { iconName in
                                    Button(action: { icon = iconName }) {
                                        Image(systemName: iconName)
                                            .font(.system(size: 20))
                                            .frame(width: 44, height: 44)
                                            .background(icon == iconName ? colorValue.opacity(0.3) : Color.secondary.opacity(0.1))
                                            .cornerRadius(10)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        
                        // 색상
                        VStack(alignment: .leading, spacing: 14) {
                            Text("색상")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.secondary)
                            LazyVGrid(columns: Array(repeating: GridItem(.fixed(48)), count: 4), spacing: 12) {
                                ForEach(availableColors, id: \.self) { colorName in
                                    let c = colorForName(colorName)
                                    Button(action: { color = colorName }) {
                                        Circle()
                                            .fill(c)
                                            .frame(width: 40, height: 40)
                                            .overlay(
                                                Circle()
                                                    .stroke(color == colorName ? Color.primary : Color.clear, lineWidth: 3)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        
                        Divider()
                            .padding(.vertical, 8)
                        
                        // 미리보기
                        VStack(alignment: .leading, spacing: 14) {
                            Text("미리보기")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.secondary)
                            
                            HStack(spacing: 14) {
                                Image(systemName: icon)
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 40, height: 40)
                                    .background(colorValue)
                                    .cornerRadius(10)
                                
                                Text(name.isEmpty ? "새 블록" : name)
                                    .font(.system(size: 17, weight: .semibold))
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(colorValue.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                    .padding(28)
                }
                .frame(width: 300)
                .background(Color(nsColor: .controlBackgroundColor))
                
                Divider()
                
                // 블록 에디터
                BlockEditorV2(
                    program: program,
                    availableBlocks: [
                        // 동작
                        .moveForward, .turnLeft, .turnAround, .jump, .collectGem, .toggleSwitch,
                        // 제어
                        .repeatTimes, .repeatWhile, .repeatForever, .ifThen, .ifElse, .breakLoop, .setVariable, .changeVariable, .say, .wait
                    ],
                    isRunning: false
                )
            }
        }
        .frame(width: 820, height: 560)
    }
    
    func colorForName(_ name: String) -> Color {
        switch name {
        case "red": return .red
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "teal": return .teal
        case "indigo": return .indigo
        default: return .teal
        }
    }
}

// MARK: - Custom Block Detail View
struct CustomBlockDetailView: View {
    let definition: CustomBlockDefinition
    @ObservedObject var store: CustomBlockStore
    let onDismiss: () -> Void
    
    @State private var name: String
    @State private var icon: String
    @State private var color: String
    @StateObject private var program = BlockProgram()
    
    let availableIcons = ["star.fill", "heart.fill", "bolt.fill", "flame.fill", "leaf.fill", "drop.fill", "moon.fill", "sun.max.fill", "cloud.fill", "snowflake"]
    let availableColors = ["teal", "red", "blue", "green", "orange", "purple", "pink", "indigo"]
    
    init(definition: CustomBlockDefinition, store: CustomBlockStore, onDismiss: @escaping () -> Void) {
        self.definition = definition
        self.store = store
        self.onDismiss = onDismiss
        _name = State(initialValue: definition.name)
        _icon = State(initialValue: definition.icon)
        _color = State(initialValue: definition.color)
    }
    
    var colorValue: Color {
        colorForName(color)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("블록 편집")
                    .font(.headline)
                
                Spacer()
                
                Button("저장") {
                    var updated = definition
                    updated.name = name
                    updated.icon = icon
                    updated.color = color
                    updated.blocks = program.toCodableBlocks()
                    store.update(updated)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            HSplitView {
                // 설정
                VStack(alignment: .leading, spacing: 16) {
                    TextField("이름", text: $name)
                        .textFieldStyle(.roundedBorder)
                    
                    // 아이콘 선택
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(36)), count: 5), spacing: 8) {
                        ForEach(availableIcons, id: \.self) { iconName in
                            Button(action: { icon = iconName }) {
                                Image(systemName: iconName)
                                    .font(.system(size: 16))
                                    .frame(width: 32, height: 32)
                                    .background(icon == iconName ? colorValue.opacity(0.2) : Color.clear)
                                    .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    // 색상 선택
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(36)), count: 4), spacing: 8) {
                        ForEach(availableColors, id: \.self) { colorName in
                            let c = colorForName(colorName)
                            Button(action: { color = colorName }) {
                                Circle()
                                    .fill(c)
                                    .frame(width: 28, height: 28)
                                    .overlay(
                                        Circle()
                                            .stroke(color == colorName ? Color.primary : Color.clear, lineWidth: 2)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    Spacer()
                    
                    Button(role: .destructive) {
                        store.delete(definition)
                        onDismiss()
                    } label: {
                        Label("삭제", systemImage: "trash")
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
                .frame(width: 200)
                
                // 블록 에디터
                BlockEditorV2(
                    program: program,
                    availableBlocks: [
                        // 동작
                        .moveForward, .turnLeft, .turnAround, .jump, .collectGem, .toggleSwitch,
                        // 제어
                        .repeatTimes, .repeatWhile, .repeatForever, .ifThen, .ifElse, .breakLoop, .setVariable, .changeVariable, .say, .wait
                    ],
                    isRunning: false
                )
            }
        }
        .onAppear {
            program.blocks = definition.blocks.map { $0.toCommandBlock() }
        }
    }
    
    func colorForName(_ name: String) -> Color {
        switch name {
        case "red": return .red
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "teal": return .teal
        case "indigo": return .indigo
        default: return .teal
        }
    }
}
