import SwiftUI

struct ProjectsHomeView: View {
    @State private var selectedProject: Project = Project.allProjects[0]
    @State private var selectedStage: Stage?
    @State private var stages: [Stage] = Project.allProjects[0].stages ?? []
    @State private var showingGame = false
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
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
                        }
                        .disabled(stage.isLocked)
                    }
                }
                .listStyle(.sidebar)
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
            updateStages()
        }
    }

    // MARK: - Detail View
    @ViewBuilder
    private var detailView: some View {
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

    // MARK: - Helpers
    private func updateStages() {
        stages = selectedProject.stages ?? []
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
