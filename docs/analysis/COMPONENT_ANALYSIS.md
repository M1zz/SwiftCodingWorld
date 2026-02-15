# 주요 컴포넌트 분석 리포트

**분석 일시**: 2026-02-15
**분석자**: 타이슨 (시니어 개발자)

---

## 📋 목차
1. [SwiftCodingWorldApp.swift - 엔트리포인트](#1-swiftcodingworldappswift)
2. [ContentView.swift - 핵심 로직](#2-contentviewswift)
3. [MainView.swift - 메인 UI](#3-mainviewswift)
4. [아키텍처 분석](#4-아키텍처-분석)
5. [개선 제안](#5-개선-제안)

---

## 1. SwiftCodingWorldApp.swift

### 파일 경로
`SwiftCodingWorld/App/SwiftCodingWorldApp.swift`

### 역할
애플리케이션의 **진입점(Entry Point)**

### 주요 기능
```swift
@main
struct SwiftCodingWorldApp: App {
    var body: some Scene {
        WindowGroup {
            MainView()
                .frame(minWidth: 1200, minHeight: 700)
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 1400, height: 900)
    }
}
```

### 분석
- **`@main`**: SwiftUI 앱의 진입점 표시
- **`WindowGroup`**: macOS 멀티윈도우 지원 Scene
- **초기 뷰**: `MainView()`를 루트 뷰로 설정
- **윈도우 설정**:
  - 최소 크기: 1200x700
  - 기본 크기: 1400x900
  - 스타일: `.titleBar` (macOS 네이티브 타이틀바)

### 설계 평가
✅ **장점**
- 단순하고 명확한 진입점
- macOS 표준 윈도우 관리 활용
- 적절한 최소/기본 크기 지정

---

## 2. ContentView.swift

### 파일 경로
`SwiftCodingWorld/Views/ContentView.swift`

### 역할
**프로토타입 게임 뷰** - Swift 코딩 학습용 3D 퍼즐 게임 인터페이스

### 핵심 데이터 모델
```swift
@StateObject private var world = WorldModel()          // 게임 월드 상태
@StateObject private var executor: CommandExecutor     // 코드 실행 엔진
@StateObject private var sceneManager: SceneManager    // 3D 씬 관리자
@State private var code: String = "moveForward()\n"    // 사용자 코드
@State private var currentLevelIndex: Int = 2          // 현재 레벨
```

### 아키텍처 패턴
**MVVM (Model-View-ViewModel)** + **SceneKit 통합**

```
View (ContentView)
  ↓
StateObjects (WorldModel, CommandExecutor, SceneManager)
  ↓
SceneKit 3D Scene
```

### 주요 기능 분석

#### 2.1 레이아웃 구조
```swift
HSplitView {
    leftPanel   // 명령어 + 코드 에디터
    rightPanel  // 3D 월드 + 제어버튼
}
```

**Left Panel** (400~500px):
- 레벨 네비게이션 헤더
- 목표/설명/힌트 표시
- 코드 에디터 (TextEditor)
- 명령어 삽입 버튼 바

**Right Panel** (500px+):
- SceneKit 3D 뷰
- 점수 오버레이 (Gems/Switches)
- 실행/리셋 버튼
- 완료 오버레이

#### 2.2 코드 실행 흐름
```swift
runCode()
  → world.reset()
  → sceneManager.resetCharacterPosition()
  → executor.execute(code: code)
  → (애니메이션 실행)
  → world.isComplete 감지
  → showCompletion = true
```

#### 2.3 초기화 패턴
```swift
init() {
    let w = WorldModel()
    let sm = SceneManager(world: w)
    let ex = CommandExecutor(world: w)
    ex.setSceneManager(sm)  // 상호 참조 설정

    _world = StateObject(wrappedValue: w)
    _executor = StateObject(wrappedValue: ex)
    _sceneManager = StateObject(wrappedValue: sm)
}
```

**주의점**: 3개의 객체가 강하게 결합되어 있어 초기화 순서 중요

#### 2.4 레벨 시스템
- **레벨 데이터**: `levels` 배열 (파일 하단에 정의 - 코드에는 보이지 않음)
- **레벨 전환**: `previousLevel()` / `nextLevel()` / `loadLevel()`
- **진행 추적**: `currentLevelIndex`로 상태 관리

#### 2.5 UI 인터랙션
| 액션 | 트리거 | 결과 |
|------|--------|------|
| 명령어 버튼 클릭 | `insertCommand()` | 코드 에디터에 명령어 추가 |
| 실행 버튼 | `runCode()` | 코드 파싱 및 캐릭터 애니메이션 |
| 리셋 버튼 | `resetWorld()` | 월드 및 코드 초기화 |
| 레벨 완료 | `world.isComplete` | 완료 팝업 표시 |

### 설계 평가
✅ **장점**
- SwiftUI + SceneKit 통합이 깔끔함
- 상태 관리가 명확 (StateObject 활용)
- UI 레이아웃이 논리적으로 분리됨
- 에러 표시 기능 내장

⚠️ **개선 필요**
- `levels` 배열 정의가 코드에서 분리되어야 함 (현재는 하단 또는 별도 파일)
- init()에서 순환 참조 가능성 (ex.setSceneManager)
- 하드코딩된 레벨 인덱스 (currentLevelIndex = 2)
- 코드 에디터에 구문 강조 기능 부재

---

## 3. MainView.swift

### 파일 경로
`SwiftCodingWorld/Views/MainView.swift`

### 역할
**메인 애플리케이션 컨테이너** - 챕터/에피소드 기반 스토리 모드 + 커스텀 모드 관리

### 핵심 상태 관리
```swift
@State private var isCustomMode: Bool = false           // 모드 전환
@State private var showChapterList: Bool = true         // 사이드바 토글
@StateObject private var chapterManager = ChapterManager.shared  // 챕터 데이터
@State private var selectedChapter: Chapter?            // 선택된 챕터
@State private var selectedEpisode: Episode?            // 선택된 에피소드
@State private var showAdminPanel: Bool = false         // 관리자 모드
```

### 아키텍처 구조
```
MainView
  ├─ topToolbar (챕터 선택, 모드 전환, 관리자)
  └─ HSplitView
      ├─ EpisodeListPanel (좌측 사이드바)
      └─ 메인 컨텐츠
          ├─ CustomModeView (커스텀 모드)
          ├─ EpisodeGamePlayView (에피소드 플레이)
          └─ SelectChapterPrompt (선택 안내)
```

### 주요 기능 분석

#### 3.1 챕터 시스템
```swift
// 챕터 타입별 표시 이름
func chapterDisplayName(_ chapter: Chapter) -> String {
    switch chapter.type {
    case .prologue:  return "프롤로그: \(chapter.title)"
    case .epilogue:  return "에필로그: \(chapter.title)"
    case .bonus:     return "외전: \(chapter.title)"
    case .story:     return "챕터 \(chapter.number): \(chapter.title)"
    }
}
```

**챕터 데이터 구조**:
- `ChapterManager.shared`: 싱글톤 패턴
- `Chapter`: id, number, title, subtitle, type, episodes, icon, color
- `Episode`: 각 챕터 내 개별 스테이지

#### 3.2 네비게이션 플로우
```
앱 실행
  → onAppear: 첫 챕터 자동 선택
  → 사용자가 챕터 선택 (Menu)
  → 사이드바에서 에피소드 선택
  → EpisodeGamePlayView 표시 (.id로 강제 새로고침)
  → 에피소드 완료 시 handleEpisodeComplete()
  → 자동으로 다음 에피소드/챕터로 이동
```

#### 3.3 에피소드 완료 처리
```swift
private func handleEpisodeComplete(_ episode: Episode, in chapter: Chapter) {
    if episodeIndex + 1 < episodes.count {
        // 같은 챕터의 다음 에피소드
    } else if chapterIndex + 1 < chapters.count {
        // 다음 챕터의 첫 에피소드
    } else {
        // 모든 챕터 완료
    }
}
```

#### 3.4 Top Toolbar 기능
| 요소 | 기능 |
|------|------|
| 사이드바 토글 | `showChapterList.toggle()` |
| 챕터 메뉴 | 모든 챕터 목록 + 현재 챕터 표시 |
| 진행도 표시 | `chapter.completedEpisodes/totalEpisodes` |
| 커스텀 모드 버튼 | 스토리 모드 ↔ 커스텀 모드 전환 |
| 관리자 버튼 | `StageBuilderView` 모달 표시 |

#### 3.5 두 가지 모드

**스토리 모드** (`isCustomMode = false`):
- 챕터/에피소드 기반 진행
- `EpisodeGamePlayView` 사용
- 진행도 추적

**커스텀 모드** (`isCustomMode = true`):
- 자유 코딩 환경
- `CustomModeView` 사용
- 그리드 에디터 제공

#### 3.6 Legacy View 컴포넌트
MainView 파일 내 레거시 뷰들:
- `LessonStageRow`: 레슨 스테이지 목록 아이템
- `SelectLessonPrompt`: 선택 안내 화면
- `LessonStagePreviewView`: 스테이지 상세 미리보기
- `LessonGamePlayView`: 레슨 게임 플레이 뷰
- `StageRow`, `StagePreviewView`, `GamePlayView`: 일반 스테이지용
- `CustomModeView`: 커스텀 모드 뷰

**주의**: 이 파일은 **1314줄**로 매우 길며, 여러 뷰 컴포넌트를 포함하고 있음

### 설계 평가
✅ **장점**
- 유연한 챕터/에피소드 구조
- 스토리 모드 + 커스텀 모드 동시 지원
- 관리자 도구 통합
- 자동 진행 시스템 (다음 에피소드 이동)
- `.id(episode.id)`로 뷰 강제 새로고침 (버그 방지)

⚠️ **개선 필요**
- **파일 크기 문제**: 1314줄은 단일 파일로 너무 큼
- **뷰 분리 필요**: Legacy 뷰들을 별도 파일로 추출
- **중복 코드**: `LessonGamePlayView`와 `GamePlayView`가 유사
- **하드코딩**: 챕터 색상이 문자열로 매핑 (switch문)
- **싱글톤 의존**: `ChapterManager.shared` 테스트 어려움

---

## 4. 아키텍처 분석

### 4.1 전체 구조도
```
SwiftCodingWorldApp (진입점)
  └─ MainView (메인 컨테이너)
      ├─ 스토리 모드
      │   ├─ EpisodeListPanel
      │   └─ EpisodeGamePlayView
      │       ├─ WorldModel
      │       ├─ CommandExecutor
      │       └─ SceneManager (SceneKit)
      ├─ 커스텀 모드
      │   └─ CustomModeView
      └─ 관리자 모드
          └─ StageBuilderView (모달)
```

### 4.2 데이터 흐름
```
ChapterManager (싱글톤)
  ↓
MainView (챕터/에피소드 선택)
  ↓
EpisodeGamePlayView (게임 실행)
  ↓
WorldModel ← CommandExecutor ← 사용자 코드
  ↓
SceneManager → SceneKit 3D 렌더링
```

### 4.3 기술 스택
| 계층 | 기술 |
|------|------|
| UI Framework | SwiftUI (macOS) |
| 3D Rendering | SceneKit |
| 상태 관리 | @StateObject, @State, @Binding |
| 디자인 패턴 | MVVM, Singleton |
| 언어 | Swift (macOS 타겟) |

### 4.4 주요 객체 관계
```swift
// 강한 결합 관계
CommandExecutor → WorldModel (참조)
CommandExecutor → SceneManager (참조)
SceneManager → WorldModel (참조)

// 데이터 흐름
ChapterManager (싱글톤) → MainView → EpisodeGamePlayView
```

---

## 5. 개선 제안

### 5.1 우선순위 높음 🔴

#### 1) MainView.swift 파일 분리
**현재 문제**: 1314줄의 단일 파일
**해결 방안**:
```
Views/
  ├─ MainView.swift (메인 컨테이너만)
  ├─ EpisodeViews/
  │   ├─ EpisodeListPanel.swift
  │   ├─ EpisodeGamePlayView.swift
  │   └─ SelectChapterPrompt.swift
  ├─ LessonViews/
  │   ├─ LessonStageRow.swift
  │   ├─ LessonStagePreviewView.swift
  │   └─ LessonGamePlayView.swift
  ├─ StageViews/
  │   ├─ StageRow.swift
  │   └─ StagePreviewView.swift
  └─ CustomModeView.swift
```

#### 2) 순환 참조 방지
**현재 패턴**:
```swift
ex.setSceneManager(sm)  // 초기화 후 수동 설정
```

**개선안**: Dependency Injection
```swift
class CommandExecutor {
    private let world: WorldModel
    private weak var sceneManager: SceneManager?

    init(world: WorldModel, sceneManager: SceneManager?) {
        self.world = world
        self.sceneManager = sceneManager
    }
}
```

#### 3) ContentView 역할 정리
**현재**: 프로토타입 게임 뷰가 `ContentView`라는 일반적 이름 사용
**제안**: `PrototypeGameView.swift` 또는 `LegacyCodePlaygroundView.swift`로 변경

### 5.2 우선순위 중간 🟡

#### 4) 레벨 데이터 외부화
```swift
// 현재: levels 배열이 코드 내 하드코딩
// 제안: JSON 또는 별도 파일로 관리
struct LevelDatabase {
    static func loadLevels() -> [Level] {
        // JSON 파싱 또는 외부 데이터 로드
    }
}
```

#### 5) 챕터 색상 타입 안전화
```swift
// 현재: 문자열 기반 switch
var chapterColor: Color {
    switch chapter.color {
    case "green": return .green
    ...
}

// 제안: Enum 사용
enum ChapterColor: String, Codable {
    case green, blue, purple, orange, red, brown, gray, indigo, pink

    var color: Color {
        switch self {
        case .green: return .green
        ...
        }
    }
}
```

#### 6) 싱글톤 의존성 주입
```swift
// 현재
@StateObject private var chapterManager = ChapterManager.shared

// 제안
@StateObject private var chapterManager: ChapterManager

init(chapterManager: ChapterManager = .shared) {
    _chapterManager = StateObject(wrappedValue: chapterManager)
}
```

### 5.3 우선순위 낮음 🟢

#### 7) 코드 에디터 개선
- 구문 강조 (Syntax Highlighting)
- 자동 완성
- 줄 번호 표시

#### 8) 테스트 코드 작성
- WorldModel 단위 테스트
- CommandExecutor 동작 테스트
- ChapterManager 데이터 테스트

#### 9) 접근성 개선
- VoiceOver 지원
- 키보드 단축키
- 고대비 모드

---

## 6. 결론

### 프로젝트 현황
이 프로젝트는 **Swift 코딩 학습용 3D 퍼즐 게임**으로, SwiftUI와 SceneKit을 활용한 macOS 앱입니다.

**핵심 강점**:
- ✅ 명확한 교육 목적의 게임 플로우
- ✅ SwiftUI + SceneKit 통합이 잘 구현됨
- ✅ 챕터/에피소드 구조로 확장 가능
- ✅ 스토리 모드 + 커스텀 모드 지원

**주요 과제**:
- ⚠️ 파일 크기 관리 (MainView.swift 1314줄)
- ⚠️ 객체 간 강한 결합
- ⚠️ 레거시 뷰와 신규 뷰 혼재

### 다음 단계 추천
1. **코드 정리**: MainView.swift 분리 (우선순위 🔴)
2. **리팩토링**: 순환 참조 제거 및 DI 적용
3. **데이터 관리**: 레벨/챕터 데이터 외부화
4. **문서화**: 주요 클래스에 DocC 주석 추가
5. **테스트**: 핵심 로직 단위 테스트 작성

---

**분석 완료일**: 2026-02-15
**검토자**: 타이슨 (시니어 개발자)
