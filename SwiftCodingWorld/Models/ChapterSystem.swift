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
            createChapter8(),
            createChapter9(),
            createChapter10(),
            createChapter11(),
            createChapter12(),
            createChapter13(),
            createChapter14(),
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
    
    // MARK: - 챕터 8: 조각난 섬 (Decomposition)
    private static func createChapter8() -> Chapter {
        Chapter(
            id: "chapter-8",
            number: 9,
            type: .story,
            title: "조각난 섬",
            subtitle: "분해의 땅",
            description: "대륙이 산산조각났다. 큰 문제를 작은 조각으로 나눠 하나씩 해결하자.",
            icon: "puzzle.piece.fill",
            color: "cyan",
            episodes: [
                // ═══════════════════════════════════════════════════════
                // EP 8-1: 거대한 잔해
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch8-1", number: 1,
                    title: "거대한 잔해",
                    subtitle: "첫 조각",
                    goal: "무너진 구조물의 첫 번째 조각을 복원하세요.",
                    story: "대륙이 폭발했다. 한때 거대했던 땅이 수많은 섬으로 쪼개졌다.\n\n눈앞에는 거대한 잔해가 널려 있다. 압도적이다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "세상에... 대륙이 산산조각이 났어."),
                        DialogueLine(speaker: "바이트", text: "이걸 어떻게 복원하지? 너무 커서 엄두가 안 나."),
                        DialogueLine(speaker: "바이트", text: "잠깐, 한꺼번에 다 할 필요 없어."),
                        DialogueLine(speaker: "바이트", text: "작은 조각부터 하나씩 해결하자."),
                        DialogueLine(speaker: "바이트", text: "먼저 저 보석까지 가보자. 순서대로, 차근차근."),
                    ],
                    hints: [
                        "큰 문제도 작은 단계로 나눌 수 있어요.",
                        "먼저 앞으로 이동해서 경로를 따라가세요.",
                        "한 번에 하나씩, 순서대로 블록을 실행하세요."
                    ],
                    conceptsToLearn: ["분해", "순차실행"],
                    width: 5, depth: 5,
                    tiles: [
                        [0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 0],
                        [0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0],
                    ],
                    startX: 1, startZ: 4, startDirection: .north,
                    gems: [(1, 1)],
                    isLocked: false
                ),
                // ═══════════════════════════════════════════════════════
                // EP 8-2: 세 개의 파편
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch8-2", number: 2,
                    title: "세 개의 파편",
                    subtitle: "나눠서 정복",
                    goal: "3개의 보석을 각각 수집하세요.",
                    story: "섬이 세 구역으로 나뉘어 있다.\n각 구역에 보석이 하나씩. 하나의 큰 문제를 세 개의 작은 문제로 나눈 것이다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "봐, 보석이 세 군데 흩어져 있어."),
                        DialogueLine(speaker: "바이트", text: "한꺼번에 생각하면 복잡해."),
                        DialogueLine(speaker: "바이트", text: "첫 번째 보석, 두 번째 보석, 세 번째 보석."),
                        DialogueLine(speaker: "바이트", text: "하나씩 집중하면 쉬워져!"),
                    ],
                    hints: [
                        "보석 3개를 하나씩 순서대로 수집하세요.",
                        "첫 번째 보석: 위쪽, 두 번째: 오른쪽, 세 번째: 아래쪽으로 이동.",
                        "방향 전환을 잘 활용하세요."
                    ],
                    conceptsToLearn: ["분해", "부분문제"],
                    width: 7, depth: 5,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 0, 1, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 1, 0, 0, 0],
                        [0, 0, 0, 1, 0, 0, 0],
                    ],
                    startX: 3, startZ: 4, startDirection: .north,
                    gems: [(1, 1), (3, 1), (5, 1)]
                ),
                // ═══════════════════════════════════════════════════════
                // EP 8-3: 섬과 섬 사이
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch8-3", number: 3,
                    title: "섬과 섬 사이",
                    subtitle: "연결과 조합",
                    goal: "3개 영역의 보석을 모두 수집하고 스위치를 활성화하세요.",
                    story: "세 개의 섬이 다리로 연결되어 있다.\n각 섬의 문제를 해결하고, 결과를 조합해야 한다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "섬들이 다리로 이어져 있어!"),
                        DialogueLine(speaker: "바이트", text: "각 섬에서 할 일을 먼저 파악하고,"),
                        DialogueLine(speaker: "바이트", text: "순서대로 해결해 나가자."),
                        DialogueLine(speaker: "바이트", text: "분해한 결과를 합치면 전체가 완성돼!"),
                    ],
                    hints: [
                        "왼쪽 섬 → 중앙 섬 → 오른쪽 섬 순서로 이동하세요.",
                        "각 섬에서 보석을 수집한 뒤 다리를 건너세요.",
                        "마지막에 스위치를 눌러 완성하세요."
                    ],
                    conceptsToLearn: ["분해", "조합"],
                    width: 8, depth: 6,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 0, 1, 1, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 1, 0, 0, 0, 0],
                    ],
                    startX: 3, startZ: 5, startDirection: .north,
                    gems: [(1, 1), (4, 1), (6, 1)],
                    switches: [(3, 1)]
                ),
                // ═══════════════════════════════════════════════════════
                // EP 8-4: 설계도 읽기
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch8-4", number: 4,
                    title: "설계도 읽기",
                    subtitle: "영역 분석",
                    goal: "복잡한 맵을 영역별로 분석하여 모든 보석을 수집하세요.",
                    story: "복잡한 설계도가 펼쳐졌다.\n한 번에 이해하긴 어렵지만, 영역별로 나눠 보면 패턴이 보인다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "우와, 맵이 꽤 복잡해졌어."),
                        DialogueLine(speaker: "바이트", text: "전체를 보지 말고 영역별로 나눠서 봐."),
                        DialogueLine(speaker: "바이트", text: "왼쪽 위, 오른쪽 위, 왼쪽 아래, 오른쪽 아래."),
                        DialogueLine(speaker: "바이트", text: "각 영역의 경로를 파악하면 전체가 보여!"),
                    ],
                    hints: [
                        "맵을 4개 영역으로 나눠서 생각하세요.",
                        "각 영역의 보석까지 경로를 따로 계획하세요.",
                        "반복문을 활용하면 효율적으로 이동할 수 있어요."
                    ],
                    conceptsToLearn: ["분해", "문제분석"],
                    width: 8, depth: 8,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 0, 1, 1, 0],
                        [0, 1, 0, 1, 0, 0, 1, 0],
                        [0, 1, 0, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 0, 0, 1, 0],
                        [0, 0, 0, 1, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 7, startDirection: .north,
                    gems: [(1, 1), (6, 1), (1, 4), (6, 4)]
                ),
                // ═══════════════════════════════════════════════════════
                // EP 8-5: ⭐ 대륙 연결 (챕터 보스)
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch8-5", number: 5,
                    title: "⭐ 대륙 연결",
                    subtitle: "챕터 보스",
                    goal: "분해→해결→조합으로 대륙을 다시 연결하세요.",
                    story: "드디어 마지막이다. 흩어진 섬들을 모두 연결할 시간.\n\n큰 문제를 작은 조각으로 나누고, 하나씩 해결하고, 다시 합쳐라.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "마지막 시험이야. 대륙을 복원하자!"),
                        DialogueLine(speaker: "바이트", text: "기억해. 분해 → 해결 → 조합."),
                        DialogueLine(speaker: "바이트", text: "큰 걸 작게 나누고, 하나씩 풀고, 합치면 돼."),
                        DialogueLine(speaker: "바이트", text: "넌 할 수 있어. 여기까지 왔잖아!"),
                    ],
                    hints: [
                        "맵을 여러 구역으로 나눠 각각의 목표를 파악하세요.",
                        "보석 수집과 스위치 활성화를 구역별로 계획하세요.",
                        "반복문과 조건문을 활용해 효율적으로 이동하세요."
                    ],
                    conceptsToLearn: ["분해", "조합", "종합적사고"],
                    width: 10, depth: 8,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 0, 1, 1, 0, 1, 1, 0],
                        [0, 1, 0, 0, 1, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 1, 0, 0, 1, 0, 0, 0],
                        [0, 1, 1, 1, 0, 0, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                    ],
                    startX: 1, startZ: 7, startDirection: .north,
                    gems: [(1, 1), (4, 1), (8, 1), (1, 5), (8, 5)],
                    switches: [(4, 3)]
                ),
            ]
        )
    }
    
    // MARK: - 챕터 9: 패턴의 사막 (Pattern Recognition)
    private static func createChapter9() -> Chapter {
        Chapter(
            id: "chapter-9",
            number: 10,
            type: .story,
            title: "패턴의 사막",
            subtitle: "패턴의 땅",
            description: "끝없는 사막, 하지만 모래 아래엔 반복되는 규칙이 숨어있다.",
            icon: "square.grid.3x3.fill",
            color: "yellow",
            episodes: [
                // ═══════════════════════════════════════════════════════
                // EP 9-1: 모래 속의 규칙
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch9-1", number: 1,
                    title: "모래 속의 규칙",
                    subtitle: "단순 반복",
                    goal: "반복되는 패턴을 발견하고 따라가세요.",
                    story: "사막에 발을 들였다. 끝없는 모래밭.\n\n하지만 모래 위에 규칙적인 발자국이 남아 있다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "사막이다... 길이 안 보여."),
                        DialogueLine(speaker: "바이트", text: "잠깐, 저 발자국 봐!"),
                        DialogueLine(speaker: "바이트", text: "앞으로 3칸, 왼쪽, 앞으로 3칸, 오른쪽..."),
                        DialogueLine(speaker: "바이트", text: "반복되는 패턴이야! 이걸 따라가면 돼."),
                    ],
                    hints: [
                        "앞으로3→왼쪽→앞으로3→오른쪽 패턴을 찾으세요.",
                        "반복문으로 이 패턴을 반복하세요.",
                        "패턴 2~3회 반복으로 보석에 도달할 수 있어요."
                    ],
                    conceptsToLearn: ["패턴인식", "반복패턴"],
                    width: 6, depth: 8,
                    tiles: [
                        [0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 1, 0],
                        [0, 0, 0, 0, 1, 0],
                    ],
                    startX: 4, startZ: 7, startDirection: .north,
                    gems: [(1, 1)],
                    isLocked: false
                ),
                // ═══════════════════════════════════════════════════════
                // EP 9-2: 유적의 리듬
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch9-2", number: 2,
                    title: "유적의 리듬",
                    subtitle: "AB/ABC 패턴",
                    goal: "유적의 패턴을 읽고 보석을 수집하세요.",
                    story: "사막 한가운데 고대 유적이 나타났다.\n벽면에 새겨진 문양들이 리듬감 있게 반복된다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "유적이다! 벽에 문양이 있어."),
                        DialogueLine(speaker: "바이트", text: "A, B, A, B... 규칙적이야."),
                        DialogueLine(speaker: "바이트", text: "보석도 이 패턴에 따라 놓여 있을 거야."),
                        DialogueLine(speaker: "바이트", text: "패턴을 파악하면 길이 보여!"),
                    ],
                    hints: [
                        "보석 배치의 규칙을 찾으세요 (짝수/홀수 열).",
                        "AB 패턴: 앞으로→보석→앞으로→방향전환 반복.",
                        "반복문으로 패턴을 구현하세요."
                    ],
                    conceptsToLearn: ["패턴인식", "AB패턴"],
                    width: 7, depth: 7,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 0, 1, 0, 1, 0],
                        [0, 1, 0, 1, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 1, 0, 1, 0],
                        [0, 1, 0, 1, 0, 1, 0],
                        [0, 0, 0, 1, 0, 0, 0],
                    ],
                    startX: 3, startZ: 6, startDirection: .north,
                    gems: [(1, 1), (3, 1), (5, 1)]
                ),
                // ═══════════════════════════════════════════════════════
                // EP 9-3: 예측하라
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch9-3", number: 3,
                    title: "예측하라",
                    subtitle: "패턴 예측",
                    goal: "패턴을 분석하고 보이지 않는 보석의 위치를 예측하세요.",
                    story: "모래폭풍이 시야를 가린다.\n하지만 지금까지 발견한 패턴으로 다음 위치를 예측할 수 있다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "모래폭풍이야! 앞이 안 보여!"),
                        DialogueLine(speaker: "바이트", text: "하지만 패턴을 기억하잖아."),
                        DialogueLine(speaker: "바이트", text: "지금까지의 규칙대로라면 다음 보석은..."),
                        DialogueLine(speaker: "바이트", text: "맞아! 패턴을 믿고 가보자."),
                    ],
                    hints: [
                        "이전 보석들의 위치 패턴을 관찰하세요.",
                        "패턴이 계속된다면 다음 보석 위치는 어디일까요?",
                        "대각선 또는 지그재그 패턴을 확인하세요."
                    ],
                    conceptsToLearn: ["패턴인식", "예측"],
                    width: 8, depth: 8,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0, 1, 0],
                        [0, 1, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 7, startDirection: .north,
                    gems: [(6, 1), (1, 3), (6, 5)]
                ),
                // ═══════════════════════════════════════════════════════
                // EP 9-4: 깨진 패턴
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch9-4", number: 4,
                    title: "깨진 패턴",
                    subtitle: "변칙 패턴",
                    goal: "중간에 변하는 패턴에 대응하여 보석을 수집하세요.",
                    story: "패턴을 따라가는데... 갑자기 규칙이 바뀌었다!\n패턴은 항상 일정하지 않다. 변화에 대응할 줄 알아야 한다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "어? 패턴이 갑자기 바뀌었어!"),
                        DialogueLine(speaker: "바이트", text: "처음엔 오른쪽이었는데 중간부터 왼쪽으로..."),
                        DialogueLine(speaker: "바이트", text: "조건문으로 변화에 대응해야 해."),
                        DialogueLine(speaker: "바이트", text: "패턴이 바뀌는 지점을 찾아봐!"),
                    ],
                    hints: [
                        "처음 절반은 한 방향, 후반은 다른 방향 패턴입니다.",
                        "조건문으로 패턴 전환 지점을 처리하세요.",
                        "반복문 안에 조건문을 넣어 패턴을 구현하세요."
                    ],
                    conceptsToLearn: ["패턴인식", "변칙대응", "조건분기"],
                    width: 9, depth: 7,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 1, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 1, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 1, 0, 0, 0, 0],
                    ],
                    startX: 4, startZ: 6, startDirection: .north,
                    gems: [(7, 1), (1, 3), (7, 5)],
                    switches: [(1, 1)]
                ),
                // ═══════════════════════════════════════════════════════
                // EP 9-5: ⭐ 사막의 지도 (챕터 보스)
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch9-5", number: 5,
                    title: "⭐ 사막의 지도",
                    subtitle: "챕터 보스",
                    goal: "복합 패턴을 해석하여 오아시스를 찾으세요.",
                    story: "사막 한가운데, 고대의 지도가 발견됐다.\n이 지도에는 여러 겹의 패턴이 숨겨져 있다.\n\n모든 패턴을 읽어내면 오아시스에 도달할 수 있다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "이 지도... 패턴이 겹겹이 쌓여있어!"),
                        DialogueLine(speaker: "바이트", text: "가로 패턴, 세로 패턴, 대각선 패턴..."),
                        DialogueLine(speaker: "바이트", text: "전부 읽어내야 오아시스를 찾을 수 있어."),
                        DialogueLine(speaker: "바이트", text: "지금까지 배운 걸 다 써먹을 때야!"),
                    ],
                    hints: [
                        "맵을 영역별로 나눠 각 영역의 패턴을 파악하세요.",
                        "지그재그 패턴과 나선 패턴을 조합하세요.",
                        "반복문과 조건문을 함께 사용해 복합 패턴을 구현하세요."
                    ],
                    conceptsToLearn: ["패턴인식", "복합패턴", "종합"],
                    width: 10, depth: 10,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0, 1, 0],
                        [0, 1, 0, 0, 0, 0, 1, 0, 1, 0],
                        [0, 1, 0, 1, 1, 0, 1, 0, 1, 0],
                        [0, 1, 0, 1, 0, 0, 1, 0, 1, 0],
                        [0, 1, 0, 1, 1, 1, 1, 0, 1, 0],
                        [0, 1, 0, 0, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                    ],
                    startX: 1, startZ: 9, startDirection: .north,
                    gems: [(8, 1), (1, 3), (5, 5), (3, 7)],
                    switches: [(3, 5)]
                ),
            ]
        )
    }
    
    // MARK: - 챕터 10: 추상화의 구름 (Abstraction)
    private static func createChapter10() -> Chapter {
        Chapter(
            id: "chapter-10",
            number: 11,
            type: .story,
            title: "추상화의 구름",
            subtitle: "추상화의 땅",
            description: "하늘 위 도시는 복잡하기 그지없다. 핵심만 남기면 길이 보인다.",
            icon: "cloud.fill",
            color: "mint",
            episodes: [
                // ═══════════════════════════════════════════════════════
                // EP 10-1: 구름 위의 도시
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch10-1", number: 1,
                    title: "구름 위의 도시",
                    subtitle: "핵심 경로",
                    goal: "복잡한 도시에서 핵심 경로를 찾아 보석을 수집하세요.",
                    story: "구름을 뚫고 올라왔다. 하늘 위에 도시가 있다.\n\n도로와 건물이 복잡하게 얽혀있다. 어디로 가야 할지 모르겠다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "하늘 위에 도시가 있다니!"),
                        DialogueLine(speaker: "바이트", text: "근데 너무 복잡해... 길을 잃겠어."),
                        DialogueLine(speaker: "바이트", text: "잠깐, 모든 길을 다 갈 필요 없어."),
                        DialogueLine(speaker: "바이트", text: "핵심 경로만 찾으면 돼. 나머지는 무시해!"),
                    ],
                    hints: [
                        "모든 길을 탐색하려 하지 마세요.",
                        "보석까지의 최단 경로를 먼저 파악하세요.",
                        "불필요한 갈래길은 무시하고 핵심만 따라가세요."
                    ],
                    conceptsToLearn: ["추상화", "핵심파악"],
                    width: 8, depth: 8,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 0, 1, 1, 0],
                        [0, 1, 0, 1, 0, 0, 1, 0],
                        [0, 1, 0, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 0, 0, 1, 0],
                        [0, 0, 0, 1, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 1, 0],
                    ],
                    startX: 6, startZ: 7, startDirection: .north,
                    gems: [(1, 1), (6, 1)],
                    isLocked: false
                ),
                // ═══════════════════════════════════════════════════════
                // EP 10-2: 지도 만들기
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch10-2", number: 2,
                    title: "지도 만들기",
                    subtitle: "단순화",
                    goal: "복잡한 동작을 단순한 블록 조합으로 표현하세요.",
                    story: "도시의 지도를 만들자.\n불필요한 장식은 빼고 핵심만 남긴다. 이것이 추상화다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "이 도시를 지도로 만들면 어떨까?"),
                        DialogueLine(speaker: "바이트", text: "건물 색깔이나 모양은 중요하지 않아."),
                        DialogueLine(speaker: "바이트", text: "길이 있느냐 없느냐, 그게 핵심이야."),
                        DialogueLine(speaker: "바이트", text: "복잡한 동작도 하나로 묶을 수 있어!"),
                    ],
                    hints: [
                        "반복되는 동작 패턴을 찾으세요.",
                        "같은 동작을 반복문으로 묶어 단순화하세요.",
                        "핵심 동작만 남기면 코드가 짧아집니다."
                    ],
                    conceptsToLearn: ["추상화", "단순화"],
                    width: 7, depth: 7,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 0, 0, 0, 1, 0],
                        [0, 1, 0, 1, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 1, 0, 0, 0],
                        [0, 0, 0, 1, 0, 0, 0],
                        [0, 0, 0, 1, 0, 0, 0],
                    ],
                    startX: 3, startZ: 6, startDirection: .north,
                    gems: [(1, 1), (5, 1)]
                ),
                // ═══════════════════════════════════════════════════════
                // EP 10-3: 하나의 버튼
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch10-3", number: 3,
                    title: "하나의 버튼",
                    subtitle: "함수 정의",
                    goal: "함수를 정의하고 호출하여 보석을 수집하세요.",
                    story: "복잡한 행동을 이름 하나로 부를 수 있다면?\n\n'정찰하기'라는 버튼 하나로 여러 동작이 실행된다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "매번 같은 동작을 반복하는 건 비효율적이야."),
                        DialogueLine(speaker: "바이트", text: "여러 동작을 하나의 이름으로 묶어보자."),
                        DialogueLine(speaker: "바이트", text: "'함수'라고 해. 버튼 하나로 복잡한 행동!"),
                        DialogueLine(speaker: "바이트", text: "함수를 정의하고 이름을 불러봐."),
                    ],
                    hints: [
                        "defineFunction 블록으로 함수를 만드세요.",
                        "반복되는 동작 패턴을 함수 안에 넣으세요.",
                        "callFunction으로 만든 함수를 호출하세요."
                    ],
                    conceptsToLearn: ["추상화", "함수정의", "함수호출"],
                    width: 8, depth: 6,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 1, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0, 1, 0],
                    ],
                    startX: 1, startZ: 5, startDirection: .north,
                    gems: [(1, 1), (6, 1)],
                    switches: [(6, 5)]
                ),
                // ═══════════════════════════════════════════════════════
                // EP 10-4: 계층의 탑
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch10-4", number: 4,
                    title: "계층의 탑",
                    subtitle: "함수 계층",
                    goal: "함수 안에서 다른 함수를 호출하는 계층 구조를 만드세요.",
                    story: "탑은 층층이 쌓여있다.\n아래층의 기능 위에 윗층의 기능이 올라간다.\n\n함수도 마찬가지. 기본 함수 위에 더 복잡한 함수를 쌓을 수 있다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "이 탑 구조 봐. 층층이 쌓여있지?"),
                        DialogueLine(speaker: "바이트", text: "함수도 이렇게 쌓을 수 있어."),
                        DialogueLine(speaker: "바이트", text: "기본 동작 함수 → 중간 함수 → 큰 함수."),
                        DialogueLine(speaker: "바이트", text: "계층을 만들면 복잡한 것도 간단해져!"),
                    ],
                    hints: [
                        "먼저 기본 동작을 하는 작은 함수를 만드세요.",
                        "작은 함수를 사용하는 더 큰 함수를 만드세요.",
                        "최종적으로 큰 함수만 호출하면 모든 동작이 실행됩니다."
                    ],
                    conceptsToLearn: ["추상화", "함수계층", "모듈화"],
                    width: 6, depth: 10,
                    tiles: [
                        [0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0],
                        [0, 1, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 9, startDirection: .north,
                    gems: [(1, 1), (4, 3), (1, 5), (4, 7)]
                ),
                // ═══════════════════════════════════════════════════════
                // EP 10-5: ⭐ 구름 설계도 (챕터 보스)
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch10-5", number: 5,
                    title: "⭐ 구름 설계도",
                    subtitle: "챕터 보스",
                    goal: "추상화를 활용해 하늘 도시를 복원하세요.",
                    story: "하늘 도시의 설계도가 완성됐다.\n\n복잡한 도시를 핵심만 남겨 단순화하고,\n함수로 묶어 체계적으로 복원하자.\n\n추상화의 힘으로 도시가 되살아난다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "드디어 마지막이야!"),
                        DialogueLine(speaker: "바이트", text: "이 거대한 도시를 복원해야 해."),
                        DialogueLine(speaker: "바이트", text: "핵심을 파악하고, 함수로 묶고, 계층을 만들어."),
                        DialogueLine(speaker: "바이트", text: "추상화의 달인이 된 너라면 할 수 있어!"),
                    ],
                    hints: [
                        "맵을 구역별로 나누고 각 구역의 패턴을 파악하세요.",
                        "반복되는 패턴을 함수로 정의하세요.",
                        "함수를 조합해서 전체 맵을 효율적으로 클리어하세요."
                    ],
                    conceptsToLearn: ["추상화", "함수", "종합적사고"],
                    width: 10, depth: 10,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 0, 0, 1, 1, 1, 0],
                        [0, 1, 0, 1, 0, 0, 1, 0, 1, 0],
                        [0, 1, 0, 1, 1, 1, 1, 0, 1, 0],
                        [0, 1, 0, 0, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 1, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 0, 0],
                        [0, 1, 0, 0, 0, 0, 0, 1, 0, 0],
                        [0, 1, 0, 0, 0, 0, 0, 1, 0, 0],
                    ],
                    startX: 1, startZ: 9, startDirection: .north,
                    gems: [(1, 1), (3, 1), (6, 1), (8, 1), (1, 7)],
                    switches: [(4, 5), (7, 9)]
                ),
            ]
        )
    }
    
    // MARK: - 챕터 13: 그래프의 해저
    private static func createChapter13() -> Chapter {
        Chapter(
            id: "chapter-13",
            number: 14,
            type: .story,
            title: "그래프의 해저",
            subtitle: "탐색의 땅",
            description: "해저 산호 도시의 연결이 끊어졌다. 모든 산호를 다시 이어야 한다.",
            icon: "point.3.connected.trianglepath.dotted",
            color: "blue",
            episodes: [
                // ═══════════════════════════════════════════════════════
                // EP 13-1: 연결된 산호 - 그래프 개념 도입
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch13-1", number: 1,
                    title: "연결된 산호",
                    subtitle: "그래프의 시작",
                    goal: "산호들의 연결 구조를 탐색하고 모든 코어 조각을 수집하세요.",
                    story: "해저에 도착했다. 산호들이 곳곳에 흩어져 있고, 그 사이를 잇는 길이 보인다.\n\n하지만 많은 연결이 끊어져 있다. 남아있는 길을 따라 이동해야 한다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "여기가 해저 산호 도시야."),
                        DialogueLine(speaker: "바이트", text: "산호들이 서로 연결되어 있었는데 많이 끊어졌어."),
                        DialogueLine(speaker: "바이트", text: "산호 하나하나가 '노드'이고, 연결된 길이 '엣지'야."),
                        DialogueLine(speaker: "바이트", text: "이게 바로 '그래프'라는 구조란다."),
                        DialogueLine(speaker: "바이트", text: "남아있는 길을 따라 모든 산호를 방문해봐."),
                    ],
                    hints: [
                        "여러 갈래 길이 있습니다. 한 방향씩 탐색하세요.",
                        "막다른 길에 도달하면 되돌아와서 다른 길을 시도하세요.",
                        "모든 코어 조각을 수집해야 합니다."
                    ],
                    conceptsToLearn: ["그래프개념"],
                    width: 7, depth: 7,
                    tiles: [
                        [0, 0, 0, 1, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 1, 0, 0, 0],
                    ],
                    startX: 3, startZ: 6, startDirection: .north,
                    gems: [(1, 1), (5, 1), (1, 5), (5, 5)],
                    isLocked: false
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 13-2: 하나씩 퍼져나가기 - BFS
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch13-2", number: 2,
                    title: "하나씩 퍼져나가기",
                    subtitle: "너비 우선 탐색",
                    goal: "중심에서부터 가까운 산호부터 차례로 방문하세요.",
                    story: "중심 산호에서 시작해 바깥으로 퍼져나가야 한다.\n\n가까운 산호부터 차례로 연결하면 효율적이다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "이번에는 중심에서 시작해서 퍼져나가볼 거야."),
                        DialogueLine(speaker: "바이트", text: "가까운 곳부터 차례로 방문하는 걸 '너비 우선 탐색'이라고 해."),
                        DialogueLine(speaker: "바이트", text: "물결이 퍼져나가듯이, 한 겹씩 바깥으로!"),
                    ],
                    hints: [
                        "중심에서 가장 가까운 산호부터 방문하세요.",
                        "같은 거리에 있는 산호를 모두 방문한 후 다음으로 넘어가세요.",
                        "BFS는 가까운 것부터 탐색하는 전략입니다."
                    ],
                    conceptsToLearn: ["너비우선탐색"],
                    width: 8, depth: 8,
                    tiles: [
                        [0, 0, 0, 1, 1, 0, 0, 0],
                        [0, 0, 1, 1, 1, 1, 0, 0],
                        [0, 1, 1, 0, 0, 1, 1, 0],
                        [1, 1, 0, 1, 1, 0, 1, 1],
                        [1, 1, 0, 1, 1, 0, 1, 1],
                        [0, 1, 1, 0, 0, 1, 1, 0],
                        [0, 0, 1, 1, 1, 1, 0, 0],
                        [0, 0, 0, 1, 1, 0, 0, 0],
                    ],
                    startX: 3, startZ: 3, startDirection: .north,
                    gems: [(3, 0), (4, 0), (0, 3), (7, 3), (0, 4), (7, 4), (3, 7), (4, 7)]
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 13-3: 깊이 파고들기 - DFS
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch13-3", number: 3,
                    title: "깊이 파고들기",
                    subtitle: "깊이 우선 탐색",
                    goal: "한 방향으로 끝까지 가본 후 되돌아와서 다른 길을 탐색하세요.",
                    story: "이번에는 갈림길에서 한쪽을 골라 끝까지 가보자.\n\n막히면 되돌아와서 다른 길을 가면 된다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "이번에는 다른 전략을 써볼 거야."),
                        DialogueLine(speaker: "바이트", text: "한 방향으로 끝까지 파고드는 거야."),
                        DialogueLine(speaker: "바이트", text: "막히면 되돌아와서 다른 길로!"),
                        DialogueLine(speaker: "바이트", text: "이걸 '깊이 우선 탐색'이라고 해."),
                    ],
                    hints: [
                        "갈림길에서 한쪽을 선택해 끝까지 가세요.",
                        "끝에 도달하면 되돌아와서 다른 분기를 탐색하세요.",
                        "DFS는 깊이를 우선하는 탐색 전략입니다."
                    ],
                    conceptsToLearn: ["깊이우선탐색"],
                    width: 8, depth: 8,
                    tiles: [
                        [0, 1, 0, 0, 0, 0, 1, 0],
                        [0, 1, 0, 1, 1, 0, 1, 0],
                        [0, 1, 0, 1, 0, 0, 1, 0],
                        [0, 1, 1, 1, 0, 1, 1, 0],
                        [0, 0, 0, 1, 0, 1, 0, 0],
                        [0, 1, 1, 1, 1, 1, 0, 0],
                        [0, 1, 0, 0, 0, 1, 0, 0],
                        [0, 1, 1, 1, 1, 1, 0, 0],
                    ],
                    startX: 1, startZ: 7, startDirection: .north,
                    gems: [(1, 0), (3, 1), (6, 0), (6, 6)]
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 13-4: 가장 가까운 길 - 최단 경로
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch13-4", number: 4,
                    title: "가장 가까운 길",
                    subtitle: "최단 경로",
                    goal: "여러 경로 중 가장 짧은 길을 찾아 목표에 도달하세요.",
                    story: "목적지까지 가는 길이 여러 개 있다.\n\n가장 짧은 길을 찾아야 에너지를 아낄 수 있다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "저기 보이는 산호까지 가야 하는데..."),
                        DialogueLine(speaker: "바이트", text: "길이 여러 개야. 어떤 길이 가장 짧을까?"),
                        DialogueLine(speaker: "바이트", text: "최단 경로를 찾는 건 정말 중요한 기술이야!"),
                    ],
                    hints: [
                        "여러 경로를 비교해보세요.",
                        "가장 적은 이동으로 목표에 도달하는 경로를 찾으세요.",
                        "최단 경로는 이동 횟수가 가장 적은 경로입니다."
                    ],
                    conceptsToLearn: ["최단경로"],
                    width: 9, depth: 9,
                    tiles: [
                        [0, 0, 0, 0, 1, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0, 0, 1, 0],
                        [0, 1, 0, 1, 1, 1, 0, 1, 0],
                        [1, 1, 0, 1, 0, 1, 0, 1, 1],
                        [0, 1, 0, 1, 1, 1, 0, 1, 0],
                        [0, 1, 0, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 1, 0, 0, 0, 0],
                    ],
                    startX: 4, startZ: 8, startDirection: .north,
                    gems: [(4, 0)],
                    switches: [(3, 4), (5, 4)]
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 13-5: ⭐ 해저 도시 복원 - 챕터 보스
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch13-5", number: 5,
                    title: "⭐ 해저 도시 복원",
                    subtitle: "챕터 보스",
                    goal: "모든 산호를 최적 경로로 연결하고 해저 도시를 복원하세요.",
                    story: "드디어 해저 도시의 중심에 도달했다.\n\n모든 산호를 연결하고 도시를 복원해야 한다.\n\n지금까지 배운 BFS, DFS, 최단 경로를 모두 활용하자!",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "드디어 해저 도시의 중심이야!"),
                        DialogueLine(speaker: "바이트", text: "모든 산호를 연결해야 도시가 복원돼."),
                        DialogueLine(speaker: "바이트", text: "지금까지 배운 탐색 기술을 모두 써야 해."),
                        DialogueLine(speaker: "바이트", text: "넓게 퍼져나가기도, 깊이 파고들기도 해야 할 거야."),
                        DialogueLine(speaker: "바이트", text: "넌 할 수 있어. 해저 도시를 살려보자!"),
                    ],
                    hints: [
                        "맵을 전체적으로 파악한 후 경로를 계획하세요.",
                        "BFS와 DFS 전략을 상황에 맞게 사용하세요.",
                        "모든 코어 조각을 수집하고 스위치를 활성화하세요."
                    ],
                    conceptsToLearn: ["그래프종합"],
                    width: 10, depth: 10,
                    tiles: [
                        [0, 1, 0, 0, 1, 1, 0, 0, 1, 0],
                        [0, 1, 1, 0, 0, 1, 0, 1, 1, 0],
                        [0, 0, 1, 1, 0, 1, 1, 1, 0, 0],
                        [1, 0, 0, 1, 0, 0, 0, 1, 0, 1],
                        [1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
                        [1, 0, 0, 1, 0, 0, 0, 1, 0, 1],
                        [0, 0, 1, 1, 0, 1, 1, 1, 0, 0],
                        [0, 1, 1, 0, 0, 1, 0, 1, 1, 0],
                        [0, 1, 0, 0, 1, 1, 0, 0, 1, 0],
                        [0, 1, 0, 0, 1, 0, 0, 0, 1, 0],
                    ],
                    startX: 4, startZ: 9, startDirection: .north,
                    gems: [(1, 0), (8, 0), (0, 3), (9, 3), (0, 5), (9, 5), (1, 8), (8, 8)],
                    switches: [(4, 4), (5, 4)]
                ),
            ]
        )
    }
    
    // MARK: - 챕터 14: 최적화의 화산
    private static func createChapter14() -> Chapter {
        Chapter(
            id: "chapter-14",
            number: 15,
            type: .story,
            title: "최적화의 화산",
            subtitle: "최적화의 땅",
            description: "화산이 폭발 직전! 제한된 시간과 자원으로 최선의 방법을 찾아야 한다.",
            icon: "flame.fill",
            color: "red",
            episodes: [
                // ═══════════════════════════════════════════════════════
                // EP 14-1: 시간이 없다 - 효율성
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch14-1", number: 1,
                    title: "시간이 없다",
                    subtitle: "효율성",
                    goal: "가장 효율적인 경로로 모든 코어 조각을 수집하세요.",
                    story: "화산 지대에 도착했다. 땅이 흔들리고 용암이 흐른다.\n\n시간이 없다! 최대한 빠르게 움직여야 한다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "큰일이야! 화산이 곧 폭발할 것 같아!"),
                        DialogueLine(speaker: "바이트", text: "모든 경우를 다 해보면 너무 오래 걸려!"),
                        DialogueLine(speaker: "바이트", text: "똑똑하게 접근해야 해. 효율성이 중요해!"),
                        DialogueLine(speaker: "바이트", text: "같은 결과라도 더 빠른 방법이 있어."),
                    ],
                    hints: [
                        "불필요한 이동을 줄이세요.",
                        "같은 길을 두 번 가지 않도록 계획하세요.",
                        "최소한의 명령으로 목표를 달성하세요."
                    ],
                    conceptsToLearn: ["효율성"],
                    width: 7, depth: 7,
                    tiles: [
                        [0, 0, 1, 1, 1, 0, 0],
                        [0, 1, 1, 0, 1, 1, 0],
                        [1, 1, 0, 0, 0, 1, 1],
                        [1, 0, 0, 1, 0, 0, 1],
                        [1, 1, 0, 0, 0, 1, 1],
                        [0, 1, 1, 0, 1, 1, 0],
                        [0, 0, 1, 1, 1, 0, 0],
                    ],
                    startX: 3, startZ: 3, startDirection: .north,
                    gems: [(2, 0), (4, 0), (0, 3), (6, 3)],
                    isLocked: false
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 14-2: 가방 문제 - 최적 선택
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch14-2", number: 2,
                    title: "가방 문제",
                    subtitle: "최적 선택",
                    goal: "제한된 이동 안에 최대한 많은 코어 조각을 수집하세요.",
                    story: "용암이 점점 가까워진다. 모든 걸 가져갈 수는 없다.\n\n제한된 시간 안에 가장 가치 있는 것들을 골라야 한다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "시간이 부족해! 다 가져갈 순 없어."),
                        DialogueLine(speaker: "바이트", text: "어떤 코어가 더 중요한지 판단해야 해."),
                        DialogueLine(speaker: "바이트", text: "이걸 '배낭 문제'라고 부르기도 해."),
                    ],
                    hints: [
                        "모든 코어를 수집할 필요는 없습니다. 최대한 많이 수집하세요.",
                        "가까운 코어부터 수집하면 더 많이 모을 수 있습니다.",
                        "경로를 미리 계획하고 최적의 순서를 정하세요."
                    ],
                    conceptsToLearn: ["최적선택"],
                    width: 8, depth: 6,
                    tiles: [
                        [1, 1, 1, 0, 0, 1, 1, 1],
                        [1, 0, 1, 1, 1, 1, 0, 1],
                        [1, 0, 0, 1, 1, 0, 0, 1],
                        [1, 1, 0, 1, 1, 0, 1, 1],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 1, 1, 1, 1, 0, 0],
                    ],
                    startX: 3, startZ: 5, startDirection: .north,
                    gems: [(0, 0), (7, 0), (0, 3), (7, 3), (3, 1), (4, 1)],
                    switches: [(3, 3), (4, 3)]
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 14-3: 탐욕적 선택 - 그리디
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch14-3", number: 3,
                    title: "탐욕적 선택",
                    subtitle: "그리디 알고리즘",
                    goal: "매 갈림길에서 가장 좋아 보이는 선택을 하세요.",
                    story: "갈림길이 계속 나온다. 매번 최선의 선택을 해야 한다.\n\n눈앞의 최선이 전체의 최선일까?",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "갈림길이다! 어디로 갈까?"),
                        DialogueLine(speaker: "바이트", text: "매 순간 가장 좋아 보이는 걸 선택하는 거야."),
                        DialogueLine(speaker: "바이트", text: "이걸 '탐욕적(그리디) 알고리즘'이라고 해."),
                        DialogueLine(speaker: "바이트", text: "항상 최적은 아니지만, 빠르고 쉬운 방법이야!"),
                    ],
                    hints: [
                        "갈림길에서 코어가 보이는 방향으로 가세요.",
                        "그리디 전략은 현재 최선을 선택합니다.",
                        "모든 코어를 수집하고 스위치를 활성화하세요."
                    ],
                    conceptsToLearn: ["그리디"],
                    width: 8, depth: 8,
                    tiles: [
                        [1, 0, 0, 0, 0, 0, 0, 1],
                        [1, 1, 0, 1, 1, 0, 1, 1],
                        [0, 1, 0, 1, 1, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 1, 1, 0, 1, 0],
                        [1, 1, 0, 1, 1, 0, 1, 1],
                        [1, 0, 0, 0, 0, 0, 0, 1],
                    ],
                    startX: 3, startZ: 3, startDirection: .north,
                    gems: [(0, 0), (7, 0), (0, 7), (7, 7), (3, 1), (4, 1)],
                    switches: [(3, 6), (4, 6)]
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 14-4: 단계별 최적화
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch14-4", number: 4,
                    title: "단계별 최적화",
                    subtitle: "단계적 접근",
                    goal: "큰 문제를 단계별로 나누어 최적화하세요.",
                    story: "화산 내부로 들어왔다. 구역마다 다른 문제가 있다.\n\n각 구역을 하나씩 해결하고 최종 목표에 도달하자.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "한 번에 다 풀려고 하면 머리가 터질 거야."),
                        DialogueLine(speaker: "바이트", text: "구역을 나누고, 하나씩 최적화하자."),
                        DialogueLine(speaker: "바이트", text: "각 단계의 최적해가 모이면 전체 최적해가 돼!"),
                    ],
                    hints: [
                        "맵을 구역별로 나누어 생각하세요.",
                        "각 구역에서 최적의 경로를 찾으세요.",
                        "구역을 연결하는 순서도 중요합니다."
                    ],
                    conceptsToLearn: ["단계적최적화"],
                    width: 9, depth: 9,
                    tiles: [
                        [1, 1, 1, 0, 0, 0, 1, 1, 1],
                        [1, 0, 1, 0, 0, 0, 1, 0, 1],
                        [1, 1, 1, 1, 0, 1, 1, 1, 1],
                        [0, 0, 1, 0, 0, 0, 1, 0, 0],
                        [0, 0, 0, 0, 1, 0, 0, 0, 0],
                        [0, 0, 1, 0, 0, 0, 1, 0, 0],
                        [1, 1, 1, 1, 0, 1, 1, 1, 1],
                        [1, 0, 1, 0, 0, 0, 1, 0, 1],
                        [1, 1, 1, 0, 0, 0, 1, 1, 1],
                    ],
                    startX: 4, startZ: 4, startDirection: .north,
                    gems: [(0, 0), (2, 0), (6, 0), (8, 0), (0, 8), (2, 8), (6, 8), (8, 8)],
                    switches: [(2, 2), (6, 2), (2, 6), (6, 6)]
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 14-5: ⭐ 화산 진압 - 챕터 보스
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch14-5", number: 5,
                    title: "⭐ 화산 진압",
                    subtitle: "챕터 보스",
                    goal: "모든 최적화 기법을 활용해 화산을 진압하세요.",
                    story: "화산의 핵에 도달했다. 마그마가 솟구치고 있다!\n\n제한된 자원으로 최선의 방법을 찾아 화산을 진압해야 한다.\n\n효율성, 최적 선택, 그리디, 단계적 접근... 모든 것을 총동원하자!",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "드디어 화산의 핵이야!"),
                        DialogueLine(speaker: "바이트", text: "여기서 모든 걸 막아야 해!"),
                        DialogueLine(speaker: "바이트", text: "지금까지 배운 최적화 기술을 전부 써야 해."),
                        DialogueLine(speaker: "바이트", text: "효율적으로, 탐욕적으로, 단계적으로!"),
                        DialogueLine(speaker: "바이트", text: "넌 이미 충분히 강해졌어. 할 수 있어!"),
                    ],
                    hints: [
                        "맵 전체를 파악하고 최적의 경로를 계획하세요.",
                        "각 구역을 효율적으로 정리한 후 다음으로 넘어가세요.",
                        "모든 코어 조각과 스위치를 처리해야 합니다."
                    ],
                    conceptsToLearn: ["최적화종합"],
                    width: 10, depth: 10,
                    tiles: [
                        [1, 1, 0, 0, 1, 1, 0, 0, 1, 1],
                        [1, 0, 0, 1, 1, 1, 1, 0, 0, 1],
                        [0, 0, 1, 1, 0, 0, 1, 1, 0, 0],
                        [0, 1, 1, 0, 0, 0, 0, 1, 1, 0],
                        [1, 1, 0, 0, 1, 1, 0, 0, 1, 1],
                        [1, 1, 0, 0, 1, 1, 0, 0, 1, 1],
                        [0, 1, 1, 0, 0, 0, 0, 1, 1, 0],
                        [0, 0, 1, 1, 0, 0, 1, 1, 0, 0],
                        [1, 0, 0, 1, 1, 1, 1, 0, 0, 1],
                        [1, 1, 0, 0, 1, 1, 0, 0, 1, 1],
                    ],
                    startX: 4, startZ: 9, startDirection: .north,
                    gems: [(0, 0), (1, 0), (8, 0), (9, 0), (0, 4), (9, 4), (0, 5), (9, 5)],
                    switches: [(4, 4), (5, 4), (4, 5), (5, 5)]
                ),
            ]
        )
    }
    
    // MARK: - 챕터 11: 정렬의 광산
    private static func createChapter11() -> Chapter {
        Chapter(
            id: "chapter-11",
            number: 12,
            type: .story,
            title: "정렬의 광산",
            subtitle: "정렬의 땅",
            description: "광산의 광물이 뒤섞여있다. 정리해야 제련할 수 있다.",
            icon: "arrow.up.arrow.down",
            color: "orange",
            episodes: [
                // ═══════════════════════════════════════════════════════
                // EP 11-1: 뒤죽박죽 광물
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch11-1", number: 1,
                    title: "뒤죽박죽 광물",
                    subtitle: "정렬의 필요성",
                    goal: "뒤섞인 광물 속에서 특정 보석을 찾으세요.",
                    story: "광산에 들어섰다. 광물이 아무렇게나 흩어져 있다.\n\n정리되지 않은 상태에서 원하는 것을 찾기란 어렵다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "우와, 광물이 완전 뒤죽박죽이야!"),
                        DialogueLine(speaker: "바이트", text: "이 상태에선 원하는 보석을 찾기 어려워."),
                        DialogueLine(speaker: "바이트", text: "일단 하나씩 돌아다니면서 찾아보자."),
                        DialogueLine(speaker: "바이트", text: "정리가 안 되어 있으면 얼마나 비효율적인지 느껴볼 거야."),
                    ],
                    hints: [
                        "맵 전체를 돌아다니며 보석을 찾으세요.",
                        "정렬되지 않은 상태에서 탐색이 얼마나 어려운지 체험하세요.",
                        "반복문과 조건문을 활용하세요."
                    ],
                    newCommands: [],
                    conceptsToLearn: ["정렬필요성"],
                    width: 6, depth: 6,
                    tiles: [
                        [0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 4, startDirection: .north,
                    gems: [(3, 2), (1, 1), (4, 4), (2, 3)],
                    isLocked: false
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 11-2: 하나씩 비교
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch11-2", number: 2,
                    title: "하나씩 비교",
                    subtitle: "버블 정렬",
                    goal: "인접한 광물을 비교하고 교환하며 정렬하세요.",
                    story: "광산 통로에 광물이 일렬로 놓여 있다.\n\n옆에 있는 것끼리 비교해서 순서를 바꾸면 된다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "여기 광물이 일렬로 있어."),
                        DialogueLine(speaker: "바이트", text: "옆에 있는 것끼리 비교해봐."),
                        DialogueLine(speaker: "바이트", text: "'비교하기' 블록으로 두 값을 비교할 수 있어."),
                        DialogueLine(speaker: "바이트", text: "순서가 틀리면 '교환하기'로 바꿔줘."),
                        DialogueLine(speaker: "바이트", text: "이걸 반복하면 자연스럽게 정렬돼!"),
                    ],
                    hints: [
                        "'비교하기' 블록으로 인접한 두 값을 비교하세요.",
                        "순서가 잘못되었으면 '교환하기'로 위치를 바꾸세요.",
                        "이 과정을 반복하면 버블 정렬이 됩니다."
                    ],
                    newCommands: ["compare(a, b)", "swap(a, b)"],
                    conceptsToLearn: ["버블정렬"],
                    width: 8, depth: 4,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 2, startDirection: .east,
                    gems: [(2, 1), (4, 1), (6, 1)],
                    switches: [(3, 1), (5, 1)],
                    isLocked: true
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 11-3: 가장 작은 것 먼저
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch11-3", number: 3,
                    title: "가장 작은 것 먼저",
                    subtitle: "선택 정렬",
                    goal: "전체를 훑어 가장 작은 광물을 먼저 골라내세요.",
                    story: "다른 방법도 있다. 전체를 한번 쭉 보고,\n가장 작은 것을 찾아 앞으로 보내는 거다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "이번엔 다른 방법을 써보자."),
                        DialogueLine(speaker: "바이트", text: "전체를 한바퀴 돌면서 가장 작은 걸 찾아."),
                        DialogueLine(speaker: "바이트", text: "찾았으면 맨 앞으로 보내는 거야."),
                        DialogueLine(speaker: "바이트", text: "이걸 반복하면 선택 정렬이야!"),
                    ],
                    hints: [
                        "먼저 전체를 탐색해 가장 작은 값을 찾으세요.",
                        "찾은 값을 맨 앞의 값과 교환하세요.",
                        "나머지에서 다시 반복하세요."
                    ],
                    newCommands: [],
                    conceptsToLearn: ["선택정렬"],
                    width: 8, depth: 6,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 1, 0, 1, 0, 0],
                        [0, 1, 0, 1, 0, 1, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 4, startDirection: .north,
                    gems: [(1, 1), (3, 1), (5, 1), (6, 1)],
                    switches: [(3, 3), (5, 3)],
                    isLocked: true
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 11-4: 반으로 나눠 찾기
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch11-4", number: 4,
                    title: "반으로 나눠 찾기",
                    subtitle: "이진 탐색",
                    goal: "정렬된 광물에서 이진 탐색으로 원하는 것을 찾으세요.",
                    story: "정렬이 끝나면 탐색이 쉬워진다.\n\n반으로 나눠서 찾으면 훨씬 빠르다!",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "정렬된 상태에서 찾으면 빨라!"),
                        DialogueLine(speaker: "바이트", text: "가운데를 먼저 확인해봐."),
                        DialogueLine(speaker: "바이트", text: "찾는 게 더 작으면 왼쪽, 크면 오른쪽!"),
                        DialogueLine(speaker: "바이트", text: "반씩 줄여나가면 금방 찾을 수 있어."),
                    ],
                    hints: [
                        "가운데 위치부터 확인하세요.",
                        "비교 결과에 따라 왼쪽 또는 오른쪽으로 이동하세요.",
                        "범위를 반씩 줄여나가는 것이 이진 탐색입니다."
                    ],
                    newCommands: [],
                    conceptsToLearn: ["이진탐색"],
                    width: 10, depth: 4,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 5, startZ: 2, startDirection: .north,
                    gems: [(1, 1), (3, 1), (5, 1), (7, 1), (8, 1)],
                    switches: [(4, 1)],
                    isLocked: true
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 11-5: ⭐ 광맥 정리 (챕터 보스)
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch11-5", number: 5,
                    title: "⭐ 광맥 정리",
                    subtitle: "챕터 보스",
                    goal: "정렬과 탐색을 모두 활용해 광맥을 정리하세요.",
                    story: "거대한 광맥이 발견되었다.\n\n뒤섞인 광물을 정렬하고, 원하는 보석을 찾아내야 한다.\n\n지금까지 배운 모든 것을 활용할 때다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "거대한 광맥이야!"),
                        DialogueLine(speaker: "바이트", text: "여기 있는 광물을 전부 정리해야 해."),
                        DialogueLine(speaker: "바이트", text: "정렬하고, 필요한 보석을 찾아내."),
                        DialogueLine(speaker: "바이트", text: "비교, 교환, 탐색... 전부 써야 해!"),
                        DialogueLine(speaker: "바이트", text: "할 수 있어. 넌 이미 배웠잖아!"),
                    ],
                    hints: [
                        "먼저 광물을 정렬하세요.",
                        "정렬 후 이진 탐색으로 원하는 보석을 찾으세요.",
                        "반복문, 조건문, 비교, 교환을 모두 활용하세요."
                    ],
                    newCommands: [],
                    conceptsToLearn: ["정렬종합"],
                    width: 10, depth: 8,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 1, 1, 0, 0, 1, 0],
                        [0, 1, 0, 0, 1, 1, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 1, 1, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 6, startDirection: .north,
                    gems: [(1, 1), (4, 1), (8, 1), (5, 4), (1, 4), (8, 4), (4, 6), (8, 6)],
                    switches: [(5, 1), (4, 4)],
                    isLocked: true
                ),
            ]
        )
    }
    
    // MARK: - 챕터 12: 재귀의 거울숲
    private static func createChapter12() -> Chapter {
        Chapter(
            id: "chapter-12",
            number: 13,
            type: .story,
            title: "재귀의 거울숲",
            subtitle: "재귀의 땅",
            description: "숲이 자기 자신을 품고 있다. 끝이 보여야 멈출 수 있다.",
            icon: "arrow.uturn.backward.circle.fill",
            color: "teal",
            episodes: [
                // ═══════════════════════════════════════════════════════
                // EP 12-1: 거울 속 거울
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch12-1", number: 1,
                    title: "거울 속 거울",
                    subtitle: "재귀 개념",
                    goal: "같은 패턴이 축소 반복되는 구조를 체험하세요.",
                    story: "거울숲에 들어섰다. 거울 안에 또 거울이 비친다.\n\n같은 모습이 점점 작아지며 반복된다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "여기가 거울숲이야..."),
                        DialogueLine(speaker: "바이트", text: "거울 속에 또 거울이 있어!"),
                        DialogueLine(speaker: "바이트", text: "같은 패턴이 작아지면서 반복돼."),
                        DialogueLine(speaker: "바이트", text: "이게 바로 '재귀'야. 자기 자신을 다시 부르는 거지."),
                        DialogueLine(speaker: "바이트", text: "'자기 호출' 블록을 써봐!"),
                    ],
                    hints: [
                        "같은 동작 패턴이 반복되는 것을 관찰하세요.",
                        "'자기 호출' 블록은 현재 함수를 다시 실행합니다.",
                        "재귀는 자기 자신을 호출하는 것입니다."
                    ],
                    newCommands: ["callSelf()"],
                    conceptsToLearn: ["재귀개념"],
                    width: 6, depth: 6,
                    tiles: [
                        [0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 4, startDirection: .north,
                    gems: [(2, 2), (3, 3), (4, 1)],
                    isLocked: false
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 12-2: 끝이 있어야
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch12-2", number: 2,
                    title: "끝이 있어야",
                    subtitle: "기저 조건",
                    goal: "기저 조건을 설정해 무한 재귀를 방지하세요.",
                    story: "거울이 끝없이 반복된다. 멈출 조건이 없으면 영원히 빠져든다.\n\n\"끝이 있어야 돌아올 수 있어.\"",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "잠깐! 멈추지 않으면 영원히 반복돼!"),
                        DialogueLine(speaker: "바이트", text: "재귀에는 반드시 '끝나는 조건'이 있어야 해."),
                        DialogueLine(speaker: "바이트", text: "이걸 '기저 조건'이라고 해."),
                        DialogueLine(speaker: "바이트", text: "조건문으로 멈출 때를 정해줘."),
                        DialogueLine(speaker: "바이트", text: "기저 조건이 없으면... 무한 루프야!"),
                    ],
                    hints: [
                        "조건문으로 재귀가 멈출 때를 정하세요.",
                        "기저 조건: 더 이상 진행할 수 없을 때 멈춥니다.",
                        "'만약 앞이 막혔으면' 멈추도록 설정하세요."
                    ],
                    newCommands: [],
                    conceptsToLearn: ["기저조건"],
                    width: 7, depth: 7,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 1, 0],
                        [0, 1, 0, 1, 0, 1, 0],
                        [0, 1, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 5, startDirection: .north,
                    gems: [(3, 3), (1, 1), (5, 1)],
                    switches: [(5, 5)],
                    isLocked: true
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 12-3: 나무 그리기
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch12-3", number: 3,
                    title: "나무 그리기",
                    subtitle: "프랙탈",
                    goal: "재귀로 가지가 갈라지는 나무 경로를 따라가세요.",
                    story: "숲에 신비로운 나무가 있다. 줄기에서 가지가 뻗고,\n가지에서 또 가지가 뻗는다. 같은 패턴의 반복이다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "이 나무 좀 봐!"),
                        DialogueLine(speaker: "바이트", text: "줄기에서 가지가 나오고, 가지에서 또 가지가 나와."),
                        DialogueLine(speaker: "바이트", text: "이런 걸 '프랙탈'이라고 해."),
                        DialogueLine(speaker: "바이트", text: "재귀로 이 패턴을 따라가보자!"),
                    ],
                    hints: [
                        "줄기를 따라 올라간 후 갈림길에서 재귀적으로 탐색하세요.",
                        "왼쪽 가지 → 재귀 → 오른쪽 가지 → 재귀",
                        "기저 조건: 더 이상 가지가 없을 때 멈추세요."
                    ],
                    newCommands: [],
                    conceptsToLearn: ["프랙탈"],
                    width: 8, depth: 8,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 0, 0, 1, 1, 0],
                        [0, 0, 1, 0, 0, 1, 0, 0],
                        [0, 0, 1, 1, 1, 1, 0, 0],
                        [0, 0, 0, 1, 1, 0, 0, 0],
                        [0, 0, 0, 1, 1, 0, 0, 0],
                        [0, 0, 0, 1, 0, 0, 0, 0],
                    ],
                    startX: 3, startZ: 7, startDirection: .north,
                    gems: [(1, 1), (6, 1), (2, 3), (5, 3)],
                    switches: [(3, 4)],
                    isLocked: true
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 12-4: 미로 탈출
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch12-4", number: 4,
                    title: "미로 탈출",
                    subtitle: "백트래킹",
                    goal: "재귀적 백트래킹으로 미로를 탈출하세요.",
                    story: "거울숲 깊은 곳에 미로가 있다.\n\n막다른 길에 다다르면 되돌아가서 다른 길을 시도해야 한다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "미로다! 길이 복잡해."),
                        DialogueLine(speaker: "바이트", text: "막다른 길이면 되돌아가야 해."),
                        DialogueLine(speaker: "바이트", text: "이걸 '백트래킹'이라고 해."),
                        DialogueLine(speaker: "바이트", text: "앞으로 가보고, 막히면 돌아와서 다른 방향을 시도해."),
                        DialogueLine(speaker: "바이트", text: "재귀적으로 모든 경로를 탐색하는 거야!"),
                    ],
                    hints: [
                        "앞으로 갈 수 있으면 가고, 막히면 되돌아오세요.",
                        "되돌아온 후 다른 방향을 시도하세요.",
                        "재귀 호출로 각 갈림길을 탐색하세요."
                    ],
                    newCommands: [],
                    conceptsToLearn: ["백트래킹"],
                    width: 8, depth: 8,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 0, 1, 1, 0],
                        [0, 0, 0, 1, 0, 1, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 0, 1, 0],
                        [0, 0, 0, 0, 1, 0, 1, 0],
                        [0, 0, 0, 0, 1, 0, 0, 0],
                    ],
                    startX: 4, startZ: 7, startDirection: .north,
                    gems: [(1, 1), (5, 1)],
                    switches: [(6, 3)],
                    isLocked: true
                ),
                
                // ═══════════════════════════════════════════════════════
                // EP 12-5: ⭐ 숲의 심장 (챕터 보스)
                // ═══════════════════════════════════════════════════════
                Episode(
                    id: "ch12-5", number: 5,
                    title: "⭐ 숲의 심장",
                    subtitle: "챕터 보스",
                    goal: "재귀로 중첩된 퍼즐을 해결하고 숲의 심장에 도달하세요.",
                    story: "거울숲의 중심. 숲의 심장이 빛나고 있다.\n\n중첩된 거울 속 퍼즐을 풀어야 도달할 수 있다.\n\n재귀, 기저 조건, 백트래킹... 모든 것을 활용할 때다.",
                    dialogue: [
                        DialogueLine(speaker: "바이트", text: "여기가 숲의 심장이야!"),
                        DialogueLine(speaker: "바이트", text: "거울 속에 거울, 퍼즐 속에 퍼즐..."),
                        DialogueLine(speaker: "바이트", text: "재귀로 하나씩 풀어나가자."),
                        DialogueLine(speaker: "바이트", text: "기저 조건을 잊지 마!"),
                        DialogueLine(speaker: "바이트", text: "막히면 되돌아가서 다시 시도해."),
                        DialogueLine(speaker: "바이트", text: "넌 할 수 있어!"),
                    ],
                    hints: [
                        "외곽에서 중심으로 들어가세요.",
                        "각 층마다 같은 패턴의 퍼즐이 있습니다.",
                        "재귀적으로 안쪽 퍼즐을 풀어나가세요.",
                        "기저 조건: 중심에 도달하면 멈추세요."
                    ],
                    newCommands: [],
                    conceptsToLearn: ["재귀종합"],
                    width: 10, depth: 10,
                    tiles: [
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 1, 0, 0, 0, 0, 0, 0, 1, 0],
                        [0, 1, 0, 1, 1, 1, 1, 0, 1, 0],
                        [0, 1, 0, 1, 0, 0, 1, 0, 1, 0],
                        [0, 1, 0, 1, 0, 0, 1, 0, 1, 0],
                        [0, 1, 0, 1, 1, 1, 1, 0, 1, 0],
                        [0, 1, 0, 0, 0, 0, 0, 0, 1, 0],
                        [0, 1, 1, 1, 1, 1, 1, 1, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                    ],
                    startX: 1, startZ: 8, startDirection: .north,
                    gems: [(1, 1), (8, 1), (4, 4), (5, 5), (8, 8)],
                    switches: [(4, 3), (6, 6)],
                    isLocked: true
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
