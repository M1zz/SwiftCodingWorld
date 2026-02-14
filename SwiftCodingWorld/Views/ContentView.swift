import SwiftUI
import SceneKit

// MARK: - Main Content View
struct ContentView: View {
    @StateObject private var world = WorldModel()
    @StateObject private var executor: CommandExecutor
    @StateObject private var sceneManager: SceneManager
    @State private var code: String = "moveForward()\n"
    @State private var currentLevelIndex: Int = 2  // Start at "Toggle Switch" level
    @State private var showHints: Bool = false
    @State private var showCompletion: Bool = false
    
    init() {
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
            // Left Panel - Instructions + Code Editor
            leftPanel
                .frame(minWidth: 400, idealWidth: 500)
            
            // Right Panel - 3D World
            rightPanel
                .frame(minWidth: 500)
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .onChange(of: world.isComplete) { _, newValue in
            if newValue {
                showCompletion = true
            }
        }
    }
    
    // MARK: - Left Panel
    var leftPanel: some View {
        VStack(spacing: 0) {
            // Header with navigation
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
        .background(Color(nsColor: .textBackgroundColor))
    }
    
    var headerView: some View {
        HStack {
            Text("Swift Playground")
                .font(.system(size: 14, weight: .bold))
            
            Text("코딩 배우기")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            
            Spacer()
            
            // Level navigation
            Button(action: previousLevel) {
                Image(systemName: "chevron.left")
            }
            .buttonStyle(.borderless)
            .disabled(currentLevelIndex == 0)
            
            Text(levels[currentLevelIndex].title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.secondary)
            
            Button(action: nextLevel) {
                Image(systemName: "chevron.right")
            }
            .buttonStyle(.borderless)
            .disabled(currentLevelIndex >= levels.count - 1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(nsColor: .controlBackgroundColor))
    }
    
    var instructionsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Goal
            HStack(alignment: .top, spacing: 4) {
                Text("목표:")
                    .font(.system(size: 14, weight: .bold))
                Text(levels[currentLevelIndex].goal)
                    .font(.system(size: 14))
            }
            .padding(.top, 16)
            
            // Description
            Text(levels[currentLevelIndex].description)
                .font(.system(size: 13))
                .foregroundColor(.primary)
                .lineSpacing(4)
            
            // Switch info box (for level 3+)
            if currentLevelIndex >= 2 {
                switchInfoBox
            }
            
            // Steps
            if !levels[currentLevelIndex].hints.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(levels[currentLevelIndex].hints.enumerated()), id: \.0) { index, hint in
                        HStack(alignment: .top, spacing: 8) {
                            Text("\(index + 1)")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.secondary)
                                .frame(width: 20, alignment: .trailing)
                            Text(hint)
                                .font(.system(size: 13))
                                .foregroundColor(.primary)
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
                .foregroundColor(.secondary)
            
            Text("스위치를 켜면 **열림** 또는 **닫힘** 상태가 됩니다.")
                .font(.system(size: 13))
            
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.gray)
                    .frame(width: 16, height: 16)
                Text("**닫힘** 스위치가 **꺼져 있고** 활성화 대기 중입니다.")
                    .font(.system(size: 12))
            }
            
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.green)
                    .frame(width: 16, height: 16)
                Text("**열림** 스위치가 **켜져 있고** 내부에 불빛이 있습니다.")
                    .font(.system(size: 12))
            }
        }
        .padding(12)
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }
    
    var codeEditorView: some View {
        VStack(alignment: .leading, spacing: 0) {
            TextEditor(text: $code)
                .font(.system(size: 14, design: .monospaced))
                .frame(minHeight: 200)
                .padding(8)
                .background(Color(nsColor: .textBackgroundColor))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
                .disabled(world.isRunning)
            
            // Error message
            if world.hasError {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                        .font(.system(size: 12))
                    Text(world.errorMessage)
                        .font(.system(size: 12))
                        .foregroundColor(.red)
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
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.plain)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .cornerRadius(6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .disabled(world.isRunning)
                }
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color(nsColor: .windowBackgroundColor))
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
                        .background(world.isRunning ? Color.red : Color.accentColor)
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
                    .foregroundColor(.red)
                    .font(.system(size: 14))
                Text("\(world.gemsCollected)/\(world.totalGems)")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }
            
            // Switches score
            if world.totalSwitches > 0 {
                HStack(spacing: 4) {
                    Image(systemName: "switch.2")
                        .foregroundColor(.green)
                        .font(.system(size: 14))
                    Text("\(world.switchesActivated)/\(world.totalSwitches)")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.5))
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
            
            Text("퍼즐을 완료했습니다!")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.9))
            
            HStack(spacing: 12) {
                Button("다시 풀기") {
                    showCompletion = false
                    resetWorld()
                }
                .buttonStyle(.bordered)
                
                if currentLevelIndex < levels.count - 1 {
                    Button("다음 레벨") {
                        showCompletion = false
                        nextLevel()
                    }
                    .buttonStyle(.borderedProminent)
                }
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
            
            ForEach(Array(levels[currentLevelIndex].hints.enumerated()), id: \.0) { _, hint in
                Text(hint)
                    .font(.system(size: 13))
            }
        }
        .padding()
        .frame(width: 300)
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
    }
    
    func loadLevel(_ index: Int) {
        // For prototype, we reinitialize - in production you'd rebuild the scene
        currentLevelIndex = index
        code = "moveForward()\n"
        showCompletion = false
    }
    
    func previousLevel() {
        if currentLevelIndex > 0 {
            loadLevel(currentLevelIndex - 1)
        }
    }
    
    func nextLevel() {
        if currentLevelIndex < levels.count - 1 {
            loadLevel(currentLevelIndex + 1)
        }
    }
}

#Preview {
    ContentView()
        .frame(width: 1400, height: 800)
}
