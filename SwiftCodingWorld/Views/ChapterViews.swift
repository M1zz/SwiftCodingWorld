import SwiftUI
import SceneKit

// MARK: - Episode List Panel (간소화된 왼쪽 패널 - 에피소드만)
struct EpisodeListPanel: View {
    let chapter: Chapter
    @ObservedObject var chapterManager: ChapterManager
    @Binding var selectedEpisode: Episode?
    @Binding var showingGame: Bool
    let chapterColor: Color
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "list.bullet")
                    .foregroundColor(chapterColor)
                Text("에피소드")
                    .font(.system(size: 14, weight: .bold))
                Spacer()
                Text("\(chapter.completedEpisodes)/\(chapter.totalEpisodes)")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            // Episode List
            ScrollView {
                VStack(spacing: 6) {
                    ForEach(chapter.episodes) { episode in
                        EpisodeRow(
                            episode: episode,
                            isCompleted: chapterManager.isEpisodeCompleted(episode.id),
                            isSelected: selectedEpisode?.id == episode.id,
                            onSelect: {
                                if !episode.isLocked {
                                    selectedEpisode = episode
                                    showingGame = false
                                }
                            }
                        )
                    }
                }
                .padding(10)
            }
        }
        .background(Color(nsColor: .textBackgroundColor))
    }
}

// MARK: - Chapter List Panel (기존 - 참고용)
struct ChapterListPanel: View {
    @ObservedObject var chapterManager: ChapterManager
    @Binding var selectedChapter: Chapter?
    @Binding var selectedEpisode: Episode?
    @Binding var showingGame: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "book.fill")
                    .foregroundColor(.accentColor)
                Text("이야기")
                    .font(.system(size: 15, weight: .bold))
                Spacer()
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            // Chapter List
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(chapterManager.chapters) { chapter in
                        ChapterCard(
                            chapter: chapter,
                            isSelected: selectedChapter?.id == chapter.id,
                            onSelect: {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedChapter = chapter
                                    selectedEpisode = nil
                                    showingGame = false
                                }
                            }
                        )
                        
                        // 선택된 챕터의 에피소드 목록
                        if selectedChapter?.id == chapter.id {
                            VStack(spacing: 4) {
                                ForEach(chapter.episodes) { episode in
                                    EpisodeRow(
                                        episode: episode,
                                        isCompleted: chapterManager.isEpisodeCompleted(episode.id),
                                        isSelected: selectedEpisode?.id == episode.id,
                                        onSelect: {
                                            if !episode.isLocked {
                                                selectedEpisode = episode
                                                showingGame = false
                                            }
                                        }
                                    )
                                }
                            }
                            .padding(.leading, 16)
                            .padding(.trailing, 8)
                            .padding(.bottom, 8)
                        }
                    }
                }
                .padding()
            }
        }
    }
}

// MARK: - Chapter Card
struct ChapterCard: View {
    let chapter: Chapter
    let isSelected: Bool
    let onSelect: () -> Void
    
    var chapterColor: Color {
        switch chapter.color {
        case "green": return .green
        case "blue": return .blue
        case "purple": return .purple
        case "orange": return .orange
        case "red": return .red
        default: return .accentColor
        }
    }
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                // Icon
                ZStack {
                    Circle()
                        .fill(chapterColor.opacity(0.15))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: chapter.icon)
                        .font(.system(size: 18))
                        .foregroundColor(chapterColor)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        if chapter.type == .prologue {
                            Text("튜토리얼")
                                .font(.caption)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.green.opacity(0.2))
                                .foregroundColor(.green)
                                .cornerRadius(4)
                        } else {
                            Text("챕터 \(chapter.number)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Text(chapter.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(chapter.subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Progress
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(chapter.completedEpisodes)/\(chapter.totalEpisodes)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    ProgressView(value: chapter.progress)
                        .frame(width: 50)
                        .tint(chapterColor)
                }
                
                Image(systemName: isSelected ? "chevron.down" : "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(12)
            .background(isSelected ? chapterColor.opacity(0.1) : Color(nsColor: .controlBackgroundColor))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? chapterColor.opacity(0.5) : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Episode Row
struct EpisodeRow: View {
    let episode: Episode
    let isCompleted: Bool
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 10) {
                // Status Icon
                ZStack {
                    Circle()
                        .fill(statusColor.opacity(0.15))
                        .frame(width: 28, height: 28)
                    
                    if episode.isLocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.gray)
                    } else if isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.green)
                    } else {
                        Text("\(episode.number)")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.accentColor)
                    }
                }
                
                // Title
                VStack(alignment: .leading, spacing: 2) {
                    Text(episode.title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(episode.isLocked ? .secondary : .primary)
                    
                    if !episode.newCommands.isEmpty {
                        Text(episode.newCommands.joined(separator: ", "))
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(.orange)
                    }
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "play.fill")
                        .font(.caption)
                        .foregroundColor(.accentColor)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
        .disabled(episode.isLocked)
        .opacity(episode.isLocked ? 0.5 : 1)
    }
    
    var statusColor: Color {
        if episode.isLocked { return .gray }
        if isCompleted { return .green }
        return .accentColor
    }
}

// MARK: - Episode Preview View
struct EpisodePreviewView: View {
    let episode: Episode
    let chapter: Chapter
    let onStart: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(chapter.type == .prologue ? "프롤로그" : (chapter.type == .epilogue ? "에필로그" : "챕터 \(chapter.number)"))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("•")
                            .foregroundColor(.secondary)
                        
                        Text("에피소드 \(episode.number)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Text(episode.title)
                        .font(.largeTitle.bold())
                    
                    Text(episode.subtitle)
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                
                Divider()
                
                // Story
                VStack(alignment: .leading, spacing: 12) {
                    Label("스토리", systemImage: "book")
                        .font(.headline)
                    
                    Text(episode.story)
                        .font(.body)
                        .lineSpacing(4)
                        .padding()
                        .background(Color(nsColor: .textBackgroundColor))
                        .cornerRadius(12)
                }
                
                // Dialogue Preview (if exists)
                if let dialogue = episode.dialogue, !dialogue.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("대화", systemImage: "bubble.left.and.bubble.right")
                            .font(.headline)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(dialogue.prefix(3)) { line in
                                HStack(alignment: .top, spacing: 8) {
                                    Text(line.speaker)
                                        .font(.caption.bold())
                                        .foregroundColor(.accentColor)
                                        .frame(width: 50, alignment: .leading)
                                    
                                    Text(line.text)
                                        .font(.body)
                                }
                            }
                            
                            if dialogue.count > 3 {
                                Text("...")
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding()
                        .background(Color.accentColor.opacity(0.05))
                        .cornerRadius(12)
                    }
                }
                
                // Goal
                VStack(alignment: .leading, spacing: 12) {
                    Label("목표", systemImage: "target")
                        .font(.headline)
                    
                    Text(episode.goal)
                        .font(.body)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(12)
                }
                
                // New Commands
                if !episode.newCommands.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("새로운 명령어", systemImage: "terminal")
                            .font(.headline)
                        
                        HStack(spacing: 8) {
                            ForEach(episode.newCommands, id: \.self) { cmd in
                                Text(cmd)
                                    .font(.system(size: 13, design: .monospaced))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color.orange.opacity(0.15))
                                    .foregroundColor(.orange)
                                    .cornerRadius(6)
                            }
                        }
                    }
                }
                
                Spacer()
                
                // Start Button
                HStack {
                    Spacer()
                    
                    Button(action: onStart) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("시작하기")
                                .font(.headline)
                        }
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    
                    Spacer()
                }
            }
            .padding(32)
        }
    }
}

// MARK: - Episode Game Play View
struct EpisodeGamePlayView: View {
    let episode: Episode
    let chapter: Chapter
    @ObservedObject var chapterManager: ChapterManager
    let onComplete: () -> Void
    let onBack: () -> Void
    let onNextEpisode: (Episode) -> Void  // 다음 에피소드로 이동
    
    @StateObject private var world: WorldModel
    @StateObject private var executor: CommandExecutor
    @StateObject private var sceneManager: SceneManager
    @StateObject private var blockProgram = BlockProgram()
    @StateObject private var customBlockStore = CustomBlockStore()
    
    @State private var isRunning: Bool = false
    @State private var showSuccess: Bool = false
    
    // 다음 에피소드 계산
    var nextEpisode: Episode? {
        guard let currentIndex = chapter.episodes.firstIndex(where: { $0.id == episode.id }) else {
            return nil
        }
        let nextIndex = currentIndex + 1
        if nextIndex < chapter.episodes.count {
            return chapter.episodes[nextIndex]
        }
        return nil
    }
    @State private var showDialogue: Bool = true
    @State private var currentDialogueIndex: Int = 0
    @State private var showHints: Bool = false
    @State private var showEpisodeInfo: Bool = false
    @State private var showCustomBlockEditor: Bool = false
    @State private var showFlashback: Bool = false
    @State private var flashbackTexts: [String] = []
    
    // 에피소드에서 사용 가능한 블록 결정 (점진적 해금)
    var availableBlocks: [BlockKind] {
        // 프롤로그: 에피소드별 세밀 조정
        if chapter.id == "prologue" {
            switch episode.id {
            case "prologue-1":
                // EP1: 첫 발걸음 - moveForward만
                return [.moveForward]
                
            case "prologue-2":
                // EP2: 코어 조각 - collectGem 추가
                return [.moveForward, .collectGem]
                
            case "prologue-3":
                // EP3: 방향 전환 - turnLeft, turnRight 추가
                return [.moveForward, .turnLeft, .turnRight, .collectGem]
                
            case "prologue-4":
                // EP4: 스위치 - toggleSwitch 추가
                return [.moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch]
                
            case "prologue-5":
                // EP5: 반복 - repeatTimes 추가
                return [.moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch, .repeatTimes]
                
            case "prologue-6":
                // EP6: 조건 - ifThen 추가
                return [.moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch, .repeatTimes, .ifThen]
                
            case "prologue-7":
                // EP7: 커스텀 블록 - 모든 기본 블록 (커스텀 블록 만들기 강조)
                return [.moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch, .repeatTimes, .ifThen]
                
            case "prologue-8":
                // EP8: 종합 - 모든 기본 블록 + ifElse
                return [.moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch, .repeatTimes, .ifThen, .ifElse]
                
            default:
                return [.moveForward, .turnLeft, .turnRight, .collectGem]
            }
        }
        
        // 다른 챕터: 챕터 기반 해금
        var kinds: [BlockKind] = [.moveForward, .turnLeft, .turnRight, .collectGem, .toggleSwitch]
        
        // 챕터 2+: 반복문
        if chapter.number >= 2 {
            kinds.append(contentsOf: [.repeatTimes, .repeatWhile])
        }
        
        // 챕터 3+: 조건문
        if chapter.number >= 3 {
            kinds.append(contentsOf: [.ifThen, .ifElse])
        }
        
        // 챕터 4+: 변수
        if chapter.number >= 4 {
            kinds.append(contentsOf: [.setVariable, .changeVariable])
        }
        
        // 챕터 5+: 함수
        if chapter.number >= 5 {
            kinds.append(contentsOf: [.defineFunction, .callFunction])
        }
        
        // 챕터 6+: 고급 제어
        if chapter.number >= 6 {
            kinds.append(contentsOf: [.repeatForever, .breakLoop])
        }
        
        // 챕터 7+: 유틸리티
        if chapter.number >= 7 {
            kinds.append(contentsOf: [.wait, .say, .printMessage])
        }
        
        return kinds
    }
    
    init(episode: Episode, chapter: Chapter, chapterManager: ChapterManager, onComplete: @escaping () -> Void, onBack: @escaping () -> Void, onNextEpisode: @escaping (Episode) -> Void) {
        self.episode = episode
        self.chapter = chapter
        self.chapterManager = chapterManager
        self.onComplete = onComplete
        self.onBack = onBack
        self.onNextEpisode = onNextEpisode
        
        let level = episode.toLevelDefinition()
        let w = WorldModel(level: level)
        w.showcaseMode = episode.showcaseMode  // 🛠️ 쇼케이스 모드 전달
        w.groundTypeMap = episode.groundTypes  // 🎨 커스텀 바닥 타입 맵 전달
        let sm = SceneManager(world: w)
        let ex = CommandExecutor(world: w)
        ex.setSceneManager(sm)
        
        _world = StateObject(wrappedValue: w)
        _executor = StateObject(wrappedValue: ex)
        _sceneManager = StateObject(wrappedValue: sm)
    }
    
    var body: some View {
        HSplitView {
            // Left - Block Editor
            VStack(spacing: 0) {
                // Header (컴팩트)
                HStack(spacing: 12) {
                    // 타이틀 + 목표
                    VStack(alignment: .leading, spacing: 2) {
                        Text(episode.title)
                            .font(.system(size: 14, weight: .bold))
                        
                        Text(episode.goal)
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    // 수집 현황
                    HStack(spacing: 8) {
                        Label("\(world.gemsCollected)/\(world.totalGems)", systemImage: "diamond.fill")
                            .font(.system(size: 11))
                            .foregroundColor(.red)
                        
                        if world.totalSwitches > 0 {
                            Label("\(world.switchesActivated)/\(world.totalSwitches)", systemImage: "switch.2")
                                .font(.system(size: 11))
                                .foregroundColor(.green)
                        }
                    }
                    
                    Divider()
                        .frame(height: 20)
                    
                    // 에피소드 정보 버튼
                    Button {
                        showEpisodeInfo = true
                    } label: {
                        Image(systemName: "book.closed")
                            .foregroundColor(.primary)
                    }
                    .buttonStyle(.borderless)
                    .help("에피소드 정보")
                    
                    Button {
                        showHints.toggle()
                    } label: {
                        Image(systemName: showHints ? "lightbulb.fill" : "lightbulb")
                            .foregroundColor(showHints ? .yellow : .primary)
                    }
                    .buttonStyle(.borderless)
                    .help("힌트 보기")
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(nsColor: .controlBackgroundColor))
                
                // Hints (collapsible) - 컴팩트
                if showHints && !episode.hints.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(episode.hints.enumerated()), id: \.offset) { idx, hint in
                            HStack(alignment: .top, spacing: 6) {
                                Text("💡")
                                    .font(.system(size: 10))
                                Text(hint)
                                    .font(.system(size: 11))
                                    .foregroundColor(.primary.opacity(0.8))
                            }
                        }
                    }
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.yellow.opacity(0.1))
                }
                
                Divider()
                
                // Block Editor V2 (드래그앤드롭 지원 + 커스텀 블록)
                BlockEditorV2(
                    program: blockProgram,
                    availableBlocks: availableBlocks,
                    isRunning: isRunning,
                    customBlockStore: customBlockStore,
                    onCreateCustomBlock: { showCustomBlockEditor = true }
                )
                .frame(maxHeight: .infinity)
                .layoutPriority(1)
                
                Divider()
                
                // Controls
                HStack {
                    Button {
                        world.reset()
                        sceneManager.resetCharacterPosition()
                        blockProgram.clear()
                    } label: {
                        Label("초기화", systemImage: "arrow.counterclockwise")
                    }
                    .buttonStyle(.bordered)
                    
                    Spacer()
                    
                    // 블록 수 표시
                    if !blockProgram.blocks.isEmpty {
                        Text("\(countBlocks(blockProgram.blocks))개 블록")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button {
                        runCode()
                    } label: {
                        Label(isRunning ? "실행 중..." : "실행", systemImage: isRunning ? "stop.fill" : "play.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(isRunning ? .orange : .accentColor)
                    .disabled(isRunning || blockProgram.blocks.isEmpty)
                }
                .padding()
                .background(Color(nsColor: .windowBackgroundColor))
            }
            .frame(minWidth: 380, idealWidth: 450, maxHeight: .infinity)
            
            // Right - 3D View
            ZStack {
                LimitedCameraSceneView(scene: sceneManager.scene)
                
                // Flashback Overlay (비전 효과)
                if showFlashback {
                    FlashbackOverlay(
                        texts: flashbackTexts,
                        onComplete: {
                            showFlashback = false
                            // 플래시백 후 다음 대화로
                            if let dialogue = episode.dialogue, currentDialogueIndex < dialogue.count - 1 {
                                currentDialogueIndex += 1
                            } else {
                                showDialogue = false
                            }
                        }
                    )
                }
                
                // Dialogue Overlay
                if showDialogue && !showFlashback, let dialogue = episode.dialogue, currentDialogueIndex < dialogue.count {
                    VStack {
                        Spacer()
                        
                        // EP 0-7에서 플래시백 트리거 체크
                        let currentLine = dialogue[currentDialogueIndex]
                        let isFlashbackLine = episode.id == "prologue-7" && currentLine.text == "...!"
                        
                        EnhancedDialogueBox(
                            line: currentLine,
                            onNext: {
                                // EP 0-7: "...!" 대화에서 플래시백 트리거
                                if episode.id == "prologue-7" && currentLine.text == "...!" {
                                    flashbackTexts = [
                                        "무너지는 건물...",
                                        "도망치는 사람들...",
                                        "비명... 빛... 그리고...",
                                        "... 어둠."
                                    ]
                                    showFlashback = true
                                } else if currentDialogueIndex < dialogue.count - 1 {
                                    currentDialogueIndex += 1
                                } else {
                                    showDialogue = false
                                }
                            },
                            onSkip: {
                                showDialogue = false
                            },
                            isFlashbackTrigger: isFlashbackLine
                        )
                        .padding()
                    }
                }
                
                // Success Overlay
                if showSuccess {
                    EpisodeCompleteOverlay(
                        episode: episode,
                        chapter: chapter,
                        nextEpisode: nextEpisode,
                        onClose: {
                            onComplete()
                        },
                        onNextEpisode: {
                            if let next = nextEpisode {
                                showSuccess = false
                                onNextEpisode(next)
                            }
                        }
                    )
                }
                
                // Error Overlay (3초 후 자동 사라짐)
                if world.hasError {
                    VStack {
                        Spacer()
                        
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.white)
                            Text(world.errorMessage)
                                .font(.system(size: 13))
                        }
                        .padding()
                        .background(Color.red.opacity(0.9))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                withAnimation {
                                    world.clearError()
                                }
                            }
                        }
                    }
                    .animation(.easeInOut, value: world.hasError)
                }
            }
        }
        .sheet(isPresented: $showEpisodeInfo) {
            EpisodeInfoSheet(episode: episode, chapter: chapter)
        }
        .sheet(isPresented: $showCustomBlockEditor) {
            CustomBlockEditorView(store: customBlockStore)
        }
    }
    
    private func runCode() {
        isRunning = true
        world.reset()
        sceneManager.resetCharacterPosition()
        
        // 블록 프로그램 직접 실행 (텍스트 변환 없이)
        print("Executing \(blockProgram.blocks.count) blocks directly")
        executor.executeBlocks(program: blockProgram)
        
        // 실행 완료 감시
        Task {
            // 실행이 끝날 때까지 대기
            while world.isRunning {
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
            
            await MainActor.run {
                isRunning = false
                if world.isComplete {
                    // 성공!
                    chapterManager.completeEpisode(episode.id)
                    showSuccess = true
                }
            }
        }
    }
    
    // 블록 수 (재귀적으로) 세기
    private func countBlocks(_ blocks: [CommandBlock]) -> Int {
        var count = blocks.count
        for block in blocks {
            count += countBlocks(block.children)
            count += countBlocks(block.elseChildren)
        }
        return count
    }
}

// MARK: - Dialogue Box
struct DialogueBox: View {
    let line: DialogueLine
    let onNext: () -> Void
    let onSkip: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(line.speaker)
                    .font(.headline)
                    .foregroundColor(.accentColor)
                
                Spacer()
                
                Button("건너뛰기") {
                    onSkip()
                }
                .font(.caption)
                .buttonStyle(.borderless)
            }
            
            Text(line.text)
                .font(.body)
            
            HStack {
                Spacer()
                Button("다음") {
                    onNext()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(Color(nsColor: .windowBackgroundColor).opacity(0.95))
        .cornerRadius(12)
        .shadow(radius: 10)
        .frame(maxWidth: 400)
    }
}

// MARK: - Episode Complete Overlay
struct EpisodeCompleteOverlay: View {
    let episode: Episode
    let chapter: Chapter
    let nextEpisode: Episode?
    let onClose: () -> Void
    let onNextEpisode: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
            
            VStack(spacing: 24) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.green)
                
                Text("에피소드 완료!")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                
                Text("\"\(episode.title)\"")
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.8))
                
                if !episode.conceptsToLearn.isEmpty {
                    VStack(spacing: 8) {
                        Text("배운 것:")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.6))
                        
                        HStack {
                            ForEach(episode.conceptsToLearn, id: \.self) { concept in
                                Text(concept)
                                    .font(.caption)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Color.white.opacity(0.2))
                                    .cornerRadius(12)
                                    .foregroundColor(.white)
                            }
                        }
                    }
                }
                
                HStack(spacing: 16) {
                    Button("목록으로") {
                        onClose()
                    }
                    .buttonStyle(.bordered)
                    .foregroundColor(.white)
                    
                    if let next = nextEpisode {
                        Button("다음 에피소드: \(next.title)") {
                            onNextEpisode()
                        }
                        .buttonStyle(.borderedProminent)
                    } else {
                        Text("🎉 챕터 완료!")
                            .font(.headline)
                            .foregroundColor(.yellow)
                    }
                }
                .controlSize(.large)
            }
            .padding(48)
        }
    }
}

// MARK: - Select Chapter Prompt
struct SelectChapterPrompt: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.closed")
                .font(.system(size: 48))
                .foregroundColor(.secondary.opacity(0.5))
            
            Text("챕터를 선택하세요")
                .font(.title2)
                .foregroundColor(.secondary)
            
            Text("왼쪽 목록에서 챕터와 에피소드를 선택하면\n게임을 시작할 수 있습니다")
                .font(.subheadline)
                .foregroundColor(.secondary.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Episode Info Sheet (에피소드 정보 시트)
struct EpisodeInfoSheet: View {
    let episode: Episode
    let chapter: Chapter
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("에피소드 정보")
                    .font(.headline)
                Spacer()
                Button("닫기") {
                    dismiss()
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Episode Title
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(chapter.type == .prologue ? "프롤로그" : (chapter.type == .epilogue ? "에필로그" : "챕터 \(chapter.number)"))
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Text("•")
                                .foregroundColor(.secondary)
                            
                            Text("에피소드 \(episode.number)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Text(episode.title)
                            .font(.largeTitle.bold())
                        
                        Text(episode.subtitle)
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                    
                    Divider()
                    
                    // Story
                    VStack(alignment: .leading, spacing: 12) {
                        Label("스토리", systemImage: "book")
                            .font(.headline)
                        
                        Text(episode.story)
                            .font(.body)
                            .lineSpacing(4)
                            .padding()
                            .background(Color(nsColor: .textBackgroundColor))
                            .cornerRadius(12)
                    }
                    
                    // Dialogue Preview
                    if let dialogue = episode.dialogue, !dialogue.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("대화", systemImage: "bubble.left.and.bubble.right")
                                .font(.headline)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(dialogue.prefix(5)) { line in
                                    HStack(alignment: .top, spacing: 8) {
                                        Text(line.speaker)
                                            .font(.caption.bold())
                                            .foregroundColor(.accentColor)
                                            .frame(width: 60, alignment: .leading)
                                        
                                        Text(line.text)
                                            .font(.body)
                                    }
                                }
                                
                                if dialogue.count > 5 {
                                    Text("... 외 \(dialogue.count - 5)개")
                                        .foregroundColor(.secondary)
                                        .font(.caption)
                                }
                            }
                            .padding()
                            .background(Color.accentColor.opacity(0.05))
                            .cornerRadius(12)
                        }
                    }
                    
                    // Goal
                    VStack(alignment: .leading, spacing: 12) {
                        Label("목표", systemImage: "target")
                            .font(.headline)
                        
                        Text(episode.goal)
                            .font(.body)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(12)
                    }
                    
                    // New Commands
                    if !episode.newCommands.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("새로운 명령어", systemImage: "terminal")
                                .font(.headline)
                            
                            HStack(spacing: 8) {
                                ForEach(episode.newCommands, id: \.self) { cmd in
                                    Text(cmd)
                                        .font(.system(size: 13, design: .monospaced))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.orange.opacity(0.15))
                                        .foregroundColor(.orange)
                                        .cornerRadius(6)
                                }
                            }
                        }
                    }
                    
                    // Hints
                    if !episode.hints.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("힌트", systemImage: "lightbulb")
                                .font(.headline)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(Array(episode.hints.enumerated()), id: \.offset) { idx, hint in
                                    HStack(alignment: .top, spacing: 8) {
                                        Text("💡")
                                        Text(hint)
                                            .font(.body)
                                    }
                                }
                            }
                            .padding()
                            .background(Color.yellow.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                    
                    // Concepts to Learn
                    if !episode.conceptsToLearn.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("배울 개념", systemImage: "graduationcap")
                                .font(.headline)
                            
                            HStack(spacing: 8) {
                                ForEach(episode.conceptsToLearn, id: \.self) { concept in
                                    Text(concept)
                                        .font(.system(size: 13))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.purple.opacity(0.15))
                                        .foregroundColor(.purple)
                                        .cornerRadius(6)
                                }
                            }
                        }
                    }
                }
                .padding(32)
            }
        }
        .frame(minWidth: 500, minHeight: 400)
        .frame(idealWidth: 600, idealHeight: 600)
    }
}

// MARK: - Flashback Overlay (EP 0-7 비전 효과)
struct FlashbackOverlay: View {
    let texts: [String]
    let onComplete: () -> Void
    
    @State private var phase: Int = 0
    @State private var opacity: Double = 0
    @State private var textOpacity: Double = 0
    @State private var glitchOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // 배경 - 번쩍이는 효과
            Color.white
                .opacity(opacity * 0.8)
            
            // 검은 플래시
            Color.black
                .opacity(phase % 2 == 1 ? 0.6 : 0)
            
            // 비전 텍스트
            VStack(spacing: 20) {
                ForEach(Array(texts.enumerated()), id: \.offset) { index, text in
                    if phase >= index {
                        Text(text)
                            .font(.system(size: 18, weight: .medium, design: .serif))
                            .foregroundColor(.white)
                            .shadow(color: .cyan, radius: 10)
                            .shadow(color: .cyan, radius: 20)
                            .opacity(textOpacity)
                            .offset(x: glitchOffset * CGFloat(index % 2 == 0 ? 1 : -1))
                    }
                }
            }
            .multilineTextAlignment(.center)
            .padding(40)
            
            // 글리치 라인
            if phase > 0 {
                VStack(spacing: 0) {
                    ForEach(0..<8, id: \.self) { i in
                        Rectangle()
                            .fill(Color.cyan.opacity(Double.random(in: 0.1...0.3)))
                            .frame(height: CGFloat.random(in: 1...3))
                            .offset(x: CGFloat.random(in: -50...50))
                    }
                }
                .opacity(0.5)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            runFlashbackSequence()
        }
    }
    
    private func runFlashbackSequence() {
        // Phase 1: 하얀 번쩍임
        withAnimation(.easeIn(duration: 0.15)) {
            opacity = 1.0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeOut(duration: 0.3)) {
                opacity = 0.3
            }
            
            // 텍스트 표시
            withAnimation(.easeIn(duration: 0.5)) {
                textOpacity = 1.0
                phase = texts.count
            }
            
            // 글리치 효과
            startGlitchEffect()
        }
        
        // Phase 2: 텍스트 유지
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            // Phase 3: 페이드 아웃
            withAnimation(.easeOut(duration: 0.8)) {
                textOpacity = 0
                opacity = 0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                onComplete()
            }
        }
    }
    
    private func startGlitchEffect() {
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            if textOpacity < 0.1 {
                timer.invalidate()
                return
            }
            glitchOffset = CGFloat.random(in: -2...2)
        }
    }
}

// MARK: - Enhanced Dialogue Box (플래시백 지원)
struct EnhancedDialogueBox: View {
    let line: DialogueLine
    let onNext: () -> Void
    let onSkip: () -> Void
    let isFlashbackTrigger: Bool
    
    @State private var typewriterText: String = ""
    @State private var isTyping: Bool = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 화자
            HStack {
                if line.speaker.isEmpty {
                    Text("???")
                        .font(.headline)
                        .foregroundColor(.gray)
                } else {
                    Text(line.speaker)
                        .font(.headline)
                        .foregroundColor(speakerColor)
                }
                
                Spacer()
                
                Button("건너뛰기") {
                    onSkip()
                }
                .font(.caption)
                .buttonStyle(.borderless)
            }
            
            // 대사 (타자 효과)
            Text(typewriterText)
                .font(.body)
                .foregroundColor(isFlashbackTrigger ? .cyan : .primary)
                .shadow(color: isFlashbackTrigger ? .cyan.opacity(0.5) : .clear, radius: 5)
                .onAppear {
                    startTypewriter()
                }
            
            HStack {
                // 플래시백 인디케이터
                if isFlashbackTrigger {
                    HStack(spacing: 4) {
                        Image(systemName: "eye.trianglebadge.exclamationmark")
                            .foregroundColor(.cyan)
                        Text("비전")
                            .font(.caption)
                            .foregroundColor(.cyan)
                    }
                }
                
                Spacer()
                
                Button(isTyping ? "스킵" : "다음") {
                    if isTyping {
                        typewriterText = line.text
                        isTyping = false
                    } else {
                        onNext()
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(
            Group {
                if isFlashbackTrigger {
                    Color(nsColor: .windowBackgroundColor).opacity(0.95)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.cyan.opacity(0.5), lineWidth: 1)
                        )
                } else {
                    Color(nsColor: .windowBackgroundColor).opacity(0.95)
                }
            }
        )
        .cornerRadius(12)
        .shadow(radius: 10)
        .frame(maxWidth: 450)
    }
    
    var speakerColor: Color {
        switch line.speaker {
        case "바이트": return .cyan
        case "???": return .gray
        default: return .accentColor
        }
    }
    
    private func startTypewriter() {
        typewriterText = ""
        isTyping = true
        
        let characters = Array(line.text)
        var index = 0
        
        Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { timer in
            if index < characters.count {
                typewriterText += String(characters[index])
                index += 1
            } else {
                timer.invalidate()
                isTyping = false
            }
        }
    }
}
