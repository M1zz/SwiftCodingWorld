import Foundation
import SwiftUI

// MARK: - Project Type
enum ProjectType: String, Codable {
    case game = "게임"
    case app = "앱"
}

// MARK: - Project Category
enum ProjectCategory: String, Codable, CaseIterable {
    case gettingStarted = "시작하기"
    case games = "게임"
    case apps = "앱 만들기"
    case advanced = "고급"
}

// MARK: - Project Model
struct Project: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let description: String
    let category: ProjectCategory
    let type: ProjectType
    let iconName: String
    let iconColor: String
    let hasStages: Bool
    let stages: [Stage]?

    init(
        id: String,
        title: String,
        subtitle: String,
        description: String,
        category: ProjectCategory,
        type: ProjectType,
        iconName: String = "app.fill",
        iconColor: String = "blue",
        hasStages: Bool = false,
        stages: [Stage]? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.category = category
        self.type = type
        self.iconName = iconName
        self.iconColor = iconColor
        self.hasStages = hasStages
        self.stages = stages
    }

    // Hashable conformance based on id
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: Project, rhs: Project) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Stage Model
struct Stage: Identifiable, Codable, Hashable {
    let id: String
    let number: Int
    let title: String
    let subtitle: String
    let goal: String
    let description: String
    let hints: [String]
    var isCompleted: Bool = false
    var isLocked: Bool = false

    init(
        id: String,
        number: Int,
        title: String,
        subtitle: String,
        goal: String,
        description: String,
        hints: [String],
        isCompleted: Bool = false,
        isLocked: Bool = false
    ) {
        self.id = id
        self.number = number
        self.title = title
        self.subtitle = subtitle
        self.goal = goal
        self.description = description
        self.hints = hints
        self.isCompleted = isCompleted
        self.isLocked = isLocked
    }

    // Hashable conformance based on id
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: Stage, rhs: Stage) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Sample Projects
extension Project {
    static let codingWorld = Project(
        id: "coding-world",
        title: "코딩 월드",
        subtitle: "코딩 배우기",
        description: "Byte를 조종하여 보석을 수집하고 스위치를 작동시키며 기본 프로그래밍 개념을 배웁니다.",
        category: .gettingStarted,
        type: .game,
        iconName: "gamecontroller.fill",
        iconColor: "blue",
        hasStages: true,
        stages: [
            Stage(
                id: "stage-1",
                number: 1,
                title: "보석 수집하기",
                subtitle: "코딩 배우기 1",
                goal: "보석을 수집하세요.",
                description: "Byte를 앞으로 움직여서 보석을 수집하세요.\nmoveForward()와 collectGem() 명령을 사용합니다.",
                hints: ["moveForward()를 두 번 사용한 뒤 collectGem()을 사용하세요."],
                isCompleted: false,
                isLocked: false
            ),
            Stage(
                id: "stage-2",
                number: 2,
                title: "방향 전환하기",
                subtitle: "코딩 배우기 2",
                goal: "방향을 바꿔서 보석을 수집하세요.",
                description: "turnLeft() 명령으로 방향을 바꿀 수 있습니다.\n보석이 있는 곳까지 이동하세요.",
                hints: ["위로 이동한 후 turnLeft()로 오른쪽을... 아, turnRight가 없으니 turnLeft를 세 번 하세요!"],
                isCompleted: false,
                isLocked: false
            ),
            Stage(
                id: "stage-3",
                number: 3,
                title: "스위치 작동시키기",
                subtitle: "코딩 배우기 3",
                goal: "보석을 수집한 다음 스위치를 켜세요.",
                description: "Byte를 움직이고 보석을 수집하게 하는 방법을 배워봤습니다.\n이번 퍼즐에서는 새로운 명령인 toggleSwitch()를 배웁니다.",
                hints: [
                    "1. Byte를 보석이 있는 곳까지 움직이고 보석을 수집하는 명령을 입력합니다.",
                    "2. Byte를 스위치가 있는 곳까지 움직이고 스위치를 작동시키는 명령을 추가로 입력합니다.",
                    "3. 코드를 실행합니다."
                ],
                isCompleted: false,
                isLocked: false
            ),
            Stage(
                id: "stage-4",
                number: 4,
                title: "복합 퍼즐",
                subtitle: "코딩 배우기 4",
                goal: "모든 보석을 수집하고 모든 스위치를 켜세요.",
                description: "여러 보석과 스위치가 있는 복합 퍼즐입니다.\n지금까지 배운 모든 명령을 활용하세요.",
                hints: ["외곽을 따라 이동하면서 보석과 스위치를 찾으세요."],
                isCompleted: false,
                isLocked: false
            ),
        ]
    )

    static let aboutMe = Project(
        id: "about-me",
        title: "About Me",
        subtitle: "나를 소개하는 앱",
        description: "나만의 프로필 앱을 만들어보세요. 탭, 이미지, 텍스트를 사용하는 방법을 배웁니다.",
        category: .apps,
        type: .app,
        iconName: "person.fill",
        iconColor: "purple",
        hasStages: false,
        stages: nil
    )

    static let allProjects: [Project] = [
        .codingWorld,
        .aboutMe,
    ]
}
