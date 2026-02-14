import SwiftUI

struct ProjectsHomeView: View {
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
                        }
                    }
                }
            }
            .navigationTitle("Swift Playground")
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
            if let project = selectedProject {
                ProjectDetailView(project: project)
            } else {
                WelcomeView()
            }
        }
        .navigationSplitViewStyle(.balanced)
    }

    private func projectsInCategory(_ category: ProjectCategory) -> [Project] {
        projects.filter { $0.category == category }
    }
}

// MARK: - Project Row
struct ProjectRowView: View {
    let project: Project

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: project.iconName)
                .font(.system(size: 20))
                .foregroundColor(Color(project.iconColor))
                .frame(width: 32, height: 32)
                .background(Color(project.iconColor).opacity(0.15))
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 2) {
                Text(project.title)
                    .font(.system(size: 14, weight: .medium))
                Text(project.subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Welcome View
struct WelcomeView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "swift")
                .font(.system(size: 80))
                .foregroundColor(.orange)

            Text("Swift Playground에 오신 것을 환영합니다")
                .font(.system(size: 24, weight: .bold))

            Text("왼쪽에서 프로젝트를 선택하여 시작하세요")
                .font(.system(size: 16))
                .foregroundColor(.secondary)

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "gamecontroller.fill")
                        .foregroundColor(.blue)
                    Text("게임을 만들며 코딩 배우기")
                        .font(.system(size: 14))
                }

                HStack(spacing: 8) {
                    Image(systemName: "app.fill")
                        .foregroundColor(.purple)
                    Text("나만의 앱 제작하기")
                        .font(.system(size: 14))
                }

                HStack(spacing: 8) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text("단계별 학습과 도전")
                        .font(.system(size: 14))
                }
            }
            .padding(.top, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .textBackgroundColor))
    }
}

// MARK: - Project Detail View
struct ProjectDetailView: View {
    let project: Project

    var body: some View {
        Group {
            if project.hasStages, let stages = project.stages {
                StageSelectionView(project: project, stages: stages)
            } else {
                AppProjectView(project: project)
            }
        }
    }
}

// MARK: - App Project View (Placeholder)
struct AppProjectView: View {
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

            Button(action: {
                // TODO: Launch app project
            }) {
                Text("프로젝트 열기")
                    .font(.system(size: 16, weight: .medium))
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .textBackgroundColor))
    }
}

#Preview {
    ProjectsHomeView()
        .frame(width: 1200, height: 800)
}
