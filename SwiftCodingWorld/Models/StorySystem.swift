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
        NPC(
            id: "elder",
            name: "촌장 할아버지",
            emoji: "👴",
            personality: "마을을 걱정하는 현명한 어른",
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
        NPC(
            id: "carpenter",
            name: "목수 아저씨",
            emoji: "👨‍🔧",
            personality: "손재주 좋은 장인",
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
        NPC(
            id: "farmer",
            name: "농부 아줌마",
            emoji: "👩‍🌾",
            personality: "부지런하고 따뜻한",
            dialogues: [
                Dialogue(
                    id: "farmer-1",
                    text: "다리가 완성되면 밭에 가서 작물을 수확할 수 있어! 기다리고 있을게.",
                    emotion: .hopeful,
                    choices: nil,
                    triggersQuest: nil
                )
            ]
        )
    ]
    
    static let quests: [Quest] = [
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
        )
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
