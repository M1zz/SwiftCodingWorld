import SwiftUI

struct ProjectsHomeView: View {
<<<<<<< HEAD
    @State private var selectedProject: Project?
    @State private var projects = Project.allProjects
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            // Sidebar - Project List
            List(selection: $selectedProject) {
                ForEach(ProjectCategory.allCases, id: \.self) { category in
                    Section(category.rawValue) {
                        ForEach(projectsInCategory(category)) { project in
                            NavigationLink(value: project) {
                                ProjectRowView(project: project)
                            }
=======
    @State private var selectedProject: Project = Project.allProjects[0]
    @State private var selectedStage: Stage?
    @State private var stages: [Stage] = Project.allProjects[0].stages ?? []
    @State private var showingGame = false
    @StateObject private var customLevelStore = CustomLevelStore()

    // Custom level editor states
    @State private var showingEditor = false
    @State private var editingLevel: CodableLevelDefinition?
    @State private var playTestLevel: LevelDefinition?

    private var isMyProblems: Bool {
        selectedProject.id == "my-problems"
    }

    var body: some View {
        NavigationSplitView {
            // Sidebar
            VStack(spacing: 0) {
                ProjectSelectorView(
                    selectedProject: $selectedProject,
                    projects: Project.allProjects
                )
                .padding(12)

                Divider()

                // Stage list (table of contents)
                List(selection: $selectedStage) {
                    ForEach(stages) { stage in
                        NavigationLink(value: stage) {
                            SidebarStageRow(stage: stage)
>>>>>>> origin/main
                        }
                        .disabled(stage.isLocked)
                    }
                }
                .listStyle(.sidebar)

                // "새 문제 만들기" button for 내 문제 project
                if isMyProblems {
                    Divider()
                    Button(action: {
                        editingLevel = nil
                        showingEditor = true
                        selectedStage = nil
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 14))
                            Text("새 문제 만들기")
                                .font(.system(size: 13, weight: .medium))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderless)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }
            }
            .navigationSplitViewColumnWidth(min: 250, ideal: 300, max: 400)
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    Button(action: {
                        withAnimation {
                            if columnVisibility == .all {
                                columnVisibility = .detailOnly
                            } else {
                                columnVisibility = .all
                            }
                        }
                    }) {
                        Image(systemName: "sidebar.left")
                    }
                }
            }
        } detail: {
            detailView
        }
        .navigationSplitViewStyle(.balanced)
        .onChange(of: selectedProject) { _, _ in
            selectedStage = nil
            showingGame = false
            showingEditor = false
            playTestLevel = nil
            editingLevel = nil
            updateStages()
        }
    }

    // MARK: - Detail View
    @ViewBuilder
    private var detailView: some View {
        if isMyProblems {
            myProblemsDetailView
        } else {
            defaultDetailView
        }
    }

    // MARK: - Default Detail View (existing projects)
    @ViewBuilder
    private var defaultDetailView: some View {
        if showingGame, let stage = selectedStage {
            CodingWorldGameView(
                stage: stage,
                onComplete: {
                    handleStageComplete(stage)
                },
                onBack: {
                    showingGame = false
                }
            )
        } else if let stage = selectedStage {
            StageDetailView(
                stage: stage,
                onStart: {
                    showingGame = true
                }
            )
        } else {
            ProjectOverviewView(project: selectedProject)
        }
    }

    // MARK: - My Problems Detail View
    @ViewBuilder
    private var myProblemsDetailView: some View {
        if let playTest = playTestLevel {
            CodingWorldGameView(
                levelDefinition: playTest,
                onComplete: {
                    playTestLevel = nil
                },
                onBack: {
                    playTestLevel = nil
                }
            )
        } else if showingEditor {
            LevelEditorView(
                store: customLevelStore,
                editingLevel: editingLevel,
                onBack: {
                    showingEditor = false
                    editingLevel = nil
                    updateStages()
                },
                onPlayTest: { levelDef in
                    playTestLevel = levelDef
                }
            )
        } else if let stage = selectedStage {
            CustomLevelDetailView(
                stage: stage,
                store: customLevelStore,
                onPlay: { levelDef in
                    playTestLevel = levelDef
                },
                onEdit: { codableLevel in
                    editingLevel = codableLevel
                    showingEditor = true
                },
                onDelete: {
                    if let level = customLevelStore.codableLevel(for: stage) {
                        customLevelStore.delete(level)
                        selectedStage = nil
                        updateStages()
                    }
                }
            )
        } else {
            ProjectOverviewView(project: selectedProject)
        }
    }

    // MARK: - Helpers
    private func updateStages() {
        if isMyProblems {
            stages = customLevelStore.toStages()
        } else {
            stages = selectedProject.stages ?? []
        }
    }

    private func handleStageComplete(_ stage: Stage) {
        if let index = stages.firstIndex(where: { $0.id == stage.id }) {
            stages[index].isCompleted = true
            if index + 1 < stages.count {
                stages[index + 1].isLocked = false
            }
        }
        showingGame = false
    }
}

// MARK: - Custom Level Detail View
struct CustomLevelDetailView: View {
    let stage: Stage
    let store: CustomLevelStore
    let onPlay: (LevelDefinition) -> Void
    let onEdit: (CodableLevelDefinition) -> Void
    let onDelete: () -> Void

    @State private var showDeleteConfirm = false

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(stage.title)
                            .font(.system(size: 28, weight: .bold))

                        Text(stage.subtitle)
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    HStack(spacing: 8) {
                        Image(systemName: "hammer.fill")
                            .foregroundColor(.orange)
                        Text("내 문제")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.orange)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange.opacity(0.15))
                    .cornerRadius(8)
                }

                Divider()

                // Goal
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "flag.fill")
                        .foregroundColor(.orange)
                        .font(.system(size: 16))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("목표")
                            .font(.system(size: 14, weight: .bold))
                        Text(stage.goal)
                            .font(.system(size: 14))
                    }

                    Spacer()
                }
                .padding(16)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(10)
            }
            .padding(24)
            .background(Color(nsColor: .controlBackgroundColor))

            // Description & Hints
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if !stage.description.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("설명")
                                .font(.system(size: 16, weight: .bold))
                            Text(stage.description)
                                .font(.system(size: 14))
                                .lineSpacing(6)
                        }
                    }

                    if !stage.hints.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 6) {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundColor(.yellow)
                                Text("힌트")
                                    .font(.system(size: 16, weight: .bold))
                            }

                            ForEach(Array(stage.hints.enumerated()), id: \.0) { index, hint in
                                HStack(alignment: .top, spacing: 12) {
                                    Text("\(index + 1)")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(.secondary)
                                        .frame(width: 24, height: 24)
                                        .background(Color.secondary.opacity(0.2))
                                        .cornerRadius(12)

                                    Text(hint)
                                        .font(.system(size: 14))
                                        .lineSpacing(4)
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.yellow.opacity(0.1))
                        .cornerRadius(10)
                    }
                }
                .padding(24)
            }

            Divider()

            // Action buttons
            HStack(spacing: 12) {
                Button(action: {
                    showDeleteConfirm = true
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "trash")
                        Text("삭제")
                            .font(.system(size: 14))
                    }
                    .foregroundColor(.red)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .buttonStyle(.plain)

                Spacer()

                Button(action: {
                    if let level = store.codableLevel(for: stage) {
                        onEdit(level)
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "pencil")
                        Text("편집")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .buttonStyle(.bordered)

                Button(action: {
                    if let levelDef = store.levelDefinition(for: stage) {
                        onPlay(levelDef)
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "play.fill")
                        Text("플레이")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .buttonStyle(.plain)
            }
            .padding(16)
            .background(Color(nsColor: .controlBackgroundColor))
        }
        .frame(minWidth: 500)
        .background(Color(nsColor: .textBackgroundColor))
        .alert("문제 삭제", isPresented: $showDeleteConfirm) {
            Button("취소", role: .cancel) {}
            Button("삭제", role: .destructive) {
                onDelete()
            }
        } message: {
            Text("'\(stage.title)' 문제를 삭제하시겠습니까? 이 작업은 되돌릴 수 없습니다.")
        }
    }
}

// MARK: - Project Selector (Dropdown)
struct ProjectSelectorView: View {
    @Binding var selectedProject: Project
    let projects: [Project]

    var body: some View {
        Menu {
            ForEach(projects) { project in
                Button(action: {
                    selectedProject = project
                }) {
                    Label(project.title, systemImage: project.iconName)
                }
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: selectedProject.iconName)
                    .font(.system(size: 18))
                    .foregroundColor(Color(selectedProject.iconColor))
                    .frame(width: 28, height: 28)
                    .background(Color(selectedProject.iconColor).opacity(0.15))
                    .cornerRadius(6)

                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedProject.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                    Text(selectedProject.subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .padding(8)
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
        }
        .menuStyle(.borderlessButton)
    }
}

// MARK: - Sidebar Stage Row
struct SidebarStageRow: View {
    let stage: Stage

    var body: some View {
        HStack(spacing: 10) {
            // Number badge
            ZStack {
                Circle()
                    .fill(badgeColor)
                    .frame(width: 26, height: 26)

                if stage.isCompleted {
                    Image(systemName: "checkmark")
                        .foregroundColor(.white)
                        .font(.system(size: 11, weight: .bold))
                } else if stage.isLocked {
                    Image(systemName: "lock.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 10))
                } else {
                    Text("\(stage.number)")
                        .foregroundColor(.white)
                        .font(.system(size: 12, weight: .bold))
                }
            }

            Text(stage.title)
                .font(.system(size: 13))
                .foregroundColor(stage.isLocked ? .secondary : .primary)

            Spacer()
        }
        .opacity(stage.isLocked ? 0.5 : 1.0)
    }

    private var badgeColor: Color {
        if stage.isCompleted { return .green }
        if stage.isLocked { return .gray }
        return .blue
    }
}

// MARK: - Project Overview View
struct ProjectOverviewView: View {
    let project: Project

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: project.iconName)
                .font(.system(size: 60))
                .foregroundColor(Color(project.iconColor))

            Text(project.title)
                .font(.system(size: 28, weight: .bold))

            Text(project.description)
                .font(.system(size: 16))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Text("왼쪽 목차에서 단계를 선택하세요")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .textBackgroundColor))
    }
}

#Preview {
    ProjectsHomeView()
        .frame(width: 1200, height: 800)
}
