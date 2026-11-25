import SwiftUI
import SceneKit

// MARK: - Coding World Game View
struct CodingWorldGameView: View {
    let stage: Stage
    let onComplete: () -> Void
    let onBack: () -> Void

    @StateObject private var world: WorldModel
    @StateObject private var executor: CommandExecutor
    @StateObject private var sceneManager: SceneManager
    @ObservedObject private var storyManager = StoryManager.shared
    @State private var code: String = "moveForward()\n"
    @State private var showHints: Bool = false
    @State private var showCompletion: Bool = false
    @State private var nearbyNPC: NPCInstance? = nil

    init(stage: Stage, onComplete: @escaping () -> Void, onBack: @escaping () -> Void) {
        self.stage = stage
        self.onComplete = onComplete
        self.onBack = onBack

        // Initialize world from stage
        let levelDef = Self.stageToLevel(stage)
        let w = WorldModel(level: levelDef)
        let sm = SceneManager(world: w)
        let ex = CommandExecutor(world: w)
        ex.setSceneManager(sm)

        _world = StateObject(wrappedValue: w)
        _executor = StateObject(wrappedValue: ex)
        _sceneManager = StateObject(wrappedValue: sm)
    }

    init(levelDefinition: LevelDefinition, onComplete: @escaping () -> Void, onBack: @escaping () -> Void) {
        self.stage = Stage(
            id: "custom-test",
            number: 0,
            title: levelDefinition.title,
            subtitle: levelDefinition.subtitle,
            goal: levelDefinition.goal,
            description: levelDefinition.description,
            hints: levelDefinition.hints
        )
        self.onComplete = onComplete
        self.onBack = onBack

        let w = WorldModel(level: levelDefinition)
        let sm = SceneManager(world: w)
        let ex = CommandExecutor(world: w)
        ex.setSceneManager(sm)

        _world = StateObject(wrappedValue: w)
        _executor = StateObject(wrappedValue: ex)
        _sceneManager = StateObject(wrappedValue: sm)
    }

    var body: some View {
        HSplitView {
            // Left Panel - Instructions + Code Editor
            leftPanel
                .frame(minWidth: 400, idealWidth: 500, maxWidth: 650)

            // Right Panel - 3D World
            rightPanel
                .frame(minWidth: 500, idealWidth: 700)
        }
        .background(Color.appBackground)
        .onChange(of: world.isComplete) { _, newValue in
            if newValue {
                showCompletion = true
            }
        }
        .onChange(of: world.characterX) { _, _ in
            checkNearbyNPC()
        }
        .onChange(of: world.characterZ) { _, _ in
            checkNearbyNPC()
        }
    }

    // MARK: - Left Panel
    var leftPanel: some View {
        VStack(spacing: 0) {
            // Header
            headerView

            Divider()

            // Instructions
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    instructionsView

                    Divider()
                        .padding(.horizontal)

                    // Code Editor
                    codeEditorView
                }
                .padding(.bottom, 80)
            }

            Spacer()

            // Bottom command bar
            commandBar
        }
        .background(Color.appSurface)
    }

    var headerView: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                Text("뒤로")
                    .font(.system(size: 13))
            }
            .buttonStyle(.borderless)

            Divider()
                .frame(height: 20)
                .padding(.horizontal, 8)

            Text(stage.number == 0 ? "테스트" : "Stage \(stage.number)")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.appTextPrimary)

            Text(stage.title)
                .font(.system(size: 12))
                .foregroundColor(.appTextSecondary)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.appBackground)
    }

    var instructionsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Goal
            HStack(alignment: .top, spacing: 4) {
                Text("목표:")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.appTextPrimary)
                Text(stage.goal)
                    .font(.system(size: 14))
                    .foregroundColor(.appTextPrimary)
            }
            .padding(.top, 16)

            // Description
            Text(stage.description)
                .font(.system(size: 13))
                .foregroundColor(.appTextPrimary)
                .lineSpacing(4)

            // Switch info box (for stages with switches)
            if world.totalSwitches > 0 {
                switchInfoBox
            }

            // Hints
            if !stage.hints.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(stage.hints.enumerated()), id: \.0) { index, hint in
                        HStack(alignment: .top, spacing: 8) {
                            Text("\(index + 1)")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.appTextSecondary)
                                .frame(width: 20, alignment: .trailing)
                            Text(hint)
                                .font(.system(size: 13))
                                .foregroundColor(.appTextPrimary)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }

    var switchInfoBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("스위치")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.appTextSecondary)

            Text("스위치를 켜면 **열림** 또는 **닫힘** 상태가 됩니다.")
                .font(.system(size: 13))
                .foregroundColor(.appTextPrimary)

            HStack(spacing: 8) {
                Circle()
                    .fill(Color.gray)
                    .frame(width: 16, height: 16)
                Text("**닫힘** 스위치가 **꺼져 있고** 활성화 대기 중입니다.")
                    .font(.system(size: 12))
                    .foregroundColor(.appTextPrimary)
            }

            HStack(spacing: 8) {
                Circle()
                    .fill(Color.appSuccess)
                    .frame(width: 16, height: 16)
                Text("**열림** 스위치가 **켜져 있고** 내부에 불빛이 있습니다.")
                    .font(.system(size: 12))
                    .foregroundColor(.appTextPrimary)
            }
        }
        .padding(12)
        .background(Color.appBackground)
        .cornerRadius(8)
    }

    var codeEditorView: some View {
        VStack(alignment: .leading, spacing: 0) {
            TextEditor(text: $code)
                .font(.system(size: 14, design: .monospaced))
                .frame(minHeight: 200)
                .padding(8)
                .background(Color.appBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.appTextSecondary.opacity(0.3), lineWidth: 1)
                )
                .disabled(world.isRunning)

            // Error message
            if world.hasError {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.appError)
                        .font(.system(size: 12))
                    Text(world.errorMessage)
                        .font(.system(size: 12))
                        .foregroundColor(.appError)
                }
                .padding(.top, 8)
            }
        }
        .padding(.horizontal, 20)
    }

    var commandBar: some View {
        VStack(spacing: 0) {
            Divider()

            HStack(spacing: 8) {
                ForEach(["collectGem()", "moveForward()", "toggleSwitch()", "turnLeft()"], id: \.self) { cmd in
                    Button(action: {
                        insertCommand(cmd)
                    }) {
                        Text(cmd)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(.appTextPrimary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.plain)
                    .background(Color.appBackground)
                    .cornerRadius(6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.appTextSecondary.opacity(0.3), lineWidth: 1)
                    )
                    .disabled(world.isRunning)
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.appSurface)
        }
    }

    // MARK: - Right Panel
    var rightPanel: some View {
        ZStack {
            // 3D Scene
            SceneView(
                scene: sceneManager.scene,
                options: [.allowsCameraControl, .autoenablesDefaultLighting]
            )
            .background(Color(red: 0.75, green: 0.88, blue: 0.95))

            // Score overlay
            VStack {
                HStack {
                    Spacer()
                    scoreOverlay
                    Spacer()
                }
                .padding(.top, 12)

                Spacer()

                // Bottom controls
                HStack {
                    Spacer()

                    // Run button
                    Button(action: runCode) {
                        HStack(spacing: 6) {
                            Image(systemName: world.isRunning ? "stop.fill" : "play.fill")
                                .font(.system(size: 14))
                            Text(world.isRunning ? "중지" : "내 코드 실행")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(world.isRunning ? Color.appError : Color.appAccent)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    // Reset button
                    Button(action: resetWorld) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 14))
                            .padding(8)
                    }
                    .buttonStyle(.borderless)

                    // Hint button
                    Button(action: { showHints.toggle() }) {
                        Text("힌트")
                            .font(.system(size: 13))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.borderless)
                    .popover(isPresented: $showHints) {
                        hintPopover
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }

            // NPC Interaction Button
            if let npcInstance = nearbyNPC,
               let npc = storyManager.npcs.first(where: { $0.id == npcInstance.npcId }) {
                VStack {
                    Spacer()
                    Button(action: {
                        storyManager.startDialogue(with: npcInstance.npcId)
                    }) {
                        HStack(spacing: 8) {
                            Text(npc.emoji)
                                .font(.system(size: 20))
                            Text("\(npc.name)와 대화하기")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.appAccent)
                        .foregroundColor(.white)
                        .cornerRadius(25)
                        .shadow(radius: 5)
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 80)
                }
            }

            // Dialogue Box Overlay
            if storyManager.isInDialogue,
               let currentNPC = storyManager.currentNPC,
               let dialogue = currentNPC.currentDialogue {
                DialogueBoxView(
                    npc: currentNPC,
                    text: dialogue.text,
                    choices: dialogue.choices,
                    onAdvance: {
                        storyManager.advanceDialogue()
                    },
                    onSelectChoice: { choice in
                        storyManager.selectChoice(choice)
                    },
                    onClose: {
                        storyManager.endDialogue()
                    }
                )
            }

            // Completion overlay
            if showCompletion {
                completionOverlay
            }
        }
    }

    var scoreOverlay: some View {
        HStack(spacing: 16) {
            // Gems score
            HStack(spacing: 4) {
                Image(systemName: "diamond.fill")
                    .foregroundColor(.appError)
                    .font(.system(size: 14))
                Text("\(world.gemsCollected)/\(world.totalGems)")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }

            // Switches score
            if world.totalSwitches > 0 {
                HStack(spacing: 4) {
                    Image(systemName: "switch.2")
                        .foregroundColor(.appSuccess)
                        .font(.system(size: 14))
                    Text("\(world.switchesActivated)/\(world.totalSwitches)")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.7))
        .cornerRadius(20)
    }

    var completionOverlay: some View {
        VStack(spacing: 16) {
            Image(systemName: "star.fill")
                .font(.system(size: 48))
                .foregroundColor(.yellow)

            Text("축하합니다! 🎉")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)

            Text("스테이지를 완료했습니다!")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.9))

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
        .background(Color.black.opacity(0.7))
        .cornerRadius(16)
    }

    var hintPopover: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("💡 힌트")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.appTextPrimary)

            ForEach(Array(stage.hints.enumerated()), id: \.0) { _, hint in
                Text(hint)
                    .font(.system(size: 13))
                    .foregroundColor(.appTextPrimary)
            }
        }
        .padding()
        .frame(width: 300)
        .background(Color.appSurface)
    }

    // MARK: - Actions
    func insertCommand(_ command: String) {
        if code.last == "\n" || code.isEmpty {
            code += command + "\n"
        } else {
            code += "\n" + command + "\n"
        }
    }

    func runCode() {
        if world.isRunning {
            executor.stop()
        } else {
            world.reset()
            sceneManager.resetCharacterPosition()
            executor.execute(code: code)
        }
    }

    func resetWorld() {
        executor.stop()
        world.reset()
        sceneManager.resetCharacterPosition()
        code = "moveForward()\n"
        checkNearbyNPC()
    }

    func checkNearbyNPC() {
        nearbyNPC = world.getNearbyNPC()
    }

    // MARK: - Stage to Level Conversion
    static func stageToLevel(_ stage: Stage) -> LevelDefinition {
        // Map stage number to level definitions
        let allLevels = levels
        let levelIndex = stage.number - 1
        return allLevels[min(levelIndex, allLevels.count - 1)]
    }
}
