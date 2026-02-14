import Foundation
import SwiftUI

// MARK: - Chapter Type
enum ChapterType: String, Codable {
    case prologue = "프롤로그"
    case story = "이야기"
    case epilogue = "에필로그"
    case bonus = "외전"
}

// MARK: - Episode (스테이지 역할)
struct Episode: Identifiable {
    let id: String
    let number: Int
    let title: String
    let subtitle: String
    let goal: String
    let story: String
    let dialogue: [DialogueLine]?
    let hints: [String]
    let newCommands: [String]
    let conceptsToLearn: [String]
    
    // 맵 설정
    let width: Int
    let depth: Int
    let tiles: [[Int]]
    let heights: [[Int]]
    let startX: Int
    let startZ: Int
    let startDirection: Direction
    let gems: [(Int, Int)]
    let switches: [(Int, Int)]
    
    var isCompleted: Bool = false
    var isLocked: Bool = false
    
    init(
        id: String,
        number: Int,
        title: String,
        subtitle: String = "",
        goal: String,
        story: String = "",
        dialogue: [DialogueLine]? = nil,
        hints: [String] = [],
        newCommands: [String] = [],
        conceptsToLearn: [String] = [],
        width: Int = 5,
        depth: Int = 5,
        tiles: [[Int]]? = nil,
        heights: [[Int]]? = nil,
        startX: Int = 1,
        startZ: Int = 3,
        startDirection: Direction = .north,
        gems: [(Int, Int)] = [(1, 1)],
        switches: [(Int, Int)] = [],
        isLocked: Bool = false
    ) {
        self.id = id
        self.number = number
        self.title = title
        self.subtitle = subtitle
        self.goal = goal
        self.story = story
        self.dialogue = dialogue
        self.hints = hints
        self.newCommands = newCommands
        self.conceptsToLearn = conceptsToLearn
        self.width = width
        self.depth = depth
        self.tiles = tiles ?? Self.defaultTiles(width: width, depth: depth)
        self.heights = heights ?? Array(repeating: Array(repeating: 0, count: width), count: depth)
        self.startX = startX
        self.startZ = startZ
        self.startDirection = startDirection
        self.gems = gems
        self.switches = switches
        self.isLocked = isLocked
    }
    
    private static func defaultTiles(width: Int, depth: Int) -> [[Int]] {
        var tiles = Array(repeating: Array(repeating: 0, count: width), count: depth)
        // 기본 직선 경로
        let midX = width / 2
        for z in 1..<(depth - 1) {
            tiles[z][midX] = 1
        }
        return tiles
    }
}

// MARK: - Dialogue Line
struct DialogueLine: Codable, Identifiable {
    let id: String
    let speaker: String
    let text: String
    let emotion: String?
    
    init(speaker: String, text: String, emotion: String? = nil) {
        self.id = UUID().uuidString
        self.speaker = speaker
        self.text = text
        self.emotion = emotion
    }
}

// MARK: - Chapter
struct Chapter: Identifiable {
    let id: String
    let number: Int
    let type: ChapterType
    let title: String
    let subtitle: String
    let description: String
    let icon: String
    let color: String
    var episodes: [Episode]
    
    var totalEpisodes: Int { episodes.count }
    var completedEpisodes: Int { episodes.filter { $0.isCompleted }.count }
    var progress: Double {
        guard totalEpisodes > 0 else { return 0 }
        return Double(completedEpisodes) / Double(totalEpisodes)
    }
    var isCompleted: Bool { completedEpisodes == totalEpisodes }
}

// MARK: - Chapter Manager
class ChapterManager: ObservableObject {
    static let shared = ChapterManager()
    
    @Published var chapters: [Chapter]
    @Published var completedEpisodes: Set<String> = []
    
    private init() {
        chapters = Self.createAllChapters()
        loadProgress()
    }
    
    func completeEpisode(_ episodeId: String) {
        completedEpisodes.insert(episodeId)
        saveProgress()
        
        // 다음 에피소드 잠금 해제
        for i in chapters.indices {
            for j in chapters[i].episodes.indices {
                if chapters[i].episodes[j].id == episodeId {
                    chapters[i].episodes[j].isCompleted = true
                    if j + 1 < chapters[i].episodes.count {
                        chapters[i].episodes[j + 1].isLocked = false
                    }
                }
            }
        }
    }
    
    func isEpisodeCompleted(_ episodeId: String) -> Bool {
        completedEpisodes.contains(episodeId)
    }
    
    private func saveProgress() {
        UserDefaults.standard.set(Array(completedEpisodes), forKey: "completedEpisodes")
    }
    
    private func loadProgress() {
        if let saved = UserDefaults.standard.array(forKey: "completedEpisodes") as? [String] {
            completedEpisodes = Set(saved)
            for i in chapters.indices {
                for j in chapters[i].episodes.indices {
                    if completedEpisodes.contains(chapters[i].episodes[j].id) {
                        chapters[i].episodes[j].isCompleted = true
                    }
                    if j == 0 {
                        chapters[i].episodes[j].isLocked = false
                    }
                    if j > 0 && chapters[i].episodes[j-1].isCompleted {
                        chapters[i].episodes[j].isLocked = false
                    }
                }
            }
        }
    }
    
    // MARK: - All Chapters
    private static func createAllChapters() -> [Chapter] {
        [
            createPrologue(),
            createChapter1(),
            createChapter2(),
            createChapter3(),
            createChapter4(),
            createChapter5(),
            createChapter6(),
            createChapter7(),
            createEpilogue(),
        ]
    }
    
    // MARK: - 프롤로그: 깨어남
    private static func createPrologue() -> Chapter {
        Chapter(
            id: "prologue",
            number: 0,
            type: .prologue,
            title: "깨어남",
            subtitle: "잊힌 코드의 시작",
            description: "1000년의 잠에서 깨어난 주인공이 바이트를 만나 세계의 비밀을 알게 됩니다.",
            icon: "sunrise.fill",
            color: "orange",
            episodes: [
                Episode(
                    id: "prologue-1",
                    number: 1,
                    title: "눈을 뜨다",
                    goal: "앞으로 이동하여 빛나는 물체에 다가가세요.",
                    story: "눈을 떴다. 낯선 곳이다.\n\n주변은 돌과 이끼로 가득하고, 저 멀리 무언가 빛나고 있다.",
                    dialogue: [
                        DialogueLine(speaker: "나레이션", text: "어둠 속에서 의식이 돌아온다."),
                        DialogueLine(speaker: "나레이션", text: "눈을 떴다. 낯선 곳이다."),
                        DialogueLine(speaker: "나레이션", text: "주변은 무너진 돌기둥과 이끼로 가득하다."),
                        DialogueLine(speaker: "나레이션", text: "저 멀리... 무언가 희미하게 빛나고 있다."),
                        DialogueLine(speaker: "???", text: "..."),
                        DialogueLine(speaker: "???", text: "...드디어 일어났구나."),
                        DialogueLine(speaker: "나레이션", text: "어디선가 목소리가 들린다."),
                        DialogueLine(speaker: "???", text: "오래 기다렸어. 정말 오래."),
                        DialogueLine(speaker: "???", text: "저기 빛나는 게 보이지? 가까이 가봐."),
                        DialogueLine(speaker: "???", text: "moveForward()라고 입력하면 앞으로 갈 수 있어."),
                    ],
                    hints: ["moveForward()를 사용해서 앞으로 이동하세요."],
                    newCommands: ["moveForward()"],
                    width: 5, depth: 5,
                    tiles: [
                        [0, 0, 0, 0, 0],
                        [0, 1, 0, 0, 0],
                        [0, 1, 0, 0, 0],
                        [0, 1, 0, 0, 0],
                        [0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 3,
                    gems: [(1, 1)],
                    isLocked: false
                ),
                Episode(
                    id: "prologue-2",
                    number: 2,
                    title: "바이트",
                    goal: "바이트를 따라 코어 조각을 수집하세요.",
                    story: "작고 동그란 존재가 내 앞에 떠 있다.\n\n\"난 바이트. 널 기다리고 있었어.\"",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "난 바이트야. 이 세계의 안내자지."),
                        DialogueLine(speaker: "바이트", text: "넌 1000년 동안 잠들어 있었어."),
                        DialogueLine(speaker: "바이트", text: "저 빛나는 건 코어 조각이야. collectGem()으로 주워봐!"),
                    ],
                    hints: ["collectGem()으로 코어 조각을 수집하세요."],
                    newCommands: ["collectGem()"],
                    width: 5, depth: 5,
                    tiles: [
                        [0, 0, 0, 0, 0],
                        [0, 1, 0, 0, 0],
                        [0, 1, 0, 0, 0],
                        [0, 1, 0, 0, 0],
                        [0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 3,
                    gems: [(1, 1)],
                    isLocked: true
                ),
                Episode(
                    id: "prologue-3",
                    number: 3,
                    title: "첫 번째 조각",
                    goal: "방향을 바꿔 숨겨진 코어 조각을 찾으세요.",
                    story: "바이트가 말한다.\n\n\"길이 꺾여 있어. turnLeft()로 방향을 바꿀 수 있어.\"",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "이 세계에는 더 많은 코어 조각이 숨겨져 있어."),
                        DialogueLine(speaker: "바이트", text: "turnLeft()로 왼쪽으로 돌 수 있어!"),
                    ],
                    hints: ["turnLeft()로 방향을 바꾸세요."],
                    newCommands: ["turnLeft()"],
                    width: 5, depth: 5,
                    tiles: [
                        [0, 0, 0, 0, 0],
                        [0, 1, 1, 0, 0],
                        [0, 1, 0, 0, 0],
                        [0, 1, 0, 0, 0],
                        [0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 3,
                    gems: [(2, 1)],
                    isLocked: true
                ),
                Episode(
                    id: "prologue-4",
                    number: 4,
                    title: "잊힌 길",
                    goal: "스위치를 작동시켜 문을 열고 코어 조각을 수집하세요.",
                    story: "오래된 장치가 보인다. 1000년 동안 아무도 건드리지 않았을 것이다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "저건 고대의 스위치야."),
                        DialogueLine(speaker: "바이트", text: "toggleSwitch()로 작동시킬 수 있어."),
                    ],
                    hints: ["toggleSwitch()로 스위치를 켜세요."],
                    newCommands: ["toggleSwitch()"],
                    width: 5, depth: 5,
                    tiles: [
                        [0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 0],
                        [0, 1, 0, 1, 0],
                        [0, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 3,
                    gems: [(1, 1)],
                    switches: [(3, 1)],
                    isLocked: true
                ),
            ]
        )
    }
    
    // MARK: - 챕터 1: 태초의 정원
    private static func createChapter1() -> Chapter {
        Chapter(
            id: "chapter-1",
            number: 1,
            type: .story,
            title: "태초의 정원",
            subtitle: "순차 실행의 땅",
            description: "모든 것에는 순서가 있다. 씨앗을 뿌리고, 물을 주고, 그리고 기다린다.",
            icon: "leaf.fill",
            color: "green",
            episodes: [
                Episode(
                    id: "ch1-1", number: 1,
                    title: "시든 꽃",
                    goal: "정원사를 도와 꽃에 물을 주세요.",
                    story: "황폐해진 정원. 한때 아름다웠을 꽃들이 시들어 있다.\n\n정원사 NPC: \"순서대로 해야 해. 순서가 중요하단다.\"",
                    conceptsToLearn: ["순차실행"],
                    isLocked: false
                ),
                Episode(
                    id: "ch1-2", number: 2,
                    title: "물의 순서",
                    goal: "올바른 순서로 3개의 꽃에 물을 주세요.",
                    story: "꽃이 피어나려면 정확한 순서가 필요하다.",
                    conceptsToLearn: ["순서의중요성"]
                ),
                Episode(
                    id: "ch1-3", number: 3,
                    title: "잘못된 레시피",
                    goal: "순서가 잘못된 코드를 올바르게 수정하세요.",
                    story: "\"순서를 틀리면 다른 결과가 나온단다.\""
                ),
                Episode(
                    id: "ch1-4", number: 4,
                    title: "정원의 문",
                    goal: "순서대로 스위치를 눌러 문을 여세요.",
                    story: "세 개의 스위치. 올바른 순서로 눌러야만 문이 열린다."
                ),
                Episode(
                    id: "ch1-5", number: 5,
                    title: "⭐ 정원사의 시험",
                    subtitle: "챕터 보스",
                    goal: "시든 정원 전체를 복원하세요.",
                    story: "정원사의 마지막 시험. 배운 모든 것을 활용할 때다."
                ),
            ]
        )
    }
    
    // MARK: - 챕터 2: 루프의 탑
    private static func createChapter2() -> Chapter {
        Chapter(
            id: "chapter-2",
            number: 2,
            type: .story,
            title: "루프의 탑",
            subtitle: "반복의 땅",
            description: "탑의 계단은 끝이 없어 보였다. 하지만 똑같은 동작의 반복뿐이었다.",
            icon: "arrow.trianglehead.2.clockwise.rotate.90",
            color: "blue",
            episodes: [
                Episode(
                    id: "ch2-1", number: 1,
                    title: "끝없는 계단",
                    goal: "99층 탑의 첫 10개 계단을 올라가세요.",
                    story: "거대한 탑이 하늘 높이 솟아 있다.\n\n바이트: \"99층이라니... 일일이 올라가면 날이 새겠어.\"",
                    conceptsToLearn: ["반복의필요성"],
                    isLocked: false
                ),
                Episode(
                    id: "ch2-2", number: 2,
                    title: "탑지기의 조언",
                    goal: "탑지기의 힌트를 따라 반복 패턴을 찾으세요.",
                    story: "탑지기: \"같은 일을 반복한다면, 더 좋은 방법이 있지.\""
                ),
                Episode(
                    id: "ch2-3", number: 3,
                    title: "반복의 마법",
                    goal: "for 문을 사용해 계단을 올라가세요.",
                    story: "드디어 반복의 비밀을 알게 되었다.",
                    newCommands: ["for i in 1...n { }"],
                    conceptsToLearn: ["for문"]
                ),
                Episode(
                    id: "ch2-4", number: 4,
                    title: "이중 나선",
                    goal: "반복 안의 반복으로 복잡한 패턴을 해결하세요.",
                    story: "탑 안에 또 다른 탑. 반복 속의 반복이 필요하다.",
                    conceptsToLearn: ["중첩반복"]
                ),
                Episode(
                    id: "ch2-5", number: 5,
                    title: "멈춰야 할 때",
                    goal: "정확한 횟수만큼만 반복하세요.",
                    story: "무한히 반복하면 안 된다. 언제 멈출지 아는 것이 중요하다."
                ),
                Episode(
                    id: "ch2-6", number: 6,
                    title: "⭐ 탑의 정상",
                    subtitle: "챕터 보스",
                    goal: "반복문을 활용해 99층까지 올라가세요.",
                    story: "정상에서 무엇이 기다리고 있을까?"
                ),
            ]
        )
    }
    
    // MARK: - 챕터 3: 갈림길의 숲
    private static func createChapter3() -> Chapter {
        Chapter(
            id: "chapter-3",
            number: 3,
            type: .story,
            title: "갈림길의 숲",
            subtitle: "조건의 땅",
            description: "숲에는 수많은 갈림길이 있었다. 어떤 길을 선택하느냐에 따라 도착지가 달랐다.",
            icon: "arrow.triangle.branch",
            color: "purple",
            episodes: [
                Episode(
                    id: "ch3-1", number: 1,
                    title: "안개 낀 숲",
                    goal: "안개 속에서 길을 찾으세요.",
                    story: "짙은 안개가 앞을 가린다. 길을 잃은 여행자들이 헤매고 있다.",
                    conceptsToLearn: ["조건의필요성"],
                    isLocked: false
                ),
                Episode(
                    id: "ch3-2", number: 2,
                    title: "현자의 질문",
                    goal: "현자의 질문에 조건으로 답하세요.",
                    story: "숲의 현자: \"만약 ~라면, 어떻게 하겠느냐?\""
                ),
                Episode(
                    id: "ch3-3", number: 3,
                    title: "두 갈래 길",
                    goal: "if-else로 올바른 길을 선택하세요.",
                    story: "두 갈래 길. 하나는 목적지로, 하나는 막다른 길로.",
                    newCommands: ["if", "else"],
                    conceptsToLearn: ["if-else"]
                ),
                Episode(
                    id: "ch3-4", number: 4,
                    title: "세 갈래 길",
                    goal: "else if로 세 가지 경우를 처리하세요.",
                    story: "이번엔 세 갈래 길이다.",
                    newCommands: ["else if"],
                    conceptsToLearn: ["else-if"]
                ),
                Episode(
                    id: "ch3-5", number: 5,
                    title: "거짓말쟁이 표지판",
                    goal: "논리 연산자로 진실을 찾으세요.",
                    story: "표지판 중 하나는 항상 거짓말을 한다.",
                    newCommands: ["&&", "||", "!"],
                    conceptsToLearn: ["논리연산자"]
                ),
                Episode(
                    id: "ch3-6", number: 6,
                    title: "숲의 심장부",
                    goal: "복잡한 조건을 조합해 길을 찾으세요.",
                    story: "여러 조건이 얽혀 있다."
                ),
                Episode(
                    id: "ch3-7", number: 7,
                    title: "⭐ 안개를 걷어라",
                    subtitle: "챕터 보스",
                    goal: "조건문을 활용해 숲을 탈출하세요.",
                    story: "안개가 걷히고, 출구가 보인다."
                ),
            ]
        )
    }
    
    // MARK: - 챕터 4: 기억의 도서관
    private static func createChapter4() -> Chapter {
        Chapter(
            id: "chapter-4",
            number: 4,
            type: .story,
            title: "기억의 도서관",
            subtitle: "변수의 땅",
            description: "이곳에는 모든 것이 기록되어 있었다. 하지만 누군가 이름을 지워버렸다.",
            icon: "books.vertical.fill",
            color: "brown",
            episodes: [
                Episode(
                    id: "ch4-1", number: 1,
                    title: "이름 없는 책들",
                    goal: "도서관의 혼란을 파악하세요.",
                    story: "사서: \"책들의 이름이 모두 사라졌어요. 무엇이 무엇인지 알 수가 없어요.\"",
                    conceptsToLearn: ["변수의필요성"],
                    isLocked: false
                ),
                Episode(
                    id: "ch4-2", number: 2,
                    title: "상자에 담긴 비밀",
                    goal: "변수에 값을 저장하세요.",
                    story: "\"변수는 이름이 붙은 상자야. 무엇이든 담을 수 있지.\"",
                    newCommands: ["var name = value"],
                    conceptsToLearn: ["변수선언"]
                ),
                Episode(
                    id: "ch4-3", number: 3,
                    title: "바뀌는 숫자",
                    goal: "변수의 값을 변경하세요.",
                    story: "상자 안의 내용물은 바꿀 수 있다.",
                    conceptsToLearn: ["변수변경"]
                ),
                Episode(
                    id: "ch4-4", number: 4,
                    title: "잊힌 공식",
                    goal: "변수를 사용해 계산하세요.",
                    story: "고대의 공식이 적힌 책. 변수를 대입해야 답을 알 수 있다.",
                    conceptsToLearn: ["연산"]
                ),
                Episode(
                    id: "ch4-5", number: 5,
                    title: "이름의 힘",
                    goal: "의미 있는 변수 이름을 지으세요.",
                    story: "좋은 이름은 코드를 이해하기 쉽게 만든다.",
                    conceptsToLearn: ["네이밍"]
                ),
                Episode(
                    id: "ch4-6", number: 6,
                    title: "⭐ 도서관 재정리",
                    subtitle: "챕터 보스",
                    goal: "변수를 활용해 도서관 카탈로그를 복원하세요.",
                    story: "모든 책에 이름을 되찾아주자."
                ),
            ]
        )
    }
    
    // MARK: - 챕터 5: 기능의 공장
    private static func createChapter5() -> Chapter {
        Chapter(
            id: "chapter-5",
            number: 5,
            type: .story,
            title: "기능의 공장",
            subtitle: "함수의 땅",
            description: "한때 이 공장은 모든 것을 자동으로 만들어냈다. 설계도만 있다면.",
            icon: "gearshape.2.fill",
            color: "gray",
            episodes: [
                Episode(
                    id: "ch5-1", number: 1,
                    title: "멈춰버린 기계",
                    goal: "공장의 상태를 파악하세요.",
                    story: "공장장: \"같은 코드를 매번 다시 쓰고 있었어. 너무 비효율적이었지.\"",
                    conceptsToLearn: ["함수의필요성"],
                    isLocked: false
                ),
                Episode(
                    id: "ch5-2", number: 2,
                    title: "같은 작업, 다른 기계",
                    goal: "반복되는 코드 패턴을 찾으세요.",
                    story: "여러 기계가 같은 일을 하고 있다. 이걸 하나로 묶을 수 있지 않을까?"
                ),
                Episode(
                    id: "ch5-3", number: 3,
                    title: "설계도 그리기",
                    goal: "함수를 정의하세요.",
                    story: "설계도 = 함수. 한 번 그려두면 여러 번 사용할 수 있다.",
                    newCommands: ["func name() { }"],
                    conceptsToLearn: ["함수정의"]
                ),
                Episode(
                    id: "ch5-4", number: 4,
                    title: "조립 라인",
                    goal: "함수를 호출하세요.",
                    story: "설계도가 있으면 기계를 가동할 수 있다.",
                    conceptsToLearn: ["함수호출"]
                ),
                Episode(
                    id: "ch5-5", number: 5,
                    title: "주문 제작",
                    goal: "매개변수가 있는 함수를 만드세요.",
                    story: "같은 설계도로 다른 결과물을 만들 수 있다. 입력값만 바꾸면.",
                    newCommands: ["func name(param) { }"],
                    conceptsToLearn: ["매개변수"]
                ),
                Episode(
                    id: "ch5-6", number: 6,
                    title: "완성품 배달",
                    goal: "값을 반환하는 함수를 만드세요.",
                    story: "함수가 결과물을 돌려준다.",
                    newCommands: ["return"],
                    conceptsToLearn: ["반환값"]
                ),
                Episode(
                    id: "ch5-7", number: 7,
                    title: "⭐ 공장 재가동",
                    subtitle: "챕터 보스",
                    goal: "함수를 활용해 공장 전체를 자동화하세요.",
                    story: "공장이 다시 돌아간다!"
                ),
            ]
        )
    }
    
    // MARK: - 챕터 6: 버그의 늪
    private static func createChapter6() -> Chapter {
        Chapter(
            id: "chapter-6",
            number: 6,
            type: .story,
            title: "버그의 늪",
            subtitle: "디버깅의 땅",
            description: "이곳은 버그가 시작된 곳이다. 무언가 잘못되었고, 세계가 멈췄다.",
            icon: "ladybug.fill",
            color: "red",
            episodes: [
                Episode(
                    id: "ch6-1", number: 1,
                    title: "오염된 땅",
                    goal: "늪의 이상 현상을 조사하세요.",
                    story: "검은 안개가 피어오른다. 무언가 잘못되었다.",
                    conceptsToLearn: ["버그란"],
                    isLocked: false
                ),
                Episode(
                    id: "ch6-2", number: 2,
                    title: "버그의 정체",
                    goal: "버그가 무엇인지 이해하세요.",
                    story: "바이트: \"버그는 코드의 실수야. 예상과 다르게 동작하게 만들지.\""
                ),
                Episode(
                    id: "ch6-3", number: 3,
                    title: "흔적을 따라서",
                    goal: "에러 메시지를 읽고 문제를 찾으세요.",
                    story: "에러 메시지는 단서를 준다. 잘 읽어보면 문제가 어디 있는지 알 수 있다.",
                    conceptsToLearn: ["에러메시지"]
                ),
                Episode(
                    id: "ch6-4", number: 4,
                    title: "한 발짝씩",
                    goal: "코드를 한 줄씩 실행해 문제를 찾으세요.",
                    story: "한 줄씩 따라가보면 어디서 잘못됐는지 보인다.",
                    conceptsToLearn: ["단계별실행"]
                ),
                Episode(
                    id: "ch6-5", number: 5,
                    title: "기대와 현실",
                    goal: "예상 결과와 실제 결과를 비교하세요.",
                    story: "\"이렇게 될 줄 알았는데...\" 기대와 현실의 차이가 버그다.",
                    conceptsToLearn: ["예상vs현실"]
                ),
                Episode(
                    id: "ch6-6", number: 6,
                    title: "⭐ 늪의 정화",
                    subtitle: "챕터 보스",
                    goal: "첫 번째 버그를 찾아 수정하세요.",
                    story: "버그를 잡으니 검은 안개가 걷힌다."
                ),
            ]
        )
    }
    
    // MARK: - 챕터 7: 알고리즘 성채
    private static func createChapter7() -> Chapter {
        Chapter(
            id: "chapter-7",
            number: 7,
            type: .story,
            title: "알고리즘 성채",
            subtitle: "설계의 땅",
            description: "이 성은 위대한 프로그래머들의 마지막 보루였다. 모든 지혜가 이곳에 모여 있다.",
            icon: "building.columns.fill",
            color: "indigo",
            episodes: [
                Episode(
                    id: "ch7-1", number: 1,
                    title: "성문 앞에서",
                    goal: "거대한 퍼즐의 전체 구조를 파악하세요.",
                    story: "성문에는 복잡한 퍼즐이 있다. 한 번에 풀 수 없어 보인다.",
                    conceptsToLearn: ["문제분석"],
                    isLocked: false
                ),
                Episode(
                    id: "ch7-2", number: 2,
                    title: "조각난 지도",
                    goal: "큰 문제를 작은 문제로 나누세요.",
                    story: "큰 지도를 작은 조각으로 나누면 각각 해결할 수 있다.",
                    conceptsToLearn: ["분해"]
                ),
                Episode(
                    id: "ch7-3", number: 3,
                    title: "반복되는 문양",
                    goal: "문양의 패턴을 찾으세요.",
                    story: "벽에 새겨진 문양들. 반복되는 패턴이 보인다.",
                    conceptsToLearn: ["패턴인식"]
                ),
                Episode(
                    id: "ch7-4", number: 4,
                    title: "핵심을 찾아라",
                    goal: "불필요한 것을 제거하고 핵심만 남기세요.",
                    story: "복잡해 보이지만 핵심은 간단하다.",
                    conceptsToLearn: ["추상화"]
                ),
                Episode(
                    id: "ch7-5", number: 5,
                    title: "계획 세우기",
                    goal: "단계별 해결 계획을 세우세요.",
                    story: "알고리즘 = 단계별 해결책. 계획을 세우고 실행하자.",
                    conceptsToLearn: ["알고리즘설계"]
                ),
                Episode(
                    id: "ch7-6", number: 6,
                    title: "더 나은 길",
                    goal: "더 효율적인 방법을 찾으세요.",
                    story: "답은 하나가 아니다. 더 빠르고 효율적인 길이 있다.",
                    conceptsToLearn: ["최적화"]
                ),
                Episode(
                    id: "ch7-7", number: 7,
                    title: "⭐ 성의 주인",
                    subtitle: "챕터 보스",
                    goal: "모든 컴퓨팅 사고를 활용해 성문을 여세요.",
                    story: "분해, 패턴, 추상화, 알고리즘. 모든 것을 활용할 때다."
                ),
            ]
        )
    }
    
    // MARK: - 에필로그: 세계의 심장
    private static func createEpilogue() -> Chapter {
        Chapter(
            id: "epilogue",
            number: 8,
            type: .epilogue,
            title: "세계의 심장",
            subtitle: "최종장",
            description: "모든 코어 조각이 모였다. 이제 세계를 다시 시작할 시간이다.",
            icon: "heart.fill",
            color: "pink",
            episodes: [
                Episode(
                    id: "epilogue-1", number: 1,
                    title: "코어로 가는 길",
                    goal: "모든 능력을 활용해 세계의 심장에 도달하세요.",
                    story: "지금까지 배운 모든 것이 필요하다.",
                    isLocked: false
                ),
                Episode(
                    id: "epilogue-2", number: 2,
                    title: "마지막 버그",
                    goal: "세계를 멈추게 한 원인을 찾으세요.",
                    story: "1000년 전의 버그. 그 정체가 드러난다."
                ),
                Episode(
                    id: "epilogue-3", number: 3,
                    title: "리부트",
                    goal: "코드를 다시 작성하세요.",
                    story: "잘못된 코드를 고치고, 세계를 다시 시작한다."
                ),
                Episode(
                    id: "epilogue-4", number: 4,
                    title: "🏆 새로운 시작",
                    subtitle: "엔딩",
                    goal: "세계를 복원하세요.",
                    story: "빛이 돌아온다. 세계가 다시 움직이기 시작한다.\n\n바이트: \"고마워. 네 덕분에 세계가 돌아왔어.\"\n\n하지만 이것은 끝이 아니라 새로운 시작이다..."
                ),
            ]
        )
    }
}

// MARK: - Episode to LevelDefinition Converter
extension Episode {
    func toLevelDefinition() -> LevelDefinition {
        let tileTypes: [[TileType]] = tiles.map { row in
            row.map { $0 == 0 ? TileType.empty : TileType.ground }
        }
        
        return LevelDefinition(
            title: title,
            subtitle: subtitle,
            goal: goal,
            description: story,
            width: width,
            depth: depth,
            tiles: tileTypes,
            heights: heights,
            startX: startX,
            startZ: startZ,
            startDirection: startDirection,
            gems: gems,
            switches: switches,
            hints: hints
        )
    }
}
