import SwiftUI
import SceneKit

// MARK: - Main View
struct MainView: View {
    @State private var isCustomMode: Bool = false
    @State private var showingGame: Bool = false
    @State private var showChapterList: Bool = true
    
    // 챕터 시스템
    @StateObject private var chapterManager = ChapterManager.shared
    @State private var selectedChapter: Chapter?
    @State private var selectedEpisode: Episode?
    
    // 관리자 모드
    @State private var showAdminPanel: Bool = false
    @State private var showResourcePreview: Bool = false
    
    // 챕터 색상
    var chapterColor: Color {
        guard let chapter = selectedChapter else { return .blue }
        switch chapter.color {
        case "green": return .green
        case "blue": return .blue
        case "purple": return .purple
        case "orange": return .orange
        case "red": return .red
        case "brown": return .brown
        case "gray": return .gray
        case "indigo": return .indigo
        case "pink": return .pink
        default: return .accentColor
        }
    }
    
    // 챕터 표시 이름
    func chapterDisplayName(_ chapter: Chapter) -> String {
        switch chapter.type {
        case .prologue:
            return "프롤로그: \(chapter.title)"
        case .epilogue:
            return "에필로그: \(chapter.title)"
        case .bonus:
            return "외전: \(chapter.title)"
        case .story:
            return "챕터 \(chapter.number): \(chapter.title)"
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Toolbar
            topToolbar
            
            Divider()
            
            // Main Content
            HSplitView {
                // Left - Episode List (collapsible)
                if showChapterList, let chapter = selectedChapter {
                    EpisodeListPanel(
                        chapter: chapter,
                        chapterManager: chapterManager,
                        selectedEpisode: $selectedEpisode,
                        showingGame: $showingGame,
                        chapterColor: chapterColor
                    )
                    .frame(minWidth: 250, idealWidth: 280, maxWidth: 350)
                }
                
                // Right - Game or Detail
                if isCustomMode {
                    CustomModeView()
                } else if let episode = selectedEpisode, let chapter = selectedChapter {
                    // 바로 게임 화면 표시 (프리뷰는 버튼으로 접근)
                    EpisodeGamePlayView(
                        episode: episode,
                        chapter: chapter,
                        chapterManager: chapterManager,
                        onComplete: { handleEpisodeComplete(episode, in: chapter) },
                        onBack: { 
                            selectedEpisode = nil
                            showingGame = false 
                        },
                        onNextEpisode: { nextEpisode in
                            // 다음 에피소드로 이동
                            selectedEpisode = nextEpisode
                        }
                    )
                    .id(episode.id)  // 🔑 에피소드 전환 시 뷰 새로 생성
                } else {
                    SelectChapterPrompt()
                }
            }
        }
        .background(Color.appBackground)
        .onAppear {
            // 첫 실행 시 첫 챕터 선택
            if selectedChapter == nil, let firstChapter = chapterManager.chapters.first {
                selectedChapter = firstChapter
                selectedEpisode = firstChapter.episodes.first { !$0.isLocked } ?? firstChapter.episodes.first
            }
        }
        .sheet(isPresented: $showAdminPanel) {
            StageBuilderView()
                .frame(minWidth: 1000, minHeight: 700)
        }
        .sheet(isPresented: $showResourcePreview) {
            ResourcePreviewView()
                .frame(minWidth: 1200, minHeight: 800)
        }
    }
    
    // MARK: - Episode Complete Handler
    private func handleEpisodeComplete(_ episode: Episode, in chapter: Chapter) {
        // 다음 에피소드로 이동
        if let chapterIndex = chapterManager.chapters.firstIndex(where: { $0.id == chapter.id }),
           let episodeIndex = chapterManager.chapters[chapterIndex].episodes.firstIndex(where: { $0.id == episode.id }) {
            
            if episodeIndex + 1 < chapterManager.chapters[chapterIndex].episodes.count {
                // 같은 챕터의 다음 에피소드
                selectedEpisode = chapterManager.chapters[chapterIndex].episodes[episodeIndex + 1]
                showingGame = false
            } else if chapterIndex + 1 < chapterManager.chapters.count {
                // 다음 챕터로
                selectedChapter = chapterManager.chapters[chapterIndex + 1]
                selectedEpisode = chapterManager.chapters[chapterIndex + 1].episodes.first
                showingGame = false
            } else {
                // 모든 챕터 완료
                showingGame = false
            }
        }
    }
    
    // MARK: - Top Toolbar
    var topToolbar: some View {
        HStack(spacing: 16) {
            // Sidebar Toggle
            Button(action: { withAnimation(.easeInOut(duration: 0.2)) { showChapterList.toggle() } }) {
                Image(systemName: "sidebar.left")
                    .font(.system(size: 14))
            }
            .buttonStyle(.borderless)
            .help("에피소드 목록 표시/숨기기")
            
            // Chapter Selector
            Menu {
                ForEach(chapterManager.chapters) { chapter in
                    Button(action: { 
                        selectedChapter = chapter
                        selectedEpisode = chapter.episodes.first { !$0.isLocked } ?? chapter.episodes.first
                        showingGame = false
                    }) {
                        HStack {
                            Image(systemName: chapter.icon)
                            Text(chapterDisplayName(chapter))
                            if selectedChapter?.id == chapter.id {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: selectedChapter?.icon ?? "book.fill")
                        .font(.system(size: 16))
                        .foregroundColor(chapterColor)
                    
                    Text(selectedChapter.map { chapterDisplayName($0) } ?? "챕터 선택")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.appTextPrimary)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.appTextSecondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.appSurface)
                .cornerRadius(8)
            }
            .menuStyle(.borderlessButton)
            
            if let chapter = selectedChapter {
                Text(chapter.subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(.appTextSecondary)
                
                // Progress
                HStack(spacing: 4) {
                    Text("\(chapter.completedEpisodes)/\(chapter.totalEpisodes)")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(.appTextSecondary)
                    
                    ProgressView(value: chapter.progress)
                        .frame(width: 60)
                        .tint(chapterColor)
                }
            }
            
            Spacer()
            
            // Custom Mode Toggle
            Button(action: { isCustomMode.toggle() }) {
                HStack(spacing: 6) {
                    Image(systemName: isCustomMode ? "book.fill" : "pencil")
                    Text(isCustomMode ? "스토리 모드" : "커스텀 모드")
                        .font(.system(size: 13, weight: .medium))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isCustomMode ? Color.orange.opacity(0.15) : Color.appSurface)
                .foregroundColor(isCustomMode ? .orange : .appTextPrimary)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isCustomMode ? Color.orange : Color.clear, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            
            // Resource Preview Button
            Button(action: { showResourcePreview = true }) {
                HStack(spacing: 4) {
                    Image(systemName: "cube.transparent")
                    Text("리소스")
                        .font(.system(size: 13, weight: .medium))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.cyan.opacity(0.15))
                .foregroundColor(.cyan)
                .cornerRadius(8)
            }
            .buttonStyle(.plain)
            .help("렌더링 가능한 모든 3D 리소스 미리보기")

            // Admin Mode Button
            Button(action: { showAdminPanel = true }) {
                HStack(spacing: 4) {
                    Image(systemName: "hammer.fill")
                    Text("관리자")
                        .font(.system(size: 13, weight: .medium))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.purple.opacity(0.15))
                .foregroundColor(.purple)
                .cornerRadius(8)
            }
            .buttonStyle(.plain)
            .help("맵 템플릿 선택 및 스테이지 제작")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.appSurface)
    }
    
}

// MARK: - Legacy views preserved for CustomModeView compatibility
// LessonStageRow and other legacy views moved to LegacyViews section below

// Note: LessonStageRow is still used by LessonViews.swift, keeping it here
struct LessonStageRow: View {
    let stage: LessonStage
    let isSelected: Bool
    let isCompleted: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(isCompleted ? Color.green : (isSelected ? Color.accentColor : Color.gray.opacity(0.3)))
                        .frame(width: 26, height: 26)
                    
                    if isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    } else if stage.isLocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 9))
                            .foregroundColor(.white)
                    } else {
                        stageTypeIcon
                            .font(.system(size: 10))
                            .foregroundColor(.white)
                    }
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(stage.title)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(stage.isLocked ? .appTextSecondary : .appTextPrimary)
                    
                    Text(stageTypeLabel)
                        .font(.system(size: 10))
                        .foregroundColor(.appTextSecondary)
                }
                
                Spacer()
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
        .disabled(stage.isLocked)
        .opacity(stage.isLocked ? 0.5 : 1)
    }
    
    private var stageTypeIcon: Image {
        switch stage.stageType {
        case .tutorial: return Image(systemName: "book")
        case .practice: return Image(systemName: "hammer")
        case .challenge: return Image(systemName: "star")
        case .freePlay: return Image(systemName: "play")
        }
    }
    
    private var stageTypeLabel: String {
        switch stage.stageType {
        case .tutorial: return "튜토리얼"
        case .practice: return "연습"
        case .challenge: return "도전"
        case .freePlay: return "자유 모드"
        }
    }
}

// MARK: - Select Lesson Prompt
struct SelectLessonPrompt: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.circle")
                .font(.system(size: 48))
                .foregroundColor(.appTextSecondary)

            Text("왼쪽에서 단원을 선택하세요")
                .font(.system(size: 16))
                .foregroundColor(.appTextSecondary)

            Text("각 단원에서 프로그래밍 개념을 배워요!")
                .font(.system(size: 13))
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
    }
}

// MARK: - Lesson Stage Preview View
struct LessonStagePreviewView: View {
    let stage: LessonStage
    let lesson: Lesson
    let onStart: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 16) {
                // 단원 정보
                HStack {
                    Text("📚 \(lesson.unitNumber)단원: \(lesson.title)")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.accentColor.opacity(0.1))
                        .cornerRadius(4)
                    
                    Spacer()
                    
                    // 스테이지 타입 배지
                    stageTypeBadge
                }
                
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(stage.title)
                            .font(.system(size: 24, weight: .bold))
                    }
                    
                    Spacer()
                }
                
                // Goal
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "target")
                        .foregroundColor(.orange)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("목표")
                            .font(.system(size: 13, weight: .bold))
                        Text(stage.goal)
                            .font(.system(size: 14))
                            .foregroundColor(.appTextPrimary)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(10)
            }
            .padding(24)
            .background(Color.appSurface)

            Divider()

            // Description & Concepts
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(stage.description)
                        .font(.system(size: 14))
                        .foregroundColor(.appTextPrimary)
                        .lineSpacing(5)
                    
                    // 새 명령어
                    if let newCommands = stage.newCommands, !newCommands.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("🆕 새로운 명령어", systemImage: "plus.circle")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.green)
                            
                            HStack(spacing: 8) {
                                ForEach(newCommands, id: \.self) { cmd in
                                    Text(cmd)
                                        .font(.system(size: 13, design: .monospaced))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.green.opacity(0.15))
                                        .cornerRadius(6)
                                }
                            }
                        }
                    }
                    
                    // 배울 개념
                    if !stage.conceptsToLearn.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("💡 이 스테이지에서 배울 개념", systemImage: "lightbulb")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.purple)
                            
                            ForEach(lesson.keyConcepts.filter { stage.conceptsToLearn.contains($0.id) }) { concept in
                                HStack(spacing: 10) {
                                    if let icon = concept.visualExample {
                                        Image(systemName: icon)
                                            .foregroundColor(.purple)
                                    }
                                    Text(concept.title)
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(.appTextPrimary)
                                }
                                .padding(10)
                                .background(Color.purple.opacity(0.1))
                                .cornerRadius(8)
                            }
                        }
                    }
                    
                    // 힌트
                    if !stage.hints.isEmpty {
                        HintButton(hints: stage.hints)
                    }
                }
                .padding(24)
            }
            
            Divider()
            
            // Start Button
            HStack {
                Spacer()
                
                Button(action: onStart) {
                    Label("시작하기", systemImage: "play.fill")
                        .font(.system(size: 15, weight: .medium))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 10)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .buttonStyle(.plain)
                
                Spacer()
            }
            .padding(16)
            .background(Color(nsColor: .controlBackgroundColor))
        }
        .background(Color(nsColor: .textBackgroundColor))
    }
    
    private var stageTypeBadge: some View {
        let (icon, text, color): (String, String, Color) = {
            switch stage.stageType {
            case .tutorial: return ("book.fill", "튜토리얼", .blue)
            case .practice: return ("hammer.fill", "연습", .green)
            case .challenge: return ("star.fill", "도전", .orange)
            case .freePlay: return ("play.fill", "자유", .purple)
            }
        }()
        
        return Label(text, systemImage: icon)
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .cornerRadius(4)
    }
}

// MARK: - Lesson Game Play View
struct LessonGamePlayView: View {
    let stage: LessonStage
    let lesson: Lesson
    let lessonManager: LessonManager
    let onComplete: () -> Void
    let onShowConcept: (String) -> Void
    let onBack: () -> Void
    
    @StateObject private var world: WorldModel
    @StateObject private var executor: CommandExecutor
    @StateObject private var sceneManager: SceneManager
    @StateObject private var skillManager = SkillManager.shared
    @State private var code: String = ""
    @State private var showCompletion: Bool = false
    @State private var showSkillPanel: Bool = false
    
    init(stage: LessonStage, lesson: Lesson, lessonManager: LessonManager, onComplete: @escaping () -> Void, onShowConcept: @escaping (String) -> Void, onBack: @escaping () -> Void) {
        self.stage = stage
        self.lesson = lesson
        self.lessonManager = lessonManager
        self.onComplete = onComplete
        self.onShowConcept = onShowConcept
        self.onBack = onBack
        
        let w = WorldModel()
        let sm = SceneManager(world: w)
        let ex = CommandExecutor(world: w)
        ex.setSceneManager(sm)
        
        _world = StateObject(wrappedValue: w)
        _executor = StateObject(wrappedValue: ex)
        _sceneManager = StateObject(wrappedValue: sm)
    }
    
    var body: some View {
        HSplitView {
            // Left - Code Panel
            VStack(spacing: 0) {
                // Header with lesson info
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                    }
                    .buttonStyle(.borderless)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(lesson.unitNumber)단원")
                            .font(.system(size: 10))
                            .foregroundColor(.appTextSecondary)
                        Text(stage.title)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.appTextPrimary)
                    }
                    
                    Spacer()
                    
                    // Score
                    HStack(spacing: 12) {
                        Label("\(world.gemsCollected)/\(world.totalGems)", systemImage: "diamond.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.red)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color(nsColor: .controlBackgroundColor))
                
                Divider()
                
                // Goal
                HStack(spacing: 8) {
                    Image(systemName: "target")
                        .foregroundColor(.orange)
                    Text(stage.goal)
                        .font(.system(size: 13))
                        .foregroundColor(.appTextPrimary)
                    Spacer()
                }
                .padding(12)
                .background(Color.orange.opacity(0.1))
                
                // Concepts to learn (클릭하면 팝업)
                if !stage.conceptsToLearn.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "lightbulb.fill")
                            .foregroundColor(.purple)
                        Text("배울 개념:")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                        
                        ForEach(lesson.keyConcepts.filter { stage.conceptsToLearn.contains($0.id) }) { concept in
                            Button(action: { onShowConcept(concept.id) }) {
                                Text(concept.title)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(.purple)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.purple.opacity(0.1))
                                    .cornerRadius(4)
                            }
                            .buttonStyle(.plain)
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.purple.opacity(0.05))
                }
                
                Divider()
                
                // Code Editor
                TextEditor(text: $code)
                    .font(.system(size: 14, design: .monospaced))
                    .padding(8)
                    .disabled(world.isRunning)
                
                // Error
                if world.hasError {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.appError)
                        Text(world.errorMessage)
                            .font(.system(size: 12))
                            .foregroundColor(.appError)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.red.opacity(0.1))
                }
                
                Divider()
                
                // Command Bar
                HStack(spacing: 6) {
                    // 기본 명령어
                    ForEach(["moveForward()", "turnLeft()", "collectGem()"], id: \.self) { cmd in
                        Button(cmd) {
                            insertCommand(cmd)
                        }
                        .font(.system(size: 10, design: .monospaced))
                        .buttonStyle(.bordered)
                        .disabled(world.isRunning)
                    }
                    
                    // 새 명령어 (강조)
                    if let newCommands = stage.newCommands {
                        ForEach(newCommands, id: \.self) { cmd in
                            Button(cmd) {
                                insertCommand(cmd)
                            }
                            .font(.system(size: 10, design: .monospaced))
                            .buttonStyle(.borderedProminent)
                            .tint(.green)
                            .disabled(world.isRunning)
                        }
                    }
                    
                    Spacer()
                    
                    // 힌트 버튼
                    HintButton(hints: stage.hints)
                }
                .padding(10)
                .background(Color(nsColor: .windowBackgroundColor))
            }
            .frame(minWidth: 380, idealWidth: 450)
            .background(Color(nsColor: .textBackgroundColor))
            
            // Center - 3D Scene
            ZStack {
                LimitedCameraSceneView(scene: sceneManager.scene)
                
                // Controls overlay
                VStack {
                    Spacer()
                    
                    HStack {
                        Spacer()
                        
                        Button(action: runCode) {
                            Label(world.isRunning ? "중지" : "실행", systemImage: world.isRunning ? "stop.fill" : "play.fill")
                                .font(.system(size: 14, weight: .medium))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(world.isRunning ? .red : .accentColor)
                        
                        Button(action: resetWorld) {
                            Image(systemName: "arrow.counterclockwise")
                                .padding(8)
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(16)
                }
                
                // Completion overlay
                if showCompletion {
                    lessonCompletionOverlay
                }
            }
        }
        .onAppear {
            // 스테이지별 초기 코드
            code = "// \(stage.goal)\n"
        }
        .onChange(of: world.isComplete) { _, newValue in
            if newValue {
                showCompletion = true
            }
        }
    }
    
    var lessonCompletionOverlay: some View {
        VStack(spacing: 16) {
            Image(systemName: "star.fill")
                .font(.system(size: 48))
                .foregroundColor(.yellow)
            
            Text("잘했어요! 🎉")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            
            Text(stage.successCriteria)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.8))
            
            HStack(spacing: 12) {
                Button("다시 풀기") {
                    showCompletion = false
                    resetWorld()
                }
                .buttonStyle(.bordered)
                
                Button("다음으로") {
                    onComplete()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(32)
        .background(Color.black.opacity(0.75))
        .cornerRadius(16)
    }
    
    private func insertCommand(_ cmd: String) {
        if code.last == "\n" || code.isEmpty {
            code += cmd + "\n"
        } else {
            code += "\n" + cmd + "\n"
        }
    }
    
    private func runCode() {
        if world.isRunning {
            executor.stop()
        } else {
            world.reset()
            sceneManager.resetCharacterPosition()
            let expandedCode = skillManager.expandSkills(in: code)
            executor.execute(code: expandedCode)
        }
    }
    
    private func resetWorld() {
        executor.stop()
        world.reset()
        sceneManager.resetCharacterPosition()
        code = "// \(stage.goal)\n"
    }
}

// MARK: - Stage Row
struct StageRow: View {
    let stage: Stage
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Number/Check badge
                ZStack {
                    Circle()
                        .fill(stage.isCompleted ? Color.green : (isSelected ? Color.accentColor : Color.gray.opacity(0.3)))
                        .frame(width: 32, height: 32)
                    
                    if stage.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    } else if stage.isLocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.white)
                    } else {
                        Text("\(stage.number)")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(stage.title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(stage.isLocked ? .secondary : .primary)
                    
                    Text(stage.subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.secondary)
                }
            }
            .padding(10)
            .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.accentColor.opacity(0.3) : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(stage.isLocked)
        .opacity(stage.isLocked ? 0.5 : 1)
    }
}

// MARK: - Stage Preview View
struct StagePreviewView: View {
    let stage: Stage
    let onStart: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(stage.title)
                            .font(.system(size: 24, weight: .bold))
                        
                        Text(stage.subtitle)
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    if stage.isCompleted {
                        Label("완료", systemImage: "checkmark.circle.fill")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.green)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(6)
                    }
                }
                
                // Goal
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "flag.fill")
                        .foregroundColor(.orange)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("목표")
                            .font(.system(size: 13, weight: .bold))
                        Text(stage.goal)
                            .font(.system(size: 14))
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(10)
            }
            .padding(24)
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            // Description & Hints
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(stage.description)
                        .font(.system(size: 14))
                        .foregroundColor(.appTextPrimary)
                        .lineSpacing(5)
                    
                    if !stage.hints.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("힌트", systemImage: "lightbulb.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.yellow)
                            
                            ForEach(Array(stage.hints.enumerated()), id: \.0) { i, hint in
                                HStack(alignment: .top, spacing: 10) {
                                    Text("\(i + 1)")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.secondary)
                                        .frame(width: 20, height: 20)
                                        .background(Color.secondary.opacity(0.2))
                                        .cornerRadius(10)
                                    
                                    Text(hint)
                                        .font(.system(size: 13))
                                }
                            }
                        }
                        .padding(14)
                        .background(Color.yellow.opacity(0.08))
                        .cornerRadius(10)
                    }
                }
                .padding(24)
            }
            
            Divider()
            
            // Start Button
            HStack {
                Spacer()
                
                Button(action: onStart) {
                    Label(stage.isCompleted ? "다시 플레이" : "시작하기", systemImage: "play.fill")
                        .font(.system(size: 15, weight: .medium))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 10)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .buttonStyle(.plain)
                
                Spacer()
            }
            .padding(16)
            .background(Color(nsColor: .controlBackgroundColor))
        }
        .background(Color(nsColor: .textBackgroundColor))
    }
}

// MARK: - Select Stage Prompt
struct SelectStagePrompt: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "arrow.left.circle")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text("왼쪽에서 스테이지를 선택하세요")
                .font(.system(size: 16))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .textBackgroundColor))
    }
}

// MARK: - Custom Mode View
struct CustomModeView: View {
    @StateObject private var world = WorldModel()
    @StateObject private var sceneManager: SceneManager
    @State private var code: String = "// 여기에 코드를 작성하세요\nmoveForward()\n"
    @State private var gridSize: Int = 5
    @State private var showGridEditor: Bool = false
    
    init() {
        let w = WorldModel()
        _sceneManager = StateObject(wrappedValue: SceneManager(world: w))
    }
    
    var body: some View {
        HSplitView {
            // Left - Code Editor
            VStack(spacing: 0) {
                // Header
                HStack {
                    Label("커스텀 모드", systemImage: "pencil")
                        .font(.system(size: 14, weight: .bold))
                    
                    Spacer()
                    
                    Button(action: { showGridEditor.toggle() }) {
                        Label("월드 편집", systemImage: "square.grid.3x3")
                            .font(.system(size: 12))
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(nsColor: .controlBackgroundColor))
                
                Divider()
                
                // Code Editor
                TextEditor(text: $code)
                    .font(.system(size: 14, design: .monospaced))
                    .padding(8)
                
                Divider()
                
                // Command Bar
                HStack(spacing: 8) {
                    ForEach(["moveForward()", "turnLeft()", "collectGem()", "toggleSwitch()"], id: \.self) { cmd in
                        Button(cmd) {
                            code += cmd + "\n"
                        }
                        .font(.system(size: 11, design: .monospaced))
                        .buttonStyle(.bordered)
                    }
                    
                    Spacer()
                    
                    Button(action: {}) {
                        Label("실행", systemImage: "play.fill")
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(12)
                .background(Color(nsColor: .windowBackgroundColor))
            }
            .frame(minWidth: 350, idealWidth: 450)
            .background(Color(nsColor: .textBackgroundColor))
            
            // Right - 3D View
            ZStack {
                LimitedCameraSceneView(scene: sceneManager.scene)
                
                // Overlay controls
                VStack {
                    Spacer()
                    
                    HStack {
                        Spacer()
                        
                        Button(action: {}) {
                            Image(systemName: "arrow.counterclockwise")
                                .padding(10)
                        }
                        .buttonStyle(.bordered)
                        .padding()
                    }
                }
            }
        }
    }
}

// MARK: - Game Play View (wrapper)
struct GamePlayView: View {
    let stage: Stage
    let onComplete: () -> Void
    let onBack: () -> Void
    
    @StateObject private var world: WorldModel
    @StateObject private var executor: CommandExecutor
    @StateObject private var sceneManager: SceneManager
    @StateObject private var skillManager = SkillManager.shared
    @State private var code: String = "moveForward()\n"
    @State private var showCompletion: Bool = false
    @State private var showSkillPanel: Bool = false
    
    init(stage: Stage, onComplete: @escaping () -> Void, onBack: @escaping () -> Void) {
        self.stage = stage
        self.onComplete = onComplete
        self.onBack = onBack
        
        let w = WorldModel()
        let sm = SceneManager(world: w)
        let ex = CommandExecutor(world: w)
        ex.setSceneManager(sm)
        
        _world = StateObject(wrappedValue: w)
        _executor = StateObject(wrappedValue: ex)
        _sceneManager = StateObject(wrappedValue: sm)
    }
    
    var body: some View {
        HSplitView {
            // Left - Code Panel
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                    }
                    .buttonStyle(.borderless)
                    
                    Text(stage.title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.appTextPrimary)

                    Spacer()
                    
                    // Score
                    HStack(spacing: 12) {
                        Label("\(world.gemsCollected)/\(world.totalGems)", systemImage: "diamond.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.red)
                        
                        if world.totalSwitches > 0 {
                            Label("\(world.switchesActivated)/\(world.totalSwitches)", systemImage: "switch.2")
                                .font(.system(size: 12))
                                .foregroundColor(.green)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color(nsColor: .controlBackgroundColor))
                
                Divider()
                
                // Goal
                HStack(spacing: 8) {
                    Image(systemName: "flag.fill")
                        .foregroundColor(.orange)
                    Text(stage.goal)
                        .font(.system(size: 13))
                        .foregroundColor(.appTextPrimary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.orange.opacity(0.1))
                
                Divider()
                
                // Code Editor
                TextEditor(text: $code)
                    .font(.system(size: 14, design: .monospaced))
                    .padding(8)
                    .disabled(world.isRunning)
                
                // Error
                if world.hasError {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.appError)
                        Text(world.errorMessage)
                            .font(.system(size: 12))
                            .foregroundColor(.appError)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.red.opacity(0.1))
                }
                
                Divider()
                
                // Command Bar + Skills Toggle
                HStack(spacing: 6) {
                    ForEach(["moveForward()", "turnLeft()", "collectGem()", "toggleSwitch()"], id: \.self) { cmd in
                        Button(cmd) {
                            insertCommand(cmd)
                        }
                        .font(.system(size: 10, design: .monospaced))
                        .buttonStyle(.bordered)
                        .disabled(world.isRunning)
                    }
                    
                    Spacer()
                    
                    Button(action: { showSkillPanel.toggle() }) {
                        Label("스킬", systemImage: "sparkles")
                            .font(.system(size: 11))
                    }
                    .buttonStyle(.bordered)
                    .tint(showSkillPanel ? .purple : nil)
                }
                .padding(10)
                .background(Color(nsColor: .windowBackgroundColor))
            }
            .frame(minWidth: 350, idealWidth: 420)
            .background(Color(nsColor: .textBackgroundColor))
            
            // Center - 3D Scene
            ZStack {
                LimitedCameraSceneView(scene: sceneManager.scene)
                
                // Controls overlay
                VStack {
                    Spacer()
                    
                    HStack {
                        Spacer()
                        
                        // Run button
                        Button(action: runCode) {
                            Label(world.isRunning ? "중지" : "실행", systemImage: world.isRunning ? "stop.fill" : "play.fill")
                                .font(.system(size: 14, weight: .medium))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(world.isRunning ? .red : .accentColor)
                        
                        Button(action: resetWorld) {
                            Image(systemName: "arrow.counterclockwise")
                                .padding(8)
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(16)
                }
                
                // Completion overlay
                if showCompletion {
                    completionOverlay
                }
            }
            
            // Right - Skills Panel
            if showSkillPanel {
                SkillsPaletteView { skill in
                    insertCommand(skill.callCode)
                }
                .frame(minWidth: 200, idealWidth: 240, maxWidth: 280)
            }
        }
        .onChange(of: world.isComplete) { _, newValue in
            if newValue {
                showCompletion = true
            }
        }
    }
    
    var completionOverlay: some View {
        VStack(spacing: 16) {
            Image(systemName: "star.fill")
                .font(.system(size: 48))
                .foregroundColor(.yellow)
            
            Text("축하합니다! 🎉")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            
            HStack(spacing: 12) {
                Button("다시 풀기") {
                    showCompletion = false
                    resetWorld()
                }
                .buttonStyle(.bordered)
                
                Button("완료") {
                    onComplete()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(32)
        .background(Color.black.opacity(0.75))
        .cornerRadius(16)
    }
    
    private func insertCommand(_ cmd: String) {
        if code.last == "\n" || code.isEmpty {
            code += cmd + "\n"
        } else {
            code += "\n" + cmd + "\n"
        }
    }
    
    private func runCode() {
        if world.isRunning {
            executor.stop()
        } else {
            world.reset()
            sceneManager.resetCharacterPosition()
            // 스킬을 실제 코드로 확장
            let expandedCode = skillManager.expandSkills(in: code)
            executor.execute(code: expandedCode)
        }
    }
    
    private func resetWorld() {
        executor.stop()
        world.reset()
        sceneManager.resetCharacterPosition()
        code = "moveForward()\n"
    }
}

// MARK: - Limited Camera SceneView
struct LimitedCameraSceneView: NSViewRepresentable {
    let scene: SCNScene
    
    func makeNSView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.scene = scene
        scnView.allowsCameraControl = true
        scnView.autoenablesDefaultLighting = true
        scnView.backgroundColor = NSColor(red: 0.75, green: 0.88, blue: 0.95, alpha: 1.0)
        scnView.isJitteringEnabled = false
        scnView.isTemporalAntialiasingEnabled = false

        // 카메라 컨트롤러 설정 - 수직 각도 제한 (위에서만 내려다보게)
        let cameraController = scnView.defaultCameraController
        cameraController.minimumVerticalAngle = 20   // 최소 20도 위에서
        cameraController.maximumVerticalAngle = 89   // 최대 거의 수직
        cameraController.interactionMode = .orbitTurntable
        
        return scnView
    }
    
    func updateNSView(_ nsView: SCNView, context: Context) {
        nsView.scene = scene
    }
}

#Preview {
    MainView()
        .frame(width: 1400, height: 900)
}
