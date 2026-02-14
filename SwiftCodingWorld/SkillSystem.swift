import Foundation
import SwiftUI

// MARK: - Skill Model
struct Skill: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var code: String
    var description: String
    var icon: String
    var color: String
    var isBuiltIn: Bool  // 기본 제공 vs 사용자 정의
    var unlockedAtStage: Int?  // 특정 스테이지 클리어 후 해금
    
    init(
        id: String = UUID().uuidString,
        name: String,
        code: String,
        description: String,
        icon: String = "sparkles",
        color: String = "purple",
        isBuiltIn: Bool = false,
        unlockedAtStage: Int? = nil
    ) {
        self.id = id
        self.name = name
        self.code = code
        self.description = description
        self.icon = icon
        self.color = color
        self.isBuiltIn = isBuiltIn
        self.unlockedAtStage = unlockedAtStage
    }
    
    // 스킬 호출 코드 (예: turnRight())
    var callCode: String {
        "\(name)()"
    }
}

// MARK: - Skill Manager
class SkillManager: ObservableObject {
    static let shared = SkillManager()
    
    @Published var skills: [Skill] = []
    @Published var unlockedSkillIds: Set<String> = []
    
    private let userDefaultsKey = "savedSkills"
    private let unlockedKey = "unlockedSkills"
    
    init() {
        loadSkills()
        setupBuiltInSkills()
    }
    
    // MARK: - Built-in Skills
    private func setupBuiltInSkills() {
        let builtIns: [Skill] = [
            // 스테이지 5에서 배우는 스킬
            Skill(
                id: "turnRight",
                name: "turnRight",
                code: "turnLeft()\nturnLeft()\nturnLeft()",
                description: "오른쪽으로 90도 회전합니다.\n(왼쪽으로 3번 회전)",
                icon: "arrow.turn.up.right",
                color: "blue",
                isBuiltIn: true,
                unlockedAtStage: 5
            ),
            // 스테이지 6에서 배우는 스킬
            Skill(
                id: "turnAround",
                name: "turnAround",
                code: "turnLeft()\nturnLeft()",
                description: "뒤로 돌아봅니다.\n(180도 회전)",
                icon: "arrow.uturn.down",
                color: "orange",
                isBuiltIn: true,
                unlockedAtStage: 6
            ),
            // 스테이지 7에서 배우는 스킬
            Skill(
                id: "moveTwo",
                name: "moveTwo",
                code: "moveForward()\nmoveForward()",
                description: "앞으로 2칸 이동합니다.",
                icon: "arrow.right.to.line",
                color: "green",
                isBuiltIn: true,
                unlockedAtStage: 7
            ),
            // 스테이지 8에서 배우는 스킬
            Skill(
                id: "collectAndMove",
                name: "collectAndMove",
                code: "collectGem()\nmoveForward()",
                description: "보석을 줍고 앞으로 이동합니다.",
                icon: "diamond.fill",
                color: "red",
                isBuiltIn: true,
                unlockedAtStage: 8
            ),
        ]
        
        // 기존에 없는 빌트인만 추가
        for skill in builtIns {
            if !skills.contains(where: { $0.id == skill.id }) {
                skills.insert(skill, at: 0)
            }
        }
    }
    
    // MARK: - Skill Management
    func addSkill(_ skill: Skill) {
        skills.append(skill)
        saveSkills()
    }
    
    func updateSkill(_ skill: Skill) {
        if let index = skills.firstIndex(where: { $0.id == skill.id }) {
            skills[index] = skill
            saveSkills()
        }
    }
    
    func deleteSkill(_ skill: Skill) {
        skills.removeAll { $0.id == skill.id }
        saveSkills()
    }
    
    func unlockSkill(id: String) {
        unlockedSkillIds.insert(id)
        saveUnlocked()
    }
    
    func unlockSkillsForStage(_ stageNumber: Int) {
        for skill in skills where skill.unlockedAtStage == stageNumber {
            unlockSkill(id: skill.id)
        }
    }
    
    func isUnlocked(_ skill: Skill) -> Bool {
        if skill.unlockedAtStage == nil { return true }  // 해금 조건 없음
        return unlockedSkillIds.contains(skill.id)
    }
    
    var availableSkills: [Skill] {
        skills.filter { isUnlocked($0) }
    }
    
    var userSkills: [Skill] {
        skills.filter { !$0.isBuiltIn }
    }
    
    // MARK: - Code Expansion
    /// 스킬 호출을 실제 코드로 확장
    func expandSkills(in code: String) -> String {
        var expandedCode = code
        
        for skill in availableSkills {
            let pattern = "\(skill.name)\\(\\)"
            if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
                let range = NSRange(expandedCode.startIndex..., in: expandedCode)
                expandedCode = regex.stringByReplacingMatches(
                    in: expandedCode,
                    options: [],
                    range: range,
                    withTemplate: skill.code
                )
            }
        }
        
        return expandedCode
    }
    
    // MARK: - Persistence
    private func saveSkills() {
        let userSkills = skills.filter { !$0.isBuiltIn }
        if let encoded = try? JSONEncoder().encode(userSkills) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    private func loadSkills() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decoded = try? JSONDecoder().decode([Skill].self, from: data) {
            skills = decoded
        }
        
        if let unlockedData = UserDefaults.standard.array(forKey: unlockedKey) as? [String] {
            unlockedSkillIds = Set(unlockedData)
        }
    }
    
    private func saveUnlocked() {
        UserDefaults.standard.set(Array(unlockedSkillIds), forKey: unlockedKey)
    }
}

// MARK: - Skill Editor View
struct SkillEditorView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var skillManager = SkillManager.shared
    
    @State private var name: String = ""
    @State private var code: String = ""
    @State private var description: String = ""
    @State private var selectedIcon: String = "sparkles"
    @State private var selectedColor: String = "purple"
    
    var editingSkill: Skill?
    var onSave: ((Skill) -> Void)?
    
    let icons = ["sparkles", "star.fill", "bolt.fill", "flame.fill", "leaf.fill", "drop.fill", "wind", "moon.fill"]
    let colors = ["purple", "blue", "green", "orange", "red", "pink", "yellow", "cyan"]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text(editingSkill == nil ? "새 스킬 만들기" : "스킬 편집")
                    .font(.system(size: 18, weight: .bold))
                
                Spacer()
                
                Button("취소") { dismiss() }
                    .buttonStyle(.bordered)
                
                Button("저장") { saveSkill() }
                    .buttonStyle(.borderedProminent)
                    .disabled(name.isEmpty || code.isEmpty)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("스킬 이름")
                            .font(.system(size: 14, weight: .medium))
                        
                        HStack {
                            Text("func")
                                .font(.system(size: 14, design: .monospaced))
                                .foregroundColor(.purple)
                            
                            TextField("skillName", text: $name)
                                .textFieldStyle(.roundedBorder)
                                .font(.system(size: 14, design: .monospaced))
                            
                            Text("() {")
                                .font(.system(size: 14, design: .monospaced))
                                .foregroundColor(.secondary)
                        }
                        
                        Text("영문, 숫자만 사용 (공백 없이)")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    
                    // Code
                    VStack(alignment: .leading, spacing: 8) {
                        Text("실행할 코드")
                            .font(.system(size: 14, weight: .medium))
                        
                        TextEditor(text: $code)
                            .font(.system(size: 13, design: .monospaced))
                            .frame(minHeight: 120)
                            .padding(8)
                            .background(Color(nsColor: .textBackgroundColor))
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                        
                        // Quick commands
                        HStack(spacing: 6) {
                            ForEach(["moveForward()", "turnLeft()", "collectGem()", "toggleSwitch()"], id: \.self) { cmd in
                                Button(cmd) {
                                    code += (code.isEmpty ? "" : "\n") + cmd
                                }
                                .font(.system(size: 10, design: .monospaced))
                                .buttonStyle(.bordered)
                            }
                        }
                    }
                    
                    // Closing brace
                    Text("}")
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundColor(.secondary)
                    
                    // Description
                    VStack(alignment: .leading, spacing: 8) {
                        Text("설명")
                            .font(.system(size: 14, weight: .medium))
                        
                        TextField("이 스킬이 하는 일을 설명해주세요", text: $description)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    // Icon & Color
                    HStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("아이콘")
                                .font(.system(size: 14, weight: .medium))
                            
                            HStack(spacing: 4) {
                                ForEach(icons, id: \.self) { icon in
                                    Button(action: { selectedIcon = icon }) {
                                        Image(systemName: icon)
                                            .font(.system(size: 16))
                                            .frame(width: 28, height: 28)
                                            .background(selectedIcon == icon ? Color.accentColor.opacity(0.2) : Color.clear)
                                            .cornerRadius(6)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("색상")
                                .font(.system(size: 14, weight: .medium))
                            
                            HStack(spacing: 4) {
                                ForEach(colors, id: \.self) { color in
                                    Button(action: { selectedColor = color }) {
                                        Circle()
                                            .fill(colorFromString(color))
                                            .frame(width: 24, height: 24)
                                            .overlay(
                                                Circle()
                                                    .stroke(selectedColor == color ? Color.primary : Color.clear, lineWidth: 2)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    
                    // Preview
                    VStack(alignment: .leading, spacing: 8) {
                        Text("미리보기")
                            .font(.system(size: 14, weight: .medium))
                        
                        SkillCardView(skill: Skill(
                            name: name.isEmpty ? "skillName" : name,
                            code: code,
                            description: description.isEmpty ? "스킬 설명" : description,
                            icon: selectedIcon,
                            color: selectedColor
                        ), isCompact: false)
                    }
                }
                .padding(24)
            }
        }
        .frame(width: 500, height: 600)
        .onAppear {
            if let skill = editingSkill {
                name = skill.name
                code = skill.code
                description = skill.description
                selectedIcon = skill.icon
                selectedColor = skill.color
            }
        }
    }
    
    private func saveSkill() {
        let skill = Skill(
            id: editingSkill?.id ?? UUID().uuidString,
            name: name,
            code: code,
            description: description,
            icon: selectedIcon,
            color: selectedColor,
            isBuiltIn: false
        )
        
        if editingSkill != nil {
            skillManager.updateSkill(skill)
        } else {
            skillManager.addSkill(skill)
        }
        
        onSave?(skill)
        dismiss()
    }
    
    private func colorFromString(_ name: String) -> Color {
        switch name {
        case "purple": return .purple
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "red": return .red
        case "pink": return .pink
        case "yellow": return .yellow
        case "cyan": return .cyan
        default: return .purple
        }
    }
}

// MARK: - Skill Card View
struct SkillCardView: View {
    let skill: Skill
    var isCompact: Bool = true
    var onTap: (() -> Void)?
    
    var body: some View {
        Button(action: { onTap?() }) {
            HStack(spacing: 12) {
                // Icon
                Image(systemName: skill.icon)
                    .font(.system(size: isCompact ? 14 : 18))
                    .foregroundColor(.white)
                    .frame(width: isCompact ? 28 : 36, height: isCompact ? 28 : 36)
                    .background(colorFromString(skill.color))
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(skill.name)()")
                        .font(.system(size: isCompact ? 12 : 14, weight: .medium, design: .monospaced))
                        .foregroundColor(.primary)
                    
                    if !isCompact {
                        Text(skill.description)
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                }
                
                Spacer()
            }
            .padding(isCompact ? 8 : 12)
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    private func colorFromString(_ name: String) -> Color {
        switch name {
        case "purple": return .purple
        case "blue": return .blue
        case "green": return .green
        case "orange": return .orange
        case "red": return .red
        case "pink": return .pink
        case "yellow": return .yellow
        case "cyan": return .cyan
        default: return .purple
        }
    }
}

// MARK: - Skills Palette View
struct SkillsPaletteView: View {
    @ObservedObject var skillManager = SkillManager.shared
    @State private var showingEditor = false
    
    var onInsertSkill: ((Skill) -> Void)?
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Label("스킬", systemImage: "sparkles")
                    .font(.system(size: 13, weight: .bold))
                
                Spacer()
                
                Button(action: { showingEditor = true }) {
                    Image(systemName: "plus")
                        .font(.system(size: 12))
                }
                .buttonStyle(.borderless)
                .help("새 스킬 만들기")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            if skillManager.availableSkills.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 24))
                        .foregroundColor(.secondary)
                    
                    Text("아직 스킬이 없습니다")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    
                    Text("스테이지를 클리어하면\n스킬이 해금됩니다")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            } else {
                ScrollView {
                    VStack(spacing: 6) {
                        ForEach(skillManager.availableSkills) { skill in
                            SkillCardView(skill: skill, isCompact: true) {
                                onInsertSkill?(skill)
                            }
                        }
                    }
                    .padding(8)
                }
            }
        }
        .sheet(isPresented: $showingEditor) {
            SkillEditorView()
        }
    }
}

// MARK: - Skill Learning Stage
extension Stage {
    static let skillStages: [Stage] = [
        Stage(
            id: "stage-5",
            number: 5,
            title: "스킬 만들기: 오른쪽 회전",
            subtitle: "함수 배우기 1",
            goal: "turnRight 스킬을 사용해서 보석을 수집하세요.",
            description: """
            지금까지 turnLeft()만 있어서 오른쪽으로 돌려면 왼쪽으로 3번 돌아야 했죠?
            
            이제 **스킬**을 배워봅시다!
            스킬은 여러 명령을 하나로 묶은 것입니다.
            
            turnRight 스킬은 이미 만들어져 있습니다:
            ```
            func turnRight() {
                turnLeft()
                turnLeft()
                turnLeft()
            }
            ```
            
            이제 turnRight()를 사용할 수 있어요!
            """,
            hints: [
                "오른쪽 스킬 패널에서 turnRight()를 클릭하세요.",
                "moveForward()로 이동한 후 turnRight()로 방향을 바꾸세요.",
            ],
            isCompleted: false,
            isLocked: false
        ),
        Stage(
            id: "stage-6",
            number: 6,
            title: "스킬 만들기: 뒤돌기",
            subtitle: "함수 배우기 2",
            goal: "turnAround 스킬을 사용해서 왔던 길을 되돌아가세요.",
            description: """
            180도 회전하려면 turnLeft()를 2번 해야 합니다.
            
            turnAround 스킬이 이것을 해줍니다:
            ```
            func turnAround() {
                turnLeft()
                turnLeft()
            }
            ```
            
            보석을 수집하고 뒤로 돌아서 스위치를 켜세요!
            """,
            hints: [
                "먼저 앞으로 가서 보석을 수집하세요.",
                "turnAround()로 뒤를 돌아보세요.",
                "다시 돌아와서 스위치를 켜세요.",
            ],
            isCompleted: false,
            isLocked: false
        ),
        Stage(
            id: "stage-7",
            number: 7,
            title: "나만의 스킬 만들기",
            subtitle: "함수 배우기 3",
            goal: "직접 스킬을 만들어서 사용해보세요.",
            description: """
            이제 직접 스킬을 만들어볼 차례입니다!
            
            스킬 패널의 **+** 버튼을 눌러서 새 스킬을 만들 수 있습니다.
            
            예를 들어, 항상 같은 동작을 반복한다면:
            - moveForward() + collectGem() → **collectAndMove** 스킬로!
            
            반복되는 패턴을 찾아 스킬로 만들어보세요.
            """,
            hints: [
                "스킬 패널의 + 버튼을 클릭하세요.",
                "자주 쓰는 명령 조합을 스킬로 만들어보세요.",
                "만든 스킬을 사용해서 퍼즐을 풀어보세요.",
            ],
            isCompleted: false,
            isLocked: false
        ),
    ]
}
