import Foundation
import SwiftUI

// MARK: - 학습 단원 (Lesson)
struct Lesson: Identifiable, Codable, Hashable {
    let id: String
    let unitNumber: Int           // 단원 번호
    let title: String             // "반복문"
    let subtitle: String          // "같은 일을 여러 번 해야 할 때"
    
    // 학습 목표
    let learningObjectives: [String]  // ["for 반복문 사용법", "반복 횟수 정하기"]
    
    // 핵심 개념
    let keyConcepts: [Concept]
    
    // 이전 단원에서 배운 것 (복습)
    let prerequisites: [String]   // ["명령은 순서대로 실행된다"]
    
    // 동기부여 질문
    let motivationQuestion: String  // "나무 10그루 베려면 코드 10줄?"
    
    // 스테이지들
    let stages: [LessonStage]
    
    // 단원 완료 시 정리
    let summary: String           // 배운 것 요약
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: Lesson, rhs: Lesson) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - 핵심 개념 (Concept)
struct Concept: Identifiable, Codable, Hashable {
    let id: String
    let title: String             // "반복문 (for)"
    let explanation: String       // 상세 설명
    let codeExample: String?      // 코드 예시
    let visualExample: String?    // 비주얼 설명 (이미지 이름 또는 SF Symbol)
    let commonMistakes: [String]? // 흔한 실수
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - 학습 스테이지
struct LessonStage: Identifiable, Codable, Hashable {
    let id: String
    let number: Int
    let title: String
    let stageType: StageType
    
    // 미션 목표
    let goal: String
    let description: String
    
    // 이 스테이지에서 배울 개념 (Concept.id 참조)
    let conceptsToLearn: [String]
    
    // 새로 해금되는 명령어
    let newCommands: [String]?
    
    // 힌트
    let hints: [String]
    
    // 성공 조건 설명
    let successCriteria: String
    
    // 실패 시 피드백
    let failureFeedback: [FailureFeedback]?
    
    // 완료 여부
    var isCompleted: Bool = false
    var isLocked: Bool = false
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: LessonStage, rhs: LessonStage) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - 스테이지 타입
enum StageType: String, Codable {
    case tutorial       // 개념 소개 + 간단한 실습
    case practice       // 연습 문제
    case challenge      // 도전 과제
    case freePlay       // 자유 모드
}

// MARK: - 실패 피드백
struct FailureFeedback: Codable, Hashable {
    let condition: String         // "timeout", "wrongOrder", "incomplete"
    let message: String           // "순서가 잘못되었어요. 씨앗을 먼저 심어야 해요!"
    let hint: String?             // 추가 힌트
}

// MARK: - 학습 진행 상태
class LessonProgress: ObservableObject {
    @Published var currentLessonId: String?
    @Published var completedLessons: Set<String> = []
    @Published var completedStages: Set<String> = []
    @Published var unlockedConcepts: Set<String> = []
    
    // 개념 이해 확인 (간단한 퀴즈 결과)
    @Published var conceptMastery: [String: Int] = [:]  // conceptId: 0-100
    
    func completeStage(_ stageId: String) {
        completedStages.insert(stageId)
    }
    
    func completeLesson(_ lessonId: String) {
        completedLessons.insert(lessonId)
    }
    
    func unlockConcept(_ conceptId: String) {
        unlockedConcepts.insert(conceptId)
    }
    
    func setMastery(_ conceptId: String, level: Int) {
        conceptMastery[conceptId] = min(100, max(0, level))
    }
}

// MARK: - Lesson Manager
class LessonManager: ObservableObject {
    @Published var lessons: [Lesson] = []
    @Published var progress = LessonProgress()
    
    static let shared = LessonManager()
    
    init() {
        loadLessons()
    }
    
    func loadLessons() {
        lessons = Lesson.allLessons
    }
    
    func getCurrentLesson() -> Lesson? {
        guard let currentId = progress.currentLessonId else {
            return lessons.first
        }
        return lessons.first { $0.id == currentId }
    }
    
    func getNextLesson(after lessonId: String) -> Lesson? {
        guard let index = lessons.firstIndex(where: { $0.id == lessonId }),
              index + 1 < lessons.count else {
            return nil
        }
        return lessons[index + 1]
    }
    
    func getConcept(id: String) -> Concept? {
        for lesson in lessons {
            if let concept = lesson.keyConcepts.first(where: { $0.id == id }) {
                return concept
            }
        }
        return nil
    }
}

// MARK: - 샘플 레슨 데이터
extension Lesson {
    static let allLessons: [Lesson] = [
        // 1단원: 순차 실행
        Lesson(
            id: "lesson-1-sequence",
            unitNumber: 1,
            title: "순차 실행",
            subtitle: "명령은 순서대로 실행됩니다",
            learningObjectives: [
                "명령이 위에서 아래로 순서대로 실행됨을 이해한다",
                "moveForward(), collectGem() 명령을 사용할 수 있다",
                "명령 순서의 중요성을 안다"
            ],
            keyConcepts: [
                Concept(
                    id: "concept-sequence",
                    title: "순차 실행",
                    explanation: """
                    컴퓨터는 코드를 위에서 아래로, 한 줄씩 순서대로 실행합니다.
                    
                    마치 요리 레시피처럼요:
                    1. 냄비에 물을 붓는다
                    2. 물을 끓인다
                    3. 라면을 넣는다
                    
                    순서를 바꾸면 결과가 달라집니다!
                    """,
                    codeExample: """
                    moveForward()  // 1번째 실행
                    moveForward()  // 2번째 실행
                    collectGem()   // 3번째 실행
                    """,
                    visualExample: "arrow.down.circle.fill",
                    commonMistakes: [
                        "보석 위치에 도착하기 전에 collectGem() 실행",
                        "명령 순서를 바꿔서 입력"
                    ]
                )
            ],
            prerequisites: [],
            motivationQuestion: "요리할 때 순서가 왜 중요할까요?",
            stages: [
                LessonStage(
                    id: "lesson1-stage1",
                    number: 1,
                    title: "첫 번째 보석",
                    stageType: .tutorial,
                    goal: "보석을 수집하세요",
                    description: "Byte를 앞으로 움직여서 보석을 수집합니다.",
                    conceptsToLearn: ["concept-sequence"],
                    newCommands: ["moveForward()", "collectGem()"],
                    hints: ["moveForward()로 앞으로 이동하세요", "보석 위치에서 collectGem()을 사용하세요"],
                    successCriteria: "보석 1개 수집",
                    failureFeedback: [
                        FailureFeedback(
                            condition: "collectBeforeArrive",
                            message: "아직 보석 위치에 도착하지 않았어요!",
                            hint: "먼저 moveForward()로 이동하세요"
                        )
                    ],
                    isCompleted: false,
                    isLocked: false
                ),
                LessonStage(
                    id: "lesson1-stage2",
                    number: 2,
                    title: "순서가 중요해요",
                    stageType: .practice,
                    goal: "올바른 순서로 명령을 실행하세요",
                    description: "순서를 바꾸면 어떻게 될까요? 실험해보세요!",
                    conceptsToLearn: ["concept-sequence"],
                    newCommands: nil,
                    hints: ["collectGem()을 먼저 하면 어떻게 될까요?"],
                    successCriteria: "보석 수집 성공",
                    failureFeedback: [
                        FailureFeedback(
                            condition: "wrongOrder",
                            message: "순서가 맞지 않아요. 보석이 있는 곳에서 수집해야 해요!",
                            hint: "먼저 이동하고, 그 다음 수집하세요"
                        )
                    ],
                    isCompleted: false,
                    isLocked: false
                )
            ],
            summary: """
            🎉 1단원 완료!
            
            배운 것:
            • 명령은 위에서 아래로 순서대로 실행됩니다
            • 순서를 바꾸면 결과가 달라집니다
            • moveForward()로 이동, collectGem()으로 수집
            """
        ),
        
        // 2단원: 반복문
        Lesson(
            id: "lesson-2-loops",
            unitNumber: 2,
            title: "반복문",
            subtitle: "같은 일을 여러 번 해야 할 때",
            learningObjectives: [
                "반복문의 필요성을 이해한다",
                "for 반복문을 사용할 수 있다",
                "반복 횟수를 정할 수 있다"
            ],
            keyConcepts: [
                Concept(
                    id: "concept-loop-need",
                    title: "반복의 필요성",
                    explanation: """
                    같은 명령을 10번 해야 한다면?
                    
                    ❌ 나쁜 방법:
                    moveForward()
                    moveForward()
                    moveForward()
                    ... (10줄)
                    
                    ✅ 좋은 방법:
                    for i in 1...10 {
                        moveForward()
                    }
                    
                    코드가 짧아지고, 실수도 줄어듭니다!
                    """,
                    codeExample: """
                    // 10번 반복
                    for i in 1...10 {
                        moveForward()
                    }
                    """,
                    visualExample: "repeat.circle.fill",
                    commonMistakes: [
                        "반복 횟수를 잘못 세기",
                        "중괄호 {} 빼먹기"
                    ]
                ),
                Concept(
                    id: "concept-for-loop",
                    title: "for 반복문",
                    explanation: """
                    for 반복문의 구조:
                    
                    for 변수 in 시작...끝 {
                        반복할 명령
                    }
                    
                    예: for i in 1...3 은 3번 반복합니다.
                    i는 1, 2, 3으로 바뀌면서 실행됩니다.
                    """,
                    codeExample: """
                    for i in 1...3 {
                        print(i)  // 1, 2, 3 출력
                    }
                    """,
                    visualExample: "arrow.triangle.2.circlepath",
                    commonMistakes: [
                        "1...3과 1..<3 혼동 (3번 vs 2번)",
                        "무한 반복 만들기"
                    ]
                )
            ],
            prerequisites: [
                "명령은 순서대로 실행된다"
            ],
            motivationQuestion: "나무 10그루를 베려면 코드를 10줄 써야 할까요?",
            stages: [
                LessonStage(
                    id: "lesson2-stage1",
                    number: 1,
                    title: "반복이 필요해!",
                    stageType: .tutorial,
                    goal: "보석 5개를 수집하세요",
                    description: """
                    일직선으로 보석 5개가 놓여있어요.
                    
                    먼저 반복문 없이 해보세요.
                    얼마나 많은 코드가 필요한지 느껴보세요!
                    """,
                    conceptsToLearn: ["concept-loop-need"],
                    newCommands: nil,
                    hints: [
                        "moveForward()와 collectGem()을 번갈아 사용하세요",
                        "총 몇 줄이 필요했나요?"
                    ],
                    successCriteria: "보석 5개 수집",
                    failureFeedback: nil,
                    isCompleted: false,
                    isLocked: false
                ),
                LessonStage(
                    id: "lesson2-stage2",
                    number: 2,
                    title: "for 반복문 배우기",
                    stageType: .tutorial,
                    goal: "반복문으로 같은 문제를 풀어보세요",
                    description: """
                    이번에는 for 반복문을 사용해보세요!
                    
                    for i in 1...5 {
                        // 반복할 명령
                    }
                    """,
                    conceptsToLearn: ["concept-for-loop"],
                    newCommands: ["for i in 1...N { }"],
                    hints: [
                        "for i in 1...5 를 사용하세요",
                        "중괄호 안에 moveForward()와 collectGem()을 넣으세요"
                    ],
                    successCriteria: "반복문 사용 + 보석 5개 수집",
                    failureFeedback: nil,
                    isCompleted: false,
                    isLocked: false
                ),
                LessonStage(
                    id: "lesson2-stage3",
                    number: 3,
                    title: "나무 베기",
                    stageType: .practice,
                    goal: "반복문으로 나무 3그루를 베세요",
                    description: """
                    새 명령어: chopTree()
                    나무 하나를 베려면 3번 찍어야 해요.
                    
                    반복문을 활용해보세요!
                    """,
                    conceptsToLearn: ["concept-for-loop"],
                    newCommands: ["chopTree()"],
                    hints: [
                        "나무 한 그루에 chopTree() 3번",
                        "나무가 3그루면 총 9번?"
                    ],
                    successCriteria: "나무 3그루 벌목",
                    failureFeedback: nil,
                    isCompleted: false,
                    isLocked: false
                )
            ],
            summary: """
            🎉 2단원 완료!
            
            배운 것:
            • 같은 작업을 반복할 때는 반복문을 사용합니다
            • for i in 1...N { } 으로 N번 반복할 수 있습니다
            • 반복문을 쓰면 코드가 짧아지고 실수가 줄어듭니다
            """
        ),
        
        // 3단원: 함수
        Lesson(
            id: "lesson-3-functions",
            unitNumber: 3,
            title: "함수",
            subtitle: "명령을 묶어서 재사용하기",
            learningObjectives: [
                "함수의 필요성을 이해한다",
                "함수를 정의하고 호출할 수 있다",
                "반복되는 패턴을 함수로 만들 수 있다"
            ],
            keyConcepts: [
                Concept(
                    id: "concept-function-need",
                    title: "함수의 필요성",
                    explanation: """
                    같은 동작을 여러 곳에서 해야 한다면?
                    
                    예: "앞으로 가서 보석 줍기"를 5군데서 해야 함
                    
                    매번 이렇게 쓰는 대신:
                    moveForward()
                    collectGem()
                    moveForward()
                    collectGem()
                    ...
                    
                    함수로 묶으면:
                    func collectAndMove() {
                        moveForward()
                        collectGem()
                    }
                    
                    collectAndMove()  // 한 줄로 끝!
                    collectAndMove()
                    """,
                    codeExample: """
                    func collectAndMove() {
                        moveForward()
                        collectGem()
                    }
                    """,
                    visualExample: "function",
                    commonMistakes: [
                        "함수 정의와 호출 혼동",
                        "함수 이름 뒤에 () 빼먹기"
                    ]
                )
            ],
            prerequisites: [
                "명령은 순서대로 실행된다",
                "for 반복문으로 반복할 수 있다"
            ],
            motivationQuestion: "같은 동작을 여러 곳에서 하려면 매번 다 써야 할까요?",
            stages: [
                LessonStage(
                    id: "lesson3-stage1",
                    number: 1,
                    title: "반복되는 패턴",
                    stageType: .tutorial,
                    goal: "같은 패턴이 반복되는 것을 찾아보세요",
                    description: """
                    4개의 모서리에 보석이 있어요.
                    각 모서리마다 같은 동작을 해야 해요.
                    
                    먼저 함수 없이 풀어보세요.
                    """,
                    conceptsToLearn: ["concept-function-need"],
                    newCommands: nil,
                    hints: ["각 모서리에서 같은 패턴이 보이나요?"],
                    successCriteria: "보석 4개 수집",
                    failureFeedback: nil,
                    isCompleted: false,
                    isLocked: false
                ),
                LessonStage(
                    id: "lesson3-stage2",
                    number: 2,
                    title: "첫 번째 함수",
                    stageType: .tutorial,
                    goal: "함수를 만들어서 같은 문제를 풀어보세요",
                    description: """
                    이제 함수를 만들어봅시다!
                    
                    func 함수이름() {
                        명령들
                    }
                    """,
                    conceptsToLearn: ["concept-function-need"],
                    newCommands: ["func 이름() { }"],
                    hints: [
                        "반복되는 패턴을 함수로 만드세요",
                        "함수를 정의한 후 호출하세요"
                    ],
                    successCriteria: "함수 정의 + 사용",
                    failureFeedback: nil,
                    isCompleted: false,
                    isLocked: false
                )
            ],
            summary: """
            🎉 3단원 완료!
            
            배운 것:
            • 반복되는 동작은 함수로 묶을 수 있습니다
            • func 이름() { } 으로 함수를 정의합니다
            • 함수이름() 으로 함수를 호출합니다
            """
        ),
        
        // 4단원: 변수
        Lesson(
            id: "lesson-4-variables",
            unitNumber: 4,
            title: "변수",
            subtitle: "값을 기억하고 사용하기",
            learningObjectives: [
                "변수의 필요성을 이해한다",
                "변수를 선언하고 값을 저장할 수 있다",
                "변수 값을 읽고 수정할 수 있다"
            ],
            keyConcepts: [
                Concept(
                    id: "concept-variable",
                    title: "변수란?",
                    explanation: """
                    변수는 값을 저장하는 상자입니다.
                    
                    var woodCount = 0  // 나무 개수를 저장하는 상자
                    
                    woodCount = woodCount + 1  // 값 증가
                    print(woodCount)  // 1 출력
                    
                    나중에 이 값을 사용할 수 있어요!
                    """,
                    codeExample: """
                    var gems = 0
                    
                    collectGem()
                    gems = gems + 1
                    
                    print("보석 \\(gems)개!")
                    """,
                    visualExample: "tray.fill",
                    commonMistakes: [
                        "var와 let 혼동",
                        "변수 이름 오타"
                    ]
                )
            ],
            prerequisites: [
                "순차 실행",
                "반복문",
                "함수"
            ],
            motivationQuestion: "수집한 자원이 몇 개인지 어떻게 알 수 있을까요?",
            stages: [
                LessonStage(
                    id: "lesson4-stage1",
                    number: 1,
                    title: "개수 세기",
                    stageType: .tutorial,
                    goal: "변수로 보석 개수를 세어보세요",
                    description: """
                    보석을 수집할 때마다 개수를 세봅시다!
                    
                    var gems = 0
                    gems = gems + 1
                    """,
                    conceptsToLearn: ["concept-variable"],
                    newCommands: ["var 이름 = 값"],
                    hints: ["collectGem() 후에 gems를 1 증가시키세요"],
                    successCriteria: "변수 사용 + 올바른 개수",
                    failureFeedback: nil,
                    isCompleted: false,
                    isLocked: false
                )
            ],
            summary: """
            🎉 4단원 완료!
            
            배운 것:
            • 변수는 값을 저장하는 상자입니다
            • var 이름 = 값 으로 변수를 만듭니다
            • 변수에 저장된 값을 읽고 수정할 수 있습니다
            """
        ),
        
        // 5단원: 조건문
        Lesson(
            id: "lesson-5-conditionals",
            unitNumber: 5,
            title: "조건문",
            subtitle: "상황에 따라 다르게 행동하기",
            learningObjectives: [
                "조건문의 필요성을 이해한다",
                "if 문을 사용할 수 있다",
                "조건에 따라 다른 코드를 실행할 수 있다"
            ],
            keyConcepts: [
                Concept(
                    id: "concept-conditional",
                    title: "조건문이란?",
                    explanation: """
                    상황에 따라 다른 행동을 해야 할 때!
                    
                    if 물이 깊으면 {
                        배를 만들자
                    } else {
                        다리를 놓자
                    }
                    
                    조건이 참이면 첫 번째 블록,
                    거짓이면 else 블록을 실행합니다.
                    """,
                    codeExample: """
                    if isOnGem() {
                        collectGem()
                    } else {
                        moveForward()
                    }
                    """,
                    visualExample: "arrow.triangle.branch",
                    commonMistakes: [
                        "조건 뒤에 중괄호 빼먹기",
                        "else if와 else 혼동"
                    ]
                )
            ],
            prerequisites: [
                "순차 실행",
                "반복문",
                "함수",
                "변수"
            ],
            motivationQuestion: "물이 깊으면 다리? 배? 어떻게 결정할까요?",
            stages: [
                LessonStage(
                    id: "lesson5-stage1",
                    number: 1,
                    title: "보석이 있을 때만",
                    stageType: .tutorial,
                    goal: "보석이 있는 칸에서만 수집하세요",
                    description: """
                    모든 칸에 보석이 있는 건 아니에요.
                    보석이 있는지 확인하고 수집해야 해요!
                    
                    if isOnGem() {
                        collectGem()
                    }
                    """,
                    conceptsToLearn: ["concept-conditional"],
                    newCommands: ["if 조건 { }", "isOnGem()"],
                    hints: ["isOnGem()은 보석이 있으면 true를 반환해요"],
                    successCriteria: "조건문 사용 + 모든 보석 수집",
                    failureFeedback: nil,
                    isCompleted: false,
                    isLocked: false
                )
            ],
            summary: """
            🎉 5단원 완료!
            
            배운 것:
            • 조건문으로 상황에 따라 다르게 행동합니다
            • if 조건 { } 으로 조건이 참일 때만 실행합니다
            • if-else로 두 가지 경우를 처리합니다
            """
        )
    ]
}
