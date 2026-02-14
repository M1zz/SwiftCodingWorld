import SwiftUI

// MARK: - Dialogue Box View
struct DialogueBoxView: View {
    let npc: NPC
    let text: String
    let choices: [DialogueChoice]?
    let onAdvance: () -> Void
    let onSelectChoice: (DialogueChoice) -> Void
    let onClose: () -> Void
    
    @State private var displayedText: String = ""
    @State private var isAnimating: Bool = true
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            VStack(spacing: 12) {
                // NPC Header
                HStack(spacing: 12) {
                    Text(npc.emoji)
                        .font(.system(size: 40))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(npc.name)
                            .font(.headline)
                        Text(npc.personality)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button(action: onClose) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                
                Divider()
                
                // Dialogue Text
                Text(displayedText)
                    .font(.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
                
                // Choices or Continue
                if let choices = choices, !choices.isEmpty, !isAnimating {
                    VStack(spacing: 8) {
                        ForEach(choices) { choice in
                            Button(action: { onSelectChoice(choice) }) {
                                HStack {
                                    Text("▸")
                                    Text(choice.text)
                                    Spacer()
                                }
                                .padding(12)
                                .background(Color.accentColor.opacity(0.1))
                                .cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } else if !isAnimating {
                    Button(action: onAdvance) {
                        HStack {
                            Spacer()
                            Text("계속 ▶")
                                .font(.subheadline.bold())
                            Spacer()
                        }
                        .padding(12)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
            .background(Color(.windowBackgroundColor))
            .cornerRadius(16)
            .shadow(radius: 10)
            .padding(24)
        }
        .onAppear {
            animateText()
        }
        .onChange(of: text) { _, _ in
            animateText()
        }
        .onTapGesture {
            if isAnimating {
                // Skip animation
                displayedText = text
                isAnimating = false
            }
        }
    }
    
    private func animateText() {
        displayedText = ""
        isAnimating = true
        
        for (index, char) in text.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.03) {
                if isAnimating {
                    displayedText.append(char)
                    if index == text.count - 1 {
                        isAnimating = false
                    }
                }
            }
        }
    }
}

// MARK: - Quest Log View
struct QuestLogView: View {
    @ObservedObject var storyManager: StoryManager
    @State private var selectedQuest: Quest?
    let onClose: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Label("퀘스트", systemImage: "book.fill")
                    .font(.headline)
                
                Spacer()
                
                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding()
            .background(Color(.controlBackgroundColor))
            
            Divider()
            
            if storyManager.activeQuests.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "text.book.closed")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("진행 중인 퀘스트가 없습니다")
                        .foregroundColor(.secondary)
                    Text("NPC와 대화해서 퀘스트를 받아보세요!")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(storyManager.getActiveQuests()) { quest in
                    QuestRowView(quest: quest, isSelected: selectedQuest?.id == quest.id)
                        .onTapGesture {
                            selectedQuest = quest
                        }
                }
                .listStyle(.sidebar)
            }
        }
        .frame(width: 350, height: 400)
        .background(Color(.windowBackgroundColor))
        .cornerRadius(12)
        .shadow(radius: 10)
    }
}

struct QuestRowView: View {
    let quest: Quest
    let isSelected: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(quest.title)
                    .font(.headline)
                
                Spacer()
                
                if quest.isComplete {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            
            Text(quest.description)
                .font(.caption)
                .foregroundColor(.secondary)
            
            // Objectives
            ForEach(quest.objectives) { objective in
                HStack(spacing: 8) {
                    Image(systemName: objective.isComplete ? "checkmark.square.fill" : "square")
                        .foregroundColor(objective.isComplete ? .green : .secondary)
                        .font(.caption)
                    
                    Text(objective.description)
                        .font(.caption)
                        .foregroundColor(objective.isComplete ? .secondary : .primary)
                    
                    Spacer()
                    
                    Text("\(objective.current)/\(objective.target)")
                        .font(.caption.monospacedDigit())
                        .foregroundColor(.secondary)
                }
            }
            
            // Progress bar
            ProgressView(value: questProgress)
                .tint(quest.isComplete ? .green : .accentColor)
        }
        .padding(12)
        .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
        .cornerRadius(8)
    }
    
    var questProgress: Double {
        let total = quest.objectives.count
        let complete = quest.objectives.filter { $0.isComplete }.count
        return Double(complete) / Double(total)
    }
}

// MARK: - NPC Indicator View (3D 씬 위에 표시)
struct NPCIndicatorView: View {
    let npc: NPC
    let hasQuest: Bool
    let questComplete: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                // Quest indicator
                if hasQuest {
                    Text(questComplete ? "?" : "!")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 24, height: 24)
                        .background(questComplete ? Color.gray : Color.yellow)
                        .clipShape(Circle())
                        .offset(y: -4)
                }
                
                // NPC emoji
                Text(npc.emoji)
                    .font(.system(size: 32))
                
                // Name
                Text(npc.name)
                    .font(.caption2)
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.black.opacity(0.6))
                    .cornerRadius(4)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Story Progress View (챕터 진행도)
struct StoryProgressView: View {
    @ObservedObject var storyManager: StoryManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Current Chapter
            if let chapter = storyManager.chapters.first(where: { $0.number == storyManager.currentChapter }) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("📖 \(chapter.number)장")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(chapter.title)
                            .font(.headline)
                    }
                    
                    Spacer()
                    
                    // Chapter progress
                    let completed = chapter.quests.filter { storyManager.completedQuests.contains($0) }.count
                    Text("\(completed)/\(chapter.quests.count)")
                        .font(.caption.monospacedDigit())
                        .foregroundColor(.secondary)
                }
                
                Text(chapter.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Divider()
            
            // Active Quests Summary
            HStack {
                Image(systemName: "flag.fill")
                    .foregroundColor(.orange)
                Text("진행 중: \(storyManager.activeQuests.count)")
                    .font(.caption)
                
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                Text("완료: \(storyManager.completedQuests.count)")
                    .font(.caption)
            }
        }
        .padding()
        .background(Color(.controlBackgroundColor))
        .cornerRadius(12)
    }
}

// MARK: - Quest Complete Popup
struct QuestCompleteView: View {
    let quest: Quest
    let onContinue: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                Image(systemName: "star.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.yellow)
                
                Text("퀘스트 완료!")
                    .font(.largeTitle.bold())
                
                Text(quest.title)
                    .font(.title2)
                    .foregroundColor(.secondary)
                
                // Story text
                Text(quest.storyText.complete)
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(12)
                
                // Rewards
                if !quest.rewards.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("🎁 보상")
                            .font(.headline)
                        
                        ForEach(quest.rewards, id: \.type) { reward in
                            HStack {
                                Image(systemName: rewardIcon(for: reward.type))
                                    .foregroundColor(.orange)
                                Text(rewardText(for: reward))
                            }
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(12)
                }
                
                Button(action: onContinue) {
                    Text("계속하기")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .cornerRadius(12)
                }
                .buttonStyle(.plain)
            }
            .padding(32)
            .frame(maxWidth: 400)
            .background(Color(.windowBackgroundColor))
            .cornerRadius(20)
            .shadow(radius: 20)
        }
    }
    
    private func rewardIcon(for type: QuestReward.RewardType) -> String {
        switch type {
        case .unlockArea: return "map.fill"
        case .learnSkill: return "sparkles"
        case .getItem: return "gift.fill"
        case .storyProgress: return "book.fill"
        }
    }
    
    private func rewardText(for reward: QuestReward) -> String {
        switch reward.type {
        case .unlockArea: return "새로운 지역 해금!"
        case .learnSkill: return "새 스킬 습득!"
        case .getItem: return "아이템 획득!"
        case .storyProgress: return "스토리 진행!"
        }
    }
}

#Preview("Dialogue") {
    DialogueBoxView(
        npc: SampleStory.npcs[0],
        text: "오, 젊은이! 잘 왔구나. 우리 마을에 큰 문제가 생겼단다...",
        choices: nil,
        onAdvance: {},
        onSelectChoice: { _ in },
        onClose: {}
    )
    .background(Color.gray)
}

#Preview("Quest Complete") {
    QuestCompleteView(
        quest: SampleStory.quests[0],
        onContinue: {}
    )
}
