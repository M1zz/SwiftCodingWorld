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
        hasStages: true,
        stages: [
            Stage(
                id: "aboutme-1",
                number: 1,
                title: "프로필 화면 만들기",
                subtitle: "나를 소개하는 앱 1",
                goal: "이름과 사진이 있는 프로필 화면을 만드세요.",
                description: "Text와 Image 뷰를 사용하여 나를 소개하는 프로필 화면을 만들어봅니다.\nVStack으로 요소들을 세로로 배치하는 방법을 배웁니다.",
                hints: [
                    "VStack 안에 Image와 Text를 배치하세요.",
                    "Image(systemName:)으로 아이콘을 사용할 수 있습니다.",
                    ".font()와 .foregroundColor()로 텍스트 스타일을 꾸밀 수 있습니다."
                ],
                isCompleted: false,
                isLocked: false
            ),
            Stage(
                id: "aboutme-2",
                number: 2,
                title: "탭 뷰 추가하기",
                subtitle: "나를 소개하는 앱 2",
                goal: "TabView를 사용하여 여러 페이지를 만드세요.",
                description: "TabView를 사용하면 여러 화면을 탭으로 전환할 수 있습니다.\n프로필, 취미, 좋아하는 것 등 여러 탭을 만들어봅니다.",
                hints: [
                    "TabView { } 안에 여러 뷰를 넣으세요.",
                    ".tabItem { Label(\"제목\", systemImage: \"아이콘\") }으로 탭 아이콘을 설정합니다.",
                    "각 탭에 서로 다른 내용을 넣어보세요."
                ],
                isCompleted: false,
                isLocked: false
            ),
            Stage(
                id: "aboutme-3",
                number: 3,
                title: "스타일 꾸미기",
                subtitle: "나를 소개하는 앱 3",
                goal: "색상, 폰트, 그림자 등으로 앱을 꾸미세요.",
                description: "SwiftUI의 다양한 modifier를 사용하여 앱을 예쁘게 꾸며봅니다.\n배경색, 그림자, 둥근 모서리 등을 적용하는 방법을 배웁니다.",
                hints: [
                    ".background()으로 배경색을 설정할 수 있습니다.",
                    ".cornerRadius()로 둥근 모서리를 만들 수 있습니다.",
                    ".shadow()로 그림자 효과를 추가할 수 있습니다."
                ],
                isCompleted: false,
                isLocked: false
            ),
        ]
    )

    static let myProblems = Project(
        id: "my-problems",
        title: "내 문제",
        subtitle: "나만의 퍼즐 만들기",
        description: "직접 코딩 퍼즐을 만들고, 테스트하고, 저장할 수 있습니다.",
        category: .advanced,
        type: .game,
        iconName: "hammer.fill",
        iconColor: "orange",
        hasStages: true,
        stages: []
    )

    static let allProjects: [Project] = [
        .codingWorld,
        .aboutMe,
        .myProblems,
    ]
}
