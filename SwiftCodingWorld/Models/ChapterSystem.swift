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
    let npcs: [(String, Int, Int)]  // (npcId, x, z)

    // 🛠️ 개발자 쇼케이스 모드
    let showcaseMode: ShowcaseMode
    
    // 🎨 커스텀 바닥 타입 맵 (직접 지정)
    let groundTypes: [[GroundType]]?
    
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
        npcs: [(String, Int, Int)] = [],
        showcaseMode: ShowcaseMode = .none,
        groundTypes: [[GroundType]]? = nil,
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
        self.npcs = npcs
        self.showcaseMode = showcaseMode
        self.groundTypes = groundTypes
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
            createDevShowcase(),  // 🛠️ 개발자용 쇼케이스 (첫 번째로 이동)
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
            description: "눈을 떴다. 어디인지 모르겠다. 흐릿한 기억 속에서, 희미한 빛이 보인다.",
            icon: "sunrise.fill",
            color: "orange",
            episodes: [
                // ═══════════════════════════════════════════════════════
                // EP 0-1: 눈을 뜨다 - 블록 드래그 + moveForward
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "prologue-1",
                    number: 1,
                    title: "눈을 뜨다",
                    subtitle: "첫 발걸음",
                    goal: "앞으로 이동해 빛에 다가가세요.",
                    story: "어둠 속에서 의식이 돌아온다.\n\n눈을 떴다. 낯선 곳이다.\n주변은 무너진 돌기둥과 이끼로 가득하다.\n\n저 멀리... 무언가 희미하게 빛나고 있다.",
                    dialogue: [
                        DialogueLine(speaker: "", text: "..."),
                        DialogueLine(speaker: "", text: "...들려?"),
                        DialogueLine(speaker: "", text: "드디어 깨어났구나."),
                        DialogueLine(speaker: "", text: "오래 기다렸어. 정말 오래."),
                        DialogueLine(speaker: "", text: "여기가 어딘지 궁금하겠지."),
                        DialogueLine(speaker: "", text: "나도 잘 모르겠어. 기억이... 흐릿해."),
                        DialogueLine(speaker: "", text: "일단 움직여봐."),
                        DialogueLine(speaker: "", text: "왼쪽에 있는 '앞으로 가기' 블록을 코드 영역으로 드래그해봐."),
                    ],
                    hints: [
                        "왼쪽 블록 팔레트에서 '앞으로 가기' 블록을 찾으세요.",
                        "블록을 클릭하거나 드래그해서 오른쪽 코드 영역에 추가하세요.",
                        "▶ 실행 버튼을 눌러 코드를 실행하세요."
                    ],
                    newCommands: ["moveForward()"],
                    conceptsToLearn: ["블록 드래그", "코드 실행"],
                    width: 3, depth: 4,
                    tiles: [
                        [0, 0, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                    ],
                    startX: 1, startZ: 3, startDirection: .north,
                    gems: [(1, 1)],
                    isLocked: false
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 0-2: 빛나는 것 - 블록 조합 + collectGem
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "prologue-2",
                    number: 2,
                    title: "빛나는 것",
                    subtitle: "코어 조각",
                    goal: "코어 조각에 다가가 수집하세요.",
                    story: "빛나는 것에 다가갔다.\n\n작고 따뜻한 빛. 손을 뻗으면 닿을 것 같다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "저기 빛나는 게 보여?"),
                        DialogueLine(speaker: "바이트", text: "코어 조각이야. 이 세계의... 기억 같은 거랄까."),
                        DialogueLine(speaker: "바이트", text: "코어를 모으면 무언가 알 수 있을지도 몰라."),
                        DialogueLine(speaker: "바이트", text: "앞으로 가서 '보석 줍기' 블록으로 주워봐."),
                        DialogueLine(speaker: "바이트", text: "블록 여러 개를 순서대로 놓으면 차례로 실행돼."),
                    ],
                    hints: [
                        "'앞으로 가기' 블록 2개를 추가하세요.",
                        "마지막에 '보석 줍기' 블록을 추가하세요.",
                        "블록은 위에서 아래로 순서대로 실행됩니다."
                    ],
                    newCommands: ["collectGem()"],
                    conceptsToLearn: ["순차 실행", "블록 조합"],
                    width: 3, depth: 5,
                    tiles: [
                        [0, 0, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                    ],
                    startX: 1, startZ: 4, startDirection: .north,
                    gems: [(1, 1)],
                    isLocked: true
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 0-3: 방향을 잃다 - turnLeft / turnRight
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "prologue-3",
                    number: 3,
                    title: "방향을 잃다",
                    subtitle: "회전",
                    goal: "방향을 바꿔 코어 조각을 찾으세요.",
                    story: "길이 꺾여 있다.\n\n직진만으로는 갈 수 없는 곳이 있다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "길이 꺾여있네."),
                        DialogueLine(speaker: "바이트", text: "그냥 앞으로만 갈 순 없어."),
                        DialogueLine(speaker: "바이트", text: "'왼쪽으로 돌기'를 써봐."),
                        DialogueLine(speaker: "바이트", text: "방향을 바꿀 수 있어."),
                    ],
                    hints: [
                        "앞으로 간 후 '왼쪽으로 돌기'로 방향을 바꾸세요.",
                        "방향을 바꾼 후 다시 앞으로 가세요.",
                        "마지막에 '보석 줍기'를 잊지 마세요."
                    ],
                    newCommands: ["turnLeft()", "turnRight()"],
                    conceptsToLearn: ["방향 전환"],
                    width: 4, depth: 4,
                    tiles: [
                        [0, 0, 0, 0],
                        [0, 1, 1, 0],
                        [0, 1, 0, 0],
                        [0, 1, 0, 0],
                    ],
                    startX: 1, startZ: 3, startDirection: .north,
                    gems: [(2, 1)],
                    isLocked: true
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 0-4: 잊힌 문 - toggleSwitch
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "prologue-4",
                    number: 4,
                    title: "잊힌 문",
                    subtitle: "스위치",
                    goal: "코어 조각을 수집하고 게이트를 활성화하세요.",
                    story: "오래된 장치가 보인다.\n\n1000년 동안 아무도 건드리지 않았을 것이다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "저건... 게이트야."),
                        DialogueLine(speaker: "바이트", text: "옛날엔 이 세계 곳곳을 연결했던 문이지."),
                        DialogueLine(speaker: "바이트", text: "지금은 꺼져있어."),
                        DialogueLine(speaker: "바이트", text: "'스위치 누르기' 블록으로 다시 켤 수 있을 거야."),
                    ],
                    hints: [
                        "먼저 코어 조각을 수집하세요.",
                        "그 다음 게이트(스위치) 위치로 이동하세요.",
                        "'스위치 누르기' 블록으로 게이트를 활성화하세요."
                    ],
                    newCommands: ["toggleSwitch()"],
                    conceptsToLearn: ["상호작용"],
                    width: 5, depth: 5,
                    tiles: [
                        [0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 0],
                        [0, 1, 0, 1, 0],
                        [0, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 3, startDirection: .north,
                    gems: [(1, 1)],
                    switches: [(3, 1)],
                    isLocked: true
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 0-5: 반복되는 길 - repeatTimes (for문)
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "prologue-5",
                    number: 5,
                    title: "반복되는 길",
                    subtitle: "반복",
                    goal: "반복 블록을 사용해 긴 길을 효율적으로 이동하세요.",
                    story: "긴 길이 펼쳐져 있다.\n\n같은 동작을 계속 반복하는 건... 비효율적이야.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "긴 길이네."),
                        DialogueLine(speaker: "바이트", text: "같은 블록을 여러 번 놓는 건 비효율적이야."),
                        DialogueLine(speaker: "바이트", text: "'반복' 블록을 써봐."),
                        DialogueLine(speaker: "바이트", text: "안에 넣은 명령을 여러 번 실행해줘."),
                        DialogueLine(speaker: "바이트", text: "반복 블록을 놓고, 그 안에 다른 블록을 드래그해봐."),
                    ],
                    hints: [
                        "'반복' 블록을 코드 영역에 추가하세요.",
                        "반복 횟수를 5로 설정하세요.",
                        "'앞으로 가기' 블록을 반복 블록 안에 드래그하세요.",
                        "마지막에 '보석 줍기' 블록을 추가하세요."
                    ],
                    newCommands: ["repeat(n) { }"],
                    conceptsToLearn: ["반복문", "for문"],
                    width: 3, depth: 8,
                    tiles: [
                        [0, 0, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                    ],
                    startX: 1, startZ: 7, startDirection: .north,
                    gems: [(1, 1)],
                    isLocked: true
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 0-6: 갈림길 - ifThen (조건문)
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "prologue-6",
                    number: 6,
                    title: "갈림길",
                    subtitle: "조건",
                    goal: "조건에 따라 다르게 행동하세요.",
                    story: "여러 개의 코어 조각이 흩어져 있다.\n\n어떤 곳에는 있고, 어떤 곳에는 없다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "여기서 어디로 가야 하지?"),
                        DialogueLine(speaker: "바이트", text: "코어가 있는 곳... 감지할 수 있어."),
                        DialogueLine(speaker: "바이트", text: "'만약 ~라면' 블록을 써봐."),
                        DialogueLine(speaker: "바이트", text: "보석 위에 있을 때만 줍도록 할 수 있어."),
                        DialogueLine(speaker: "바이트", text: "조건이 맞을 때만 안의 명령이 실행돼."),
                    ],
                    hints: [
                        "'반복' 블록으로 여러 칸을 이동하세요.",
                        "'만약 ~라면' 블록을 반복 안에 넣으세요.",
                        "조건을 '보석 위에 있으면'으로 설정하세요.",
                        "'보석 줍기' 블록을 조건 안에 넣으세요."
                    ],
                    newCommands: ["if (condition) { }"],
                    conceptsToLearn: ["조건문", "if문"],
                    width: 3, depth: 6,
                    tiles: [
                        [0, 0, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                        [0, 1, 0],
                    ],
                    startX: 1, startZ: 5, startDirection: .north,
                    gems: [(1, 1), (1, 3)],  // 두 곳에 보석
                    isLocked: true
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 0-7: 패턴의 기억 - 커스텀 블록 만들기
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "prologue-7",
                    number: 7,
                    title: "패턴의 기억",
                    subtitle: "나만의 블록",
                    goal: "반복되는 패턴을 '내 블록'으로 만들어 사용하세요.",
                    story: "잠깐, 뭔가 스쳐지나갔다.\n\n무너지는 건물... 도망치는 사람들...\n\n이 세계에 무슨 일이 있었던 걸까.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "...!"),
                        DialogueLine(speaker: "바이트", text: "지금 뭘 본 거야? 나도 봤어."),
                        DialogueLine(speaker: "바이트", text: "이 세계에 무슨 일이 있었던 걸까."),
                        DialogueLine(speaker: "바이트", text: "같은 동작을 계속 반복하고 있네."),
                        DialogueLine(speaker: "바이트", text: "'내 블록'으로 묶어서 저장해둬."),
                        DialogueLine(speaker: "바이트", text: "나중에 다시 쓸 수 있을 거야."),
                        DialogueLine(speaker: "바이트", text: "팔레트 맨 위의 '내 블록' 섹션에서 + 버튼을 눌러봐."),
                    ],
                    hints: [
                        "같은 패턴이 3번 반복됩니다: 앞으로 → 왼쪽 돌기 → 앞으로 → 오른쪽 돌기",
                        "'내 블록' 섹션의 + 버튼을 눌러 새 블록을 만드세요.",
                        "패턴을 구성하는 블록들을 조합하세요.",
                        "저장한 후 내 블록을 사용해 문제를 해결하세요."
                    ],
                    newCommands: ["커스텀 블록"],
                    conceptsToLearn: ["추상화", "함수", "재사용"],
                    width: 5, depth: 7,
                    tiles: [
                        [0, 0, 0, 0, 0],
                        [0, 0, 0, 1, 0],
                        [0, 0, 1, 1, 0],
                        [0, 0, 1, 0, 0],
                        [0, 1, 1, 0, 0],
                        [0, 1, 0, 0, 0],
                        [0, 1, 0, 0, 0],
                    ],
                    startX: 1, startZ: 6, startDirection: .north,
                    gems: [(3, 1)],
                    isLocked: true
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 0-8: NPC 만남 테스트 (🆕 NPC 시스템 테스트)
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "prologue-8-npc",
                    number: 8,
                    title: "첫 만남",
                    subtitle: "촌장 할아버지",
                    goal: "촌장 할아버지에게 다가가 대화하세요.",
                    story: "저 멀리... 누군가 서 있다.\n\n한참 기다리고 있었던 것처럼 보인다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "저기 누가 있어!"),
                        DialogueLine(speaker: "바이트", text: "가까이 가서 말을 걸어봐."),
                        DialogueLine(speaker: "바이트", text: "인접한 타일까지 이동하면 '대화하기' 버튼이 나타날 거야."),
                    ],
                    hints: [
                        "촌장 할아버지 옆 타일로 이동하세요.",
                        "'대화하기' 버튼을 클릭하면 대화가 시작됩니다.",
                    ],
                    newCommands: [],
                    conceptsToLearn: ["NPC 상호작용"],
                    width: 5, depth: 5,
                    tiles: [
                        [0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 0],
                        [0, 1, 0, 1, 0],
                        [0, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 3, startDirection: .north,
                    gems: [],
                    switches: [],
                    npcs: [("elder", 3, 1)],  // 촌장을 (3, 1)에 배치
                    isLocked: true
                ),

                // ═══════════════════════════════════════════════════════
                // EP 0-9: 첫 번째 목소리 - 종합 + 스토리 훅
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "prologue-9",
                    number: 9,
                    title: "첫 번째 목소리",
                    subtitle: "새로운 시작",
                    goal: "모든 기술을 활용해 게이트를 활성화하세요.",
                    story: "게이트가 켜지면서 희미한 목소리가 들려온다.\n\n\"...아직... 있어...?\"\n\"...도와줘...\"",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "저기 봐. 게이트가 반응하고 있어."),
                        DialogueLine(speaker: "바이트", text: "코어 조각을 모아서 활성화해보자."),
                        DialogueLine(speaker: "", text: ""),
                        DialogueLine(speaker: "???", text: "...아직... 있어...?"),
                        DialogueLine(speaker: "???", text: "...도와줘..."),
                        DialogueLine(speaker: "", text: ""),
                        DialogueLine(speaker: "바이트", text: "누군가 있어."),
                        DialogueLine(speaker: "바이트", text: "이 신호를 따라가야 해."),
                        DialogueLine(speaker: "바이트", text: "가자. 이제 시작이야."),
                    ],
                    hints: [
                        "지금까지 배운 모든 것을 활용하세요.",
                        "반복과 조건을 적절히 사용하세요.",
                        "모든 코어 조각을 수집하고 게이트를 활성화하세요."
                    ],
                    newCommands: [],
                    conceptsToLearn: ["종합"],
                    width: 7, depth: 7,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 1, 0],
                        [0, 1, 0, 0, 0, 1, 0],
                        [0, 1, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 5, startDirection: .north,
                    gems: [(1, 1), (5, 1), (5, 5)],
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
    
    // MARK: - 🛠️ 개발자 쇼케이스
    private static func createDevShowcase() -> Chapter {
        Chapter(
            id: "dev-showcase",
            number: 99,
            type: .bonus,
            title: "🛠️ 개발자 모드",
            subtitle: "타일 & 오브젝트 쇼케이스",
            description: "모든 타일 타입과 오브젝트를 한눈에 확인할 수 있는 개발자용 맵입니다.",
            icon: "hammer.fill",
            color: "gray",
            episodes: [
                // ═══════════════════════════════════════════════════════
                // 타일 쇼케이스 - 모든 바닥 타입
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "dev-tiles",
                    number: 1,
                    title: "🎨 타일 쇼케이스",
                    subtitle: "모든 바닥 타입",
                    goal: "모든 바닥 타입을 확인하세요.",
                    story: """
                    ═══ 바닥 타입 (GroundType) ═══
                    
                    🟩 grass (잔디) - 자연 지형
                    🟫 dirt (흙) - 길/땅
                    ⬜ stone (돌바닥) - 고대 유적
                    ✨ path (포장길) - 발광 룬
                    🌊 water (물) - 이동 불가
                    """,
                    dialogue: [
                        DialogueLine(speaker: "시스템", text: "바닥 타입 쇼케이스입니다."),
                        DialogueLine(speaker: "시스템", text: "왼쪽부터: grass → dirt → stone → path"),
                    ],
                    hints: ["각 열이 다른 바닥 타입입니다. 걸어다녀 보세요."],
                    width: 10, depth: 6,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 4, startDirection: .north,
                    gems: [(2, 2), (4, 2), (6, 2), (8, 2)],
                    switches: [],
                    showcaseMode: .tiles,
                    // 🎨 직접 지정: x=1,2 잔디 | x=3,4 흙 | x=5,6 돌 | x=7,8 길
                    groundTypes: [
                        [.grass, .grass, .grass, .grass, .grass, .grass, .grass, .grass, .grass, .grass],
                        [.grass, .grass, .grass, .dirt,  .dirt,  .stone, .stone, .path,  .path,  .grass],
                        [.grass, .grass, .grass, .dirt,  .dirt,  .stone, .stone, .path,  .path,  .grass],
                        [.grass, .grass, .grass, .dirt,  .dirt,  .stone, .stone, .path,  .path,  .grass],
                        [.grass, .grass, .grass, .dirt,  .dirt,  .stone, .stone, .path,  .path,  .grass],
                        [.grass, .grass, .grass, .grass, .grass, .grass, .grass, .grass, .grass, .grass],
                    ],
                    isLocked: false
                ),
                
                // ═══════════════════════════════════════════════════════
                // 길 쇼케이스 - path 타일 (발광 룬)
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "dev-path",
                    number: 2,
                    title: "✨ 길 쇼케이스",
                    subtitle: "4가지 길 타입",
                    goal: "4가지 길 타입을 비교하세요.",
                    story: """
                    ═══ 길 종류 (4가지) ═══
                    
                    ✨ path - 룬 회로 (발광)
                    🪨 cobblestone - 자갈길
                    🧱 brickPath - 벽돌길
                    🪵 woodPath - 나무길
                    """,
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "4가지 길이 있어. 비교해봐."),
                    ],
                    hints: ["왼쪽부터: 룬→자갈→벽돌→나무"],
                    width: 4, depth: 1,
                    tiles: [
                        [1, 1, 1, 1],
                    ],
                    startX: 0, startZ: 0, startDirection: .east,
                    gems: [],
                    switches: [],
                    groundTypes: [
                        [.path, .cobblestone, .brickPath, .woodPath],
                    ],
                    isLocked: false
                ),
                
                // ═══════════════════════════════════════════════════════
                // 오브젝트 쇼케이스 - 모든 오브젝트 타입
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "dev-objects",
                    number: 3,
                    title: "📦 오브젝트 쇼케이스",
                    subtitle: "모든 오브젝트 타입",
                    goal: "모든 오브젝트 타입을 확인하세요.",
                    story: """
                    ═══ 오브젝트 타입 (ObjectType) ═══
                    
                    🚫 장애물 (Blocking):
                    🪨 rock (바위) - 이동 불가
                    🌳 tree (나무) - 이동 불가
                    
                    🎨 장식 (Non-blocking):
                    🌿 grassTuft (풀숲)
                    🌸 flower (꽃)
                    
                    ⚡ 상호작용:
                    💎 gem (보석/코어) - collectGem()
                    🔘 switchObj (스위치) - toggleSwitch()
                    
                    🪜 계단 (높이 이동):
                    ⬆️ stairNorth, stairEast, stairSouth, stairWest
                    """,
                    dialogue: [
                        DialogueLine(speaker: "시스템", text: "오브젝트 타입 쇼케이스입니다."),
                        DialogueLine(speaker: "시스템", text: "rock, tree, grassTuft, flower, gem, switch, stairs 등이 있습니다."),
                    ],
                    hints: ["각 오브젝트와 상호작용해보세요."],
                    width: 12, depth: 10,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                    ],
                    heights: [
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 8, startDirection: .north,
                    gems: [
                        (2, 2), (3, 2), (4, 2),  // 보석 줄
                        (8, 2), (9, 2),          // 높은 곳 보석
                    ],
                    switches: [(2, 4), (4, 4), (6, 4)],
                    isLocked: false
                ),
                
                // ═══════════════════════════════════════════════════════
                // 맵 크기 테스트
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "dev-sizes",
                    number: 3,
                    title: "📐 맵 크기 테스트",
                    subtitle: "3x3 ~ 10x10",
                    goal: "다양한 맵 크기를 테스트하세요.",
                    story: """
                    ═══ 맵 크기 가이드 ═══
                    
                    📱 작은 맵 (3x3 ~ 4x4):
                    - 튜토리얼, 간단한 퍼즐
                    - 블록 1-3개로 해결
                    
                    📺 중간 맵 (5x5 ~ 7x7):
                    - 일반 스테이지
                    - 반복문, 조건문 활용
                    
                    🖥️ 큰 맵 (8x8 ~ 10x10):
                    - 복잡한 퍼즐, 보스전
                    - 함수, 알고리즘 활용
                    
                    현재 맵: 8x8
                    """,
                    hints: ["반복문을 활용해 이동하세요."],
                    width: 8, depth: 8,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0, 1, 0],
                        [0, 1, 0, 1, 1, 0, 1, 0],
                        [0, 1, 0, 1, 1, 0, 1, 0],
                        [0, 1, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 6, startDirection: .north,
                    gems: [(1, 1), (6, 1), (3, 3), (4, 4), (6, 6)],
                    switches: [(3, 4)],
                    isLocked: false
                ),
                
                // ═══════════════════════════════════════════════════════
                // 블록 테스트 - 모든 명령어
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "dev-blocks",
                    number: 4,
                    title: "🧱 블록 테스트",
                    subtitle: "모든 명령어",
                    goal: "모든 블록 타입을 테스트하세요.",
                    story: """
                    ═══ 사용 가능한 블록 ═══
                    
                    🔵 동작 (Action):
                    • moveForward() - 앞으로 이동
                    • turnLeft() - 왼쪽 회전
                    • turnRight() - 오른쪽 회전
                    • jump() - 2칸 점프
                    • collectGem() - 보석 수집
                    • toggleSwitch() - 스위치 토글
                    
                    🟠 제어 (Control):
                    • repeat(n) { } - n번 반복
                    • while(조건) { } - 조건 반복
                    • forever { } - 무한 반복
                    • if(조건) { } - 조건문
                    • if-else { } - 조건-아니면
                    • break - 반복 중단
                    
                    🟣 변수 (Variable):
                    • setVariable - 변수 설정
                    • changeVariable - 변수 변경
                    • randomNumber - 랜덤 숫자
                    
                    🟢 기타 (Utility):
                    • say("메시지") - 말풍선
                    • wait(초) - 대기
                    • print("메시지") - 콘솔 출력
                    """,
                    hints: ["다양한 블록 조합을 테스트하세요."],
                    width: 10, depth: 8,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 6, startDirection: .north,
                    gems: [
                        (1, 1), (2, 1), (3, 1), (4, 1), (5, 1), (6, 1), (7, 1), (8, 1),
                        (1, 3), (8, 3),
                        (1, 5), (8, 5),
                    ],
                    switches: [(4, 3), (5, 3), (4, 5), (5, 5)],
                    isLocked: false
                ),
                
                // ═══════════════════════════════════════════════════════
                // 조건 테스트
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "dev-conditions",
                    number: 5,
                    title: "❓ 조건 테스트",
                    subtitle: "모든 조건 타입",
                    goal: "다양한 조건을 테스트하세요.",
                    story: """
                    ═══ 사용 가능한 조건 (ConditionType) ═══
                    
                    📍 위치 감지:
                    • isOnGem - 보석 위에 있음
                    • isOnSwitch - 스위치 위에 있음
                    
                    🚧 장애물 감지:
                    • isBlocked - 앞이 막혔음
                    • isBlockedLeft - 왼쪽이 막혔음
                    • isBlockedRight - 오른쪽이 막혔음
                    • !isBlocked (notBlocked) - 앞이 안 막혔음
                    
                    💡 활용 예시:
                    while(!isBlocked) { moveForward() }
                    if(isOnGem) { collectGem() }
                    """,
                    hints: ["조건문과 반복문을 조합해보세요."],
                    width: 7, depth: 7,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 1, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 1, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 5, startDirection: .north,
                    gems: [(1, 1), (3, 1), (5, 1), (3, 3), (1, 5), (5, 5)],
                    switches: [(5, 3)],
                    isLocked: false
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

    /// Episode에서 WorldModel 직접 생성 (NPC 포함)
    func toWorldModel() -> WorldModel {
        let levelDef = toLevelDefinition()
        let world = WorldModel(level: levelDef)

        // NPC 인스턴스 생성
        world.npcInstances = npcs.map { (npcId, x, z) in
            NPCInstance(npcId: npcId, x: x, z: z)
        }

        return world
    }
}
