import SwiftUI

// MARK: - 단원 시작 화면
struct LessonIntroView: View {
    let lesson: Lesson
    let onStart: () -> Void
    let onClose: () -> Void
    
    @State private var showingDetails = false
    
    var body: some View {
        ZStack {
            // 배경
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 헤더
                headerSection
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // 동기부여 질문
                        motivationSection
                        
                        // 학습 목표
                        objectivesSection
                        
                        // 이전 단원 복습 (있으면)
                        if !lesson.prerequisites.isEmpty {
                            prerequisitesSection
                        }
                        
                        // 핵심 개념 미리보기
                        conceptsPreviewSection
                    }
                    .padding(24)
                }
                
                // 시작 버튼
                startButton
            }
            .frame(maxWidth: 600, maxHeight: 700)
            .background(Color(.windowBackgroundColor))
            .cornerRadius(20)
            .shadow(radius: 20)
        }
    }
    
    // MARK: - Sections
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("📚 \(lesson.unitNumber)단원")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(lesson.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text(lesson.subtitle)
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: onClose) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title)
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(24)
        .background(Color.accentColor.opacity(0.1))
    }
    
    private var motivationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("생각해보기", systemImage: "lightbulb.fill")
                .font(.headline)
                .foregroundColor(.orange)
            
            Text(lesson.motivationQuestion)
                .font(.title3)
                .italic()
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(12)
        }
    }
    
    private var objectivesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("🎯 이번 단원에서 배울 것", systemImage: "target")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(lesson.learningObjectives, id: \.self) { objective in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "checkmark.circle")
                            .foregroundColor(.green)
                        Text(objective)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.green.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    private var prerequisitesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("📝 지난 단원 복습", systemImage: "arrow.counterclockwise")
                .font(.headline)
                .foregroundColor(.blue)
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(lesson.prerequisites, id: \.self) { prereq in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.blue)
                        Text(prereq)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    private var conceptsPreviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("💡 배울 개념", systemImage: "book.fill")
                .font(.headline)
                .foregroundColor(.purple)
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 12) {
                ForEach(lesson.keyConcepts) { concept in
                    ConceptCard(concept: concept, isPreview: true)
                }
            }
        }
    }
    
    private var startButton: some View {
        Button(action: onStart) {
            HStack {
                Text("학습 시작하기")
                    .fontWeight(.semibold)
                Image(systemName: "arrow.right.circle.fill")
            }
            .font(.title3)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.accentColor)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
        .padding(24)
    }
}

// MARK: - 개념 카드
struct ConceptCard: View {
    let concept: Concept
    var isPreview: Bool = false
    var onTap: (() -> Void)? = nil
    
    var body: some View {
        Button(action: { onTap?() }) {
            VStack(alignment: .leading, spacing: 8) {
                if let icon = concept.visualExample {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(.purple)
                }
                
                Text(concept.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                if !isPreview {
                    Text(concept.explanation.prefix(100) + "...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(3)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.purple.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 개념 상세 팝업
struct ConceptPopupView: View {
    let concept: Concept
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)
            
            VStack(spacing: 0) {
                // 헤더
                HStack {
                    if let icon = concept.visualExample {
                        Image(systemName: icon)
                            .font(.title)
                            .foregroundColor(.purple)
                    }
                    
                    Text(concept.title)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                .padding()
                .background(Color.purple.opacity(0.1))
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // 설명
                        Text(concept.explanation)
                            .font(.body)
                        
                        // 코드 예시
                        if let code = concept.codeExample {
                            VStack(alignment: .leading, spacing: 8) {
                                Label("코드 예시", systemImage: "chevron.left.forwardslash.chevron.right")
                                    .font(.headline)
                                    .foregroundColor(.green)
                                
                                Text(code)
                                    .font(.system(.body, design: .monospaced))
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color(.textBackgroundColor))
                                    .cornerRadius(8)
                            }
                        }
                        
                        // 흔한 실수
                        if let mistakes = concept.commonMistakes, !mistakes.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Label("⚠️ 흔한 실수", systemImage: "exclamationmark.triangle")
                                    .font(.headline)
                                    .foregroundColor(.orange)
                                
                                ForEach(mistakes, id: \.self) { mistake in
                                    HStack(alignment: .top, spacing: 8) {
                                        Text("•")
                                            .foregroundColor(.orange)
                                        Text(mistake)
                                    }
                                }
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.orange.opacity(0.1))
                                .cornerRadius(8)
                            }
                        }
                    }
                    .padding()
                }
                
                // 확인 버튼
                Button(action: onDismiss) {
                    Text("이해했어요! 👍")
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple)
                        .cornerRadius(12)
                }
                .buttonStyle(.plain)
                .padding()
            }
            .frame(maxWidth: 500, maxHeight: 600)
            .background(Color(.windowBackgroundColor))
            .cornerRadius(16)
            .shadow(radius: 20)
        }
    }
}

// MARK: - 단원 완료 화면
struct LessonCompleteView: View {
    let lesson: Lesson
    let onNext: () -> Void
    let onReview: () -> Void
    
    @State private var showConfetti = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // 축하 아이콘
                ZStack {
                    Circle()
                        .fill(Color.green.opacity(0.2))
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                }
                .scaleEffect(showConfetti ? 1 : 0.5)
                .animation(.spring(response: 0.5, dampingFraction: 0.6), value: showConfetti)
                
                // 제목
                VStack(spacing: 8) {
                    Text("🎉 \(lesson.unitNumber)단원 완료!")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(lesson.title)
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                
                // 배운 것 요약
                VStack(alignment: .leading, spacing: 12) {
                    Text(lesson.summary)
                        .font(.body)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
                
                // 버튼들
                HStack(spacing: 16) {
                    Button(action: onReview) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("복습하기")
                        }
                        .foregroundColor(.blue)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: onNext) {
                        HStack {
                            Text("다음 단원")
                            Image(systemName: "arrow.right.circle.fill")
                        }
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green)
                        .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(32)
            .frame(maxWidth: 500)
            .background(Color(.windowBackgroundColor))
            .cornerRadius(20)
            .shadow(radius: 20)
            .onAppear {
                showConfetti = true
            }
        }
    }
}

// MARK: - 스테이지 시작 화면 (간단한 목표 표시)
struct StageIntroView: View {
    let stage: LessonStage
    let lesson: Lesson
    let onStart: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 단원 정보
            HStack {
                Text("📚 \(lesson.unitNumber)단원")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.accentColor.opacity(0.1))
                    .cornerRadius(4)
                
                Text("스테이지 \(stage.number)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // 제목
            Text(stage.title)
                .font(.title2)
                .fontWeight(.bold)
            
            // 목표
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "target")
                    .foregroundColor(.orange)
                Text(stage.goal)
                    .font(.headline)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.orange.opacity(0.1))
            .cornerRadius(8)
            
            // 설명
            Text(stage.description)
                .font(.body)
                .foregroundColor(.secondary)
            
            // 새 명령어 (있으면)
            if let newCommands = stage.newCommands, !newCommands.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Label("🆕 새 명령어", systemImage: "plus.circle")
                        .font(.headline)
                        .foregroundColor(.green)
                    
                    ForEach(newCommands, id: \.self) { command in
                        Text(command)
                            .font(.system(.body, design: .monospaced))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(6)
                    }
                }
            }
            
            // 배울 개념 (있으면)
            if !stage.conceptsToLearn.isEmpty {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.purple)
                    Text("이 스테이지에서 배울 개념이 있어요!")
                        .font(.subheadline)
                        .foregroundColor(.purple)
                }
                .padding(8)
                .background(Color.purple.opacity(0.1))
                .cornerRadius(8)
            }
            
            // 시작 버튼
            Button(action: onStart) {
                HStack {
                    Text("시작하기")
                    Image(systemName: "play.fill")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.accentColor)
                .cornerRadius(12)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color(.windowBackgroundColor))
        .cornerRadius(16)
    }
}

// MARK: - 힌트 버튼
struct HintButton: View {
    let hints: [String]
    @State private var currentHintIndex = 0
    @State private var showHint = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: {
                withAnimation {
                    showHint.toggle()
                }
            }) {
                HStack {
                    Image(systemName: showHint ? "lightbulb.fill" : "lightbulb")
                    Text("힌트")
                }
                .foregroundColor(.yellow)
            }
            .buttonStyle(.plain)
            
            if showHint && !hints.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text(hints[currentHintIndex])
                        .font(.callout)
                        .padding()
                        .background(Color.yellow.opacity(0.1))
                        .cornerRadius(8)
                    
                    if hints.count > 1 {
                        HStack {
                            Text("\(currentHintIndex + 1) / \(hints.count)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            if currentHintIndex < hints.count - 1 {
                                Button("다음 힌트") {
                                    currentHintIndex += 1
                                }
                                .font(.caption)
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 학습 진행 표시기
struct LessonProgressIndicator: View {
    let lesson: Lesson
    let completedStages: Set<String>
    
    var progress: Double {
        guard !lesson.stages.isEmpty else { return 0 }
        let completed = lesson.stages.filter { completedStages.contains($0.id) }.count
        return Double(completed) / Double(lesson.stages.count)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("\(lesson.unitNumber)단원: \(lesson.title)")
                    .font(.headline)
                
                Spacer()
                
                Text("\(Int(progress * 100))%")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.accentColor)
                        .frame(width: geometry.size.width * progress)
                }
            }
            .frame(height: 8)
        }
    }
}

// MARK: - 단원 목록 아이템
struct LessonListItem: View {
    let lesson: Lesson
    let isCompleted: Bool
    let isLocked: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: {
            if !isLocked {
                onTap()
            }
        }) {
            HStack(spacing: 16) {
                // 상태 아이콘
                ZStack {
                    Circle()
                        .fill(statusColor.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    if isLocked {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.gray)
                    } else if isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    } else {
                        Text("\(lesson.unitNumber)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.accentColor)
                    }
                }
                
                // 정보
                VStack(alignment: .leading, spacing: 4) {
                    Text(lesson.title)
                        .font(.headline)
                        .foregroundColor(isLocked ? .gray : .primary)
                    
                    Text(lesson.subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    // 학습 목표 미리보기
                    if !isLocked {
                        Text(lesson.learningObjectives.first ?? "")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(isLocked ? .gray.opacity(0.5) : .secondary)
            }
            .padding()
            .background(isLocked ? Color.gray.opacity(0.05) : Color(.controlBackgroundColor))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
        .disabled(isLocked)
    }
    
    private var statusColor: Color {
        if isLocked { return .gray }
        if isCompleted { return .green }
        return .accentColor
    }
}

// MARK: - Preview
#Preview("Lesson Intro") {
    LessonIntroView(
        lesson: Lesson.allLessons[1],
        onStart: {},
        onClose: {}
    )
}

#Preview("Concept Popup") {
    ConceptPopupView(
        concept: Lesson.allLessons[1].keyConcepts[0],
        onDismiss: {}
    )
}

#Preview("Lesson Complete") {
    LessonCompleteView(
        lesson: Lesson.allLessons[0],
        onNext: {},
        onReview: {}
    )
}
