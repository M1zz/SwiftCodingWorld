import Foundation
import SwiftUI

// MARK: - NPC
struct NPC: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let emoji: String           // 간단한 아바타
    let personality: String     // "친절한 농부", "급한 건축가"
    var dialogues: [Dialogue]
    var currentDialogueIndex: Int = 0
    
    var currentDialogue: Dialogue? {
        guard currentDialogueIndex < dialogues.count else { return nil }
        return dialogues[currentDialogueIndex]
    }
    
    mutating func advanceDialogue() {
        if currentDialogueIndex < dialogues.count - 1 {
            currentDialogueIndex += 1
        }
    }
}

// MARK: - Dialogue
struct Dialogue: Identifiable, Codable, Hashable {
    let id: String
    let text: String
    let emotion: Emotion
    let choices: [DialogueChoice]?
    let triggersQuest: String?  // Quest ID to trigger
    
    enum Emotion: String, Codable {
        case neutral, happy, sad, worried, excited, angry, hopeful
        
        var emoji: String {
            switch self {
            case .neutral: return ""
            case .happy: return "😊"
            case .sad: return "😢"
            case .worried: return "😟"
            case .excited: return "🤩"
            case .angry: return "😠"
            case .hopeful: return "🙏"
            }
        }
    }
}

struct DialogueChoice: Identifiable, Codable, Hashable {
    let id: String
    let text: String
    let nextDialogueId: String?
    let effect: ChoiceEffect?
    
    enum ChoiceEffect: String, Codable {
        case acceptQuest
        case declineQuest
        case giveItem
        case learnSkill
    }
}

// MARK: - Quest
struct Quest: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let description: String
    let giver: String           // NPC id
    var objectives: [QuestObjective]  // var for updating progress
    let rewards: [QuestReward]
    let storyText: StoryText    // 퀘스트 배경 스토리
    
    var isComplete: Bool {
        objectives.allSatisfy { $0.isComplete }
    }
}

struct QuestObjective: Identifiable, Codable, Hashable {
    let id: String
    let description: String
    let type: ObjectiveType
    let target: Int             // 목표 수량
    var current: Int = 0
    
    var isComplete: Bool { current >= target }
    var progress: Double { Double(current) / Double(target) }
    
    enum ObjectiveType: String, Codable {
        case collectGems
        case chopTrees
        case buildBridge
        case activateSwitches
        case reachLocation
        case talkToNPC
        case writeCode          // 특정 코드 패턴 사용
    }
}

struct QuestReward: Codable, Hashable {
    let type: RewardType
    let amount: Int?
    let itemId: String?
    let skillId: String?
    
    enum RewardType: String, Codable {
        case unlockArea
        case learnSkill
        case getItem
        case storyProgress
    }
}

struct StoryText: Codable, Hashable {
    let intro: String           // 퀘스트 수락 시
    let inProgress: String      // 진행 중
    let complete: String        // 완료 시
}

// MARK: - Story Chapter
struct StoryChapter: Identifiable, Codable {
    let id: String
    let number: Int
    let title: String
    let description: String
    let quests: [String]        // Quest IDs in order
    let unlocksArea: String?    // Area to unlock after chapter
}

// MARK: - Story Manager
class StoryManager: ObservableObject {
    static let shared = StoryManager()
    
    @Published var npcs: [NPC] = []
    @Published var quests: [Quest] = []
    @Published var chapters: [StoryChapter] = []
    
    @Published var activeQuests: [String] = []      // Quest IDs
    @Published var completedQuests: Set<String> = []
    @Published var currentChapter: Int = 1
    @Published var unlockedAreas: Set<String> = ["starting-island"]
    
    // 현재 대화 상태
    @Published var isInDialogue: Bool = false
    @Published var currentNPC: NPC?
    @Published var currentDialogueText: String = ""
    
    init() {
        loadStory()
    }
    
    func loadStory() {
        // 샘플 스토리 데이터
        npcs = SampleStory.npcs
        quests = SampleStory.quests
        chapters = SampleStory.chapters
    }
    
    // MARK: - Dialogue
    func startDialogue(with npcId: String) {
        guard var npc = npcs.first(where: { $0.id == npcId }) else { return }
        currentNPC = npc
        isInDialogue = true
        
        if let dialogue = npc.currentDialogue {
            currentDialogueText = dialogue.text
            
            // 퀘스트 트리거 확인
            if let questId = dialogue.triggersQuest,
               !activeQuests.contains(questId),
               !completedQuests.contains(questId) {
                // 자동으로 퀘스트 제안
            }
        }
    }
    
    func advanceDialogue() {
        guard var npc = currentNPC else { return }
        npc.advanceDialogue()
        
        if let dialogue = npc.currentDialogue {
            currentDialogueText = dialogue.text
        } else {
            endDialogue()
        }
        
        // NPC 상태 업데이트
        if let index = npcs.firstIndex(where: { $0.id == npc.id }) {
            npcs[index] = npc
        }
        currentNPC = npc
    }
    
    func selectChoice(_ choice: DialogueChoice) {
        if let effect = choice.effect {
            switch effect {
            case .acceptQuest:
                if let quest = currentNPC?.currentDialogue?.triggersQuest {
                    acceptQuest(quest)
                }
            case .declineQuest:
                break
            case .giveItem:
                break
            case .learnSkill:
                break
            }
        }
        
        if choice.nextDialogueId != nil {
            advanceDialogue()
        } else {
            endDialogue()
        }
    }
    
    func endDialogue() {
        isInDialogue = false
        currentNPC = nil
        currentDialogueText = ""
    }
    
    // MARK: - Quests
    func acceptQuest(_ questId: String) {
        guard !activeQuests.contains(questId),
              !completedQuests.contains(questId) else { return }
        activeQuests.append(questId)
    }
    
    func updateQuestProgress(type: QuestObjective.ObjectiveType, amount: Int = 1) {
        for questId in activeQuests {
            guard var quest = quests.first(where: { $0.id == questId }) else { continue }
            
            for i in quest.objectives.indices {
                if quest.objectives[i].type == type && !quest.objectives[i].isComplete {
                    quest.objectives[i].current += amount
                }
            }
            
            // 퀘스트 완료 확인
            if quest.isComplete {
                completeQuest(questId)
            }
            
            // 업데이트
            if let index = quests.firstIndex(where: { $0.id == questId }) {
                quests[index] = quest
            }
        }
    }
    
    func completeQuest(_ questId: String) {
        activeQuests.removeAll { $0 == questId }
        completedQuests.insert(questId)
        
        // 보상 처리
        if let quest = quests.first(where: { $0.id == questId }) {
            for reward in quest.rewards {
                applyReward(reward)
            }
        }
    }
    
    private func applyReward(_ reward: QuestReward) {
        switch reward.type {
        case .unlockArea:
            if let area = reward.itemId {
                unlockedAreas.insert(area)
            }
        case .learnSkill:
            if let skillId = reward.skillId {
                // SkillManager와 연동
            }
        case .getItem:
            break
        case .storyProgress:
            break
        }
    }
    
    func getActiveQuests() -> [Quest] {
        quests.filter { activeQuests.contains($0.id) }
    }
    
    func getQuestByNPC(_ npcId: String) -> Quest? {
        quests.first { $0.giver == npcId && !completedQuests.contains($0.id) }
    }
}

// MARK: - Sample Story Data
struct SampleStory {
    static let npcs: [NPC] = [
        // ═══════════════════════════════════════════════════════
        // 1. 바이트 (Byte) - 주인공의 가이드 AI
        // ═══════════════════════════════════════════════════════
        NPC(
            id: "byte",
            name: "바이트",
            emoji: "🤖",
            personality: "호기심 많고 장난스러운 AI 가이드",
            dialogues: [
                Dialogue(
                    id: "byte-1",
                    text: "안녕! 나는 바이트야. 너의 가이드가 되어줄게!",
                    emotion: .happy,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "byte-2",
                    text: "나도 기억이 흐릿해... 하지만 함께라면 알아낼 수 있을 거야!",
                    emotion: .hopeful,
                    choices: nil,
                    triggersQuest: nil
                ),
            ]
        ),

        // ═══════════════════════════════════════════════════════
        // 2. 촌장 엘더 (Elder) - 시작의 마을 리더
        // ═══════════════════════════════════════════════════════
        NPC(
            id: "elder",
            name: "촌장 엘더",
            emoji: "👴",
            personality: "현명하고 따뜻하지만 걱정이 많은 마을 리더",
            dialogues: [
                Dialogue(
                    id: "elder-1",
                    text: "오, 젊은이! 잘 왔구나. 우리 마을에 큰 문제가 생겼단다...",
                    emotion: .worried,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "elder-2", 
                    text: "폭풍이 다리를 무너뜨렸어. 이제 건너편 밭에 갈 수가 없단다. 마을 사람들이 굶게 생겼어...",
                    emotion: .sad,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "elder-3",
                    text: "네가 프로그래밍을 할 줄 안다며? 코드로 다리를 다시 지을 수 있겠니?",
                    emotion: .hopeful,
                    choices: [
                        DialogueChoice(id: "accept", text: "네, 도와드릴게요!", nextDialogueId: "elder-4", effect: .acceptQuest),
                        DialogueChoice(id: "ask", text: "어떻게 하면 되나요?", nextDialogueId: "elder-explain", effect: nil)
                    ],
                    triggersQuest: "quest-bridge"
                ),
                Dialogue(
                    id: "elder-4",
                    text: "고맙구나! 먼저 숲에서 나무를 베어와야 해. 목수 아저씨가 도와줄 거야.",
                    emotion: .happy,
                    choices: nil,
                    triggersQuest: nil
                )
            ]
        ),

        // ═══════════════════════════════════════════════════════
        // 3. 목수 카펜터 (Carpenter) - 건축 전문가
        // ═══════════════════════════════════════════════════════
        NPC(
            id: "carpenter",
            name: "목수 카펜터",
            emoji: "👨‍🔧",
            personality: "손재주 좋고 실용적인 건축가",
            dialogues: [
                Dialogue(
                    id: "carpenter-1",
                    text: "다리를 짓는다고? 좋아! 나무 5그루만 베어오면 내가 판자로 만들어줄게.",
                    emotion: .excited,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "carpenter-2",
                    text: "팁을 하나 줄까? 나무 베는 건 반복 작업이야. for 반복문을 쓰면 훨씬 편할 거야!",
                    emotion: .happy,
                    choices: nil,
                    triggersQuest: nil
                )
            ]
        ),

        // ═══════════════════════════════════════════════════════
        // 4. 농부 파머 (Farmer) - 농장 관리자
        // ═══════════════════════════════════════════════════════
        NPC(
            id: "farmer",
            name: "농부 파머",
            emoji: "👩‍🌾",
            personality: "부지런하고 따뜻하며 효율성을 중시하는 농부",
            dialogues: [
                Dialogue(
                    id: "farmer-1",
                    text: "다리가 완성되면 밭에 가서 작물을 수확할 수 있어! 기다리고 있을게.",
                    emotion: .hopeful,
                    choices: nil,
                    triggersQuest: nil
                )
            ]
        ),

        // ═══════════════════════════════════════════════════════
        // 5. 탐험가 익스플로러 (Explorer) - 모험가
        // ═══════════════════════════════════════════════════════
        NPC(
            id: "explorer",
            name: "탐험가 익스플로러",
            emoji: "🧭",
            personality: "용감하고 호기심 많은 모험가",
            dialogues: [
                Dialogue(
                    id: "explorer-1",
                    text: "이 숲은 끝이 없어 보이지만, 패턴이 있어!",
                    emotion: .excited,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "explorer-2",
                    text: "같은 길이 반복된다면, while 반복문을 사용해봐!",
                    emotion: .happy,
                    choices: nil,
                    triggersQuest: nil
                ),
            ]
        ),

        // ═══════════════════════════════════════════════════════
        // 6. 현자 세이지 (Sage) - 고대 프로그래머
        // ═══════════════════════════════════════════════════════
        NPC(
            id: "sage",
            name: "현자 세이지",
            emoji: "🧙‍♂️",
            personality: "신비롭고 지혜로우며 수수께끼를 좋아하는 현자",
            dialogues: [
                Dialogue(
                    id: "sage-1",
                    text: "진실과 거짓, 참과 거짓... 모든 선택에는 결과가 따르지.",
                    emotion: .neutral,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "sage-2",
                    text: "조건문은 세계를 나누는 갈림길이란다.",
                    emotion: .neutral,
                    choices: nil,
                    triggersQuest: nil
                ),
            ]
        ),

        // ═══════════════════════════════════════════════════════
        // 7. 사서 라이브러리안 (Librarian) - 기억의 도서관 관리자
        // ═══════════════════════════════════════════════════════
        NPC(
            id: "librarian",
            name: "사서 라이브러리안",
            emoji: "📚",
            personality: "조용하고 차분하며 완벽주의적인 도서관 관리자",
            dialogues: [
                Dialogue(
                    id: "librarian-1",
                    text: "모든 책에는 이름이 필요해. 변수처럼 말이야.",
                    emotion: .neutral,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "librarian-2",
                    text: "폭풍으로 책들의 이름표가 모두 사라졌어요... 도와주실 수 있나요?",
                    emotion: .worried,
                    choices: [
                        DialogueChoice(id: "help", text: "도와드릴게요!", nextDialogueId: "librarian-3", effect: .acceptQuest),
                        DialogueChoice(id: "later", text: "나중에 올게요", nextDialogueId: nil, effect: nil)
                    ],
                    triggersQuest: "quest-library"
                ),
                Dialogue(
                    id: "librarian-3",
                    text: "감사합니다! 변수를 사용해서 책들을 분류해주세요.",
                    emotion: .happy,
                    choices: nil,
                    triggersQuest: nil
                ),
            ]
        ),

        // ═══════════════════════════════════════════════════════
        // 8. 공장장 팩토리 (Factory) - 자동화 전문가
        // ═══════════════════════════════════════════════════════
        NPC(
            id: "factory",
            name: "공장장 팩토리",
            emoji: "⚙️",
            personality: "효율성에 집착하는 체계적인 자동화 전문가",
            dialogues: [
                Dialogue(
                    id: "factory-1",
                    text: "같은 코드를 반복해서 쓴다고? 그건 함수로 만들어야지!",
                    emotion: .excited,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "factory-2",
                    text: "설계도만 있으면 똑같은 제품을 무한히 만들 수 있어. 함수도 마찬가지지!",
                    emotion: .happy,
                    choices: nil,
                    triggersQuest: nil
                ),
            ]
        ),

        // ═══════════════════════════════════════════════════════
        // 9. 수호자 가디언 (Guardian) - 버그 헌터
        // ═══════════════════════════════════════════════════════
        NPC(
            id: "guardian",
            name: "수호자 가디언",
            emoji: "🛡️",
            personality: "진지하고 집중력 있으며 정의로운 버그 헌터",
            dialogues: [
                Dialogue(
                    id: "guardian-1",
                    text: "버그는 적이 아니야. 코드가 우리에게 보내는 신호지.",
                    emotion: .neutral,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "guardian-2",
                    text: "검은 안개... 이건 1000년 전의 버그 흔적이야.",
                    emotion: .worried,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "guardian-3",
                    text: "함께 이 늪을 정화하자. 에러 메시지를 잘 읽으면 답이 보일 거야.",
                    emotion: .hopeful,
                    choices: [
                        DialogueChoice(id: "accept", text: "함께 하겠습니다!", nextDialogueId: nil, effect: .acceptQuest)
                    ],
                    triggersQuest: "quest-debug"
                ),
            ]
        ),

        // ═══════════════════════════════════════════════════════
        // 10. 설계자 아키텍트 (Architect) - 마스터 코더
        // ═══════════════════════════════════════════════════════
        NPC(
            id: "architect",
            name: "설계자 아키텍트",
            emoji: "🏛️",
            personality: "카리스마 있고 냉철하며 완벽주의적인 전설의 프로그래머",
            dialogues: [
                Dialogue(
                    id: "architect-1",
                    text: "드디어 왔구나... 오랜 시간 기다렸어.",
                    emotion: .neutral,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "architect-2",
                    text: "세계를 멈춘 건 버그가 아니었어... 그건 선택이었지.",
                    emotion: .sad,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "architect-3",
                    text: "1000년 전, 무한 루프에 빠진 세계를 구하기 위해... 나는 모든 것을 멈췄어.",
                    emotion: .sad,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "architect-4",
                    text: "이제 네가 그 코드를 고쳐야 해. 네가... 원래 이 세계를 만든 프로그래머니까.",
                    emotion: .hopeful,
                    choices: [
                        DialogueChoice(id: "truth", text: "나를... 알고 있었나요?", nextDialogueId: "architect-5", effect: nil),
                        DialogueChoice(id: "fix", text: "어떻게 고치죠?", nextDialogueId: "architect-6", effect: nil)
                    ],
                    triggersQuest: "quest-final"
                ),
                Dialogue(
                    id: "architect-5",
                    text: "물론이지. 우린 함께 이 세계를 만들었어. 하지만 너는 기억을 잃었고...",
                    emotion: .sad,
                    choices: nil,
                    triggersQuest: nil
                ),
                Dialogue(
                    id: "architect-6",
                    text: "지금까지 배운 모든 것을 사용해. 알고리즘을 설계하고, 최적화해.",
                    emotion: .neutral,
                    choices: nil,
                    triggersQuest: nil
                ),
            ]
        ),
    ]
    
    static let quests: [Quest] = [
        // ═══════════════════════════════════════════════════════
        // 챕터 1: 시작의 마을
        // ═══════════════════════════════════════════════════════
        Quest(
            id: "quest-bridge",
            title: "무너진 다리",
            description: "폭풍에 무너진 다리를 다시 지어 마을을 구하세요",
            giver: "elder",
            objectives: [
                QuestObjective(
                    id: "obj-1",
                    description: "나무 5그루 벌목하기",
                    type: .chopTrees,
                    target: 5
                ),
                QuestObjective(
                    id: "obj-2", 
                    description: "다리 건설하기",
                    type: .buildBridge,
                    target: 1
                )
            ],
            rewards: [
                QuestReward(type: .unlockArea, amount: nil, itemId: "farm-island", skillId: nil),
                QuestReward(type: .learnSkill, amount: nil, itemId: nil, skillId: "buildBridge")
            ],
            storyText: StoryText(
                intro: "마을의 유일한 다리가 무너졌습니다. 프로그래밍의 힘으로 다시 지어주세요!",
                inProgress: "나무를 베고 다리를 지어주세요. 목수 아저씨가 도와줄 거예요.",
                complete: "다리가 완성되었습니다! 이제 마을 사람들이 밭에 갈 수 있어요!"
            )
        ),

        Quest(
            id: "quest-farm",
            title: "농장 자동화",
            description: "반복되는 농사일을 코드로 자동화하세요",
            giver: "farmer",
            objectives: [
                QuestObjective(
                    id: "obj-harvest",
                    description: "작물 10개 수확하기",
                    type: .collectGems,  // 임시로 보석을 작물로
                    target: 10
                )
            ],
            rewards: [
                QuestReward(type: .learnSkill, amount: nil, itemId: nil, skillId: "harvestAll")
            ],
            storyText: StoryText(
                intro: "농부 아줌마가 허리가 아파서 작물을 못 수확하고 있어요.",
                inProgress: "밭의 작물을 모두 수확해주세요. 반복문을 활용하면 쉬워요!",
                complete: "덕분에 마을에 식량이 생겼어요! 농부 아줌마가 고마워하고 있어요."
            )
        ),

        // ═══════════════════════════════════════════════════════
        // 챕터 2: 루프의 숲
        // ═══════════════════════════════════════════════════════
        Quest(
            id: "quest-forest",
            title: "끝없는 숲 탈출",
            description: "반복되는 숲의 패턴을 파악하고 출구를 찾으세요",
            giver: "explorer",
            objectives: [
                QuestObjective(
                    id: "obj-explore",
                    description: "while 반복문으로 숲 탐험하기",
                    type: .reachLocation,
                    target: 1
                )
            ],
            rewards: [
                QuestReward(type: .learnSkill, amount: nil, itemId: nil, skillId: "whileLoop")
            ],
            storyText: StoryText(
                intro: "탐험가가 숲에서 길을 잃었습니다. 패턴을 찾아 출구로 안내하세요!",
                inProgress: "같은 길이 반복됩니다. while 반복문을 사용해보세요!",
                complete: "드디어 출구를 찾았습니다! 반복문의 힘을 깨달았어요."
            )
        ),

        // ═══════════════════════════════════════════════════════
        // 챕터 3: 조건의 갈림길
        // ═══════════════════════════════════════════════════════
        Quest(
            id: "quest-truth",
            title: "진실의 길",
            description: "거짓말쟁이 표지판을 분별하고 올바른 길을 찾으세요",
            giver: "sage",
            objectives: [
                QuestObjective(
                    id: "obj-logic",
                    description: "논리 연산자로 진실 찾기",
                    type: .reachLocation,
                    target: 1
                )
            ],
            rewards: [
                QuestReward(type: .learnSkill, amount: nil, itemId: nil, skillId: "logicOps")
            ],
            storyText: StoryText(
                intro: "안개 낀 갈림길에서 표지판 하나는 항상 거짓말을 합니다.",
                inProgress: "조건문과 논리 연산자를 사용해 진실을 찾으세요!",
                complete: "진실의 길을 찾았습니다! 논리의 힘을 깨달았어요."
            )
        ),

        // ═══════════════════════════════════════════════════════
        // 챕터 4: 변수의 도서관
        // ═══════════════════════════════════════════════════════
        Quest(
            id: "quest-library",
            title: "잊힌 이름들",
            description: "폭풍에 사라진 책들의 이름표를 변수로 복원하세요",
            giver: "librarian",
            objectives: [
                QuestObjective(
                    id: "obj-vars",
                    description: "변수로 책 분류하기",
                    type: .writeCode,
                    target: 10
                )
            ],
            rewards: [
                QuestReward(type: .learnSkill, amount: nil, itemId: nil, skillId: "variables")
            ],
            storyText: StoryText(
                intro: "도서관의 카탈로그 시스템이 붕괴되었습니다. 변수로 복원하세요!",
                inProgress: "변수를 선언하고 할당해서 책들을 정리하세요.",
                complete: "도서관이 다시 정리되었습니다! 변수의 힘을 깨달았어요."
            )
        ),

        // ═══════════════════════════════════════════════════════
        // 챕터 5: 함수의 공장
        // ═══════════════════════════════════════════════════════
        Quest(
            id: "quest-factory",
            title: "공장 재가동",
            description: "함수를 사용해 자동화 공장을 다시 가동시키세요",
            giver: "factory",
            objectives: [
                QuestObjective(
                    id: "obj-func",
                    description: "함수 정의하고 호출하기",
                    type: .writeCode,
                    target: 5
                )
            ],
            rewards: [
                QuestReward(type: .learnSkill, amount: nil, itemId: nil, skillId: "functions")
            ],
            storyText: StoryText(
                intro: "공장의 설계도(함수)가 손실되었습니다. 재작성하세요!",
                inProgress: "재사용 가능한 함수를 만들어 효율적으로 생산하세요.",
                complete: "공장이 다시 돌아갑니다! 함수의 힘을 깨달았어요."
            )
        ),

        // ═══════════════════════════════════════════════════════
        // 챕터 6: 버그의 늪
        // ═══════════════════════════════════════════════════════
        Quest(
            id: "quest-debug",
            title: "늪의 정화",
            description: "검은 안개(버그)를 찾아 수정하고 늪을 정화하세요",
            giver: "guardian",
            objectives: [
                QuestObjective(
                    id: "obj-fix",
                    description: "버그 찾아 수정하기",
                    type: .writeCode,
                    target: 3
                )
            ],
            rewards: [
                QuestReward(type: .learnSkill, amount: nil, itemId: nil, skillId: "debugging")
            ],
            storyText: StoryText(
                intro: "버그로 오염된 지역을 정화해야 합니다. 에러 메시지를 읽으세요!",
                inProgress: "코드를 한 줄씩 확인하며 버그를 찾으세요.",
                complete: "늪이 정화되었습니다! 디버깅의 힘을 깨달았어요."
            )
        ),

        // ═══════════════════════════════════════════════════════
        // 챕터 7 + 에필로그: 알고리즘 성채
        // ═══════════════════════════════════════════════════════
        Quest(
            id: "quest-final",
            title: "세계의 재부팅",
            description: "1000년 전의 버그를 고치고 세계를 재시작하세요",
            giver: "architect",
            objectives: [
                QuestObjective(
                    id: "obj-algorithm",
                    description: "최적화된 알고리즘 설계하기",
                    type: .writeCode,
                    target: 1
                ),
                QuestObjective(
                    id: "obj-reboot",
                    description: "세계 코어 재부팅하기",
                    type: .activateSwitches,
                    target: 1
                )
            ],
            rewards: [
                QuestReward(type: .storyProgress, amount: nil, itemId: "ending", skillId: nil)
            ],
            storyText: StoryText(
                intro: "1000년 전의 진실이 밝혀졌습니다. 세계를 구할 시간입니다.",
                inProgress: "모든 지식을 총동원해 최적의 알고리즘을 설계하세요.",
                complete: "세계가 다시 시작됩니다... 축하합니다, 프로그래머!"
            )
        ),
    ]
    
    static let chapters: [StoryChapter] = [
        StoryChapter(
            id: "chapter-1",
            number: 1,
            title: "시작의 섬",
            description: "프로그래밍을 배우고 마을을 돕기 시작합니다",
            quests: ["quest-bridge"],
            unlocksArea: "farm-island"
        ),
        StoryChapter(
            id: "chapter-2",
            number: 2,
            title: "풍요의 땅",
            description: "농장을 자동화하고 마을을 발전시킵니다",
            quests: ["quest-farm"],
            unlocksArea: "mountain-island"
        )
    ]
}

// MARK: - Dialogue Emotion Extension
extension Dialogue.Emotion {
    // 추가: 이미 위에서 정의됨
}
