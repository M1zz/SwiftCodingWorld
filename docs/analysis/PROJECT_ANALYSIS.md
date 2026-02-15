# SwiftCodingWorld 프로젝트 종합 분석 문서

**작성일**: 2026-02-15
**작성자**: 타이슨 (시니어 개발자)
**프로젝트 경로**: `/Users/leeo/Documents/code/SwiftCodingWorld`

---

## 📋 목차

1. [프로젝트 개요](#1-프로젝트-개요)
2. [아키텍처 구조](#2-아키텍처-구조)
3. [핵심 기능](#3-핵심-기능)
4. [파일 구조](#4-파일-구조)
5. [주요 컴포넌트 분석](#5-주요-컴포넌트-분석)
6. [데이터 흐름](#6-데이터-흐름)
7. [기술 스택](#7-기술-스택)
8. [개선 가능 영역](#8-개선-가능-영역)
9. [결론](#9-결론)

---

## 1. 프로젝트 개요

### 1.1 프로젝트 정보

| 항목 | 내용 |
|------|------|
| **프로젝트명** | SwiftCodingWorld (코딩 월드) |
| **타입** | 교육용 비주얼 프로그래밍 게임 |
| **플랫폼** | macOS 14.0+ |
| **언어** | Swift 5.0 |
| **프레임워크** | SwiftUI, SceneKit |
| **번들 ID** | com.devplace.SwiftCodingWorld |

### 1.2 프로젝트 목적

**SwiftCodingWorld**는 블록 기반 프로그래밍을 통해 3D 세계에서 캐릭터를 조작하고 퍼즐을 해결하는 **교육용 인터랙티브 학습 도구**입니다.

**핵심 교육 목표**:
- 순차 실행, 반복문, 조건문 등 프로그래밍 기본 개념 학습
- 비주얼 블록 프로그래밍을 통한 직관적 코딩 교육
- 3D 시각화를 통한 실시간 피드백 제공

### 1.3 주요 특징

✅ **블록 기반 프로그래밍 인터페이스**
- Scratch/블록클리 스타일의 드래그 앤 드롭 UI
- 반복문, 조건문, 함수 정의 등 다양한 제어 구조 지원

✅ **3D 월드 시각화**
- SceneKit 기반 고품질 3D 렌더링
- PBR 텍스처를 활용한 사실적인 그래픽

✅ **스토리 기반 학습**
- 챕터/에피소드 시스템
- "CodeRuins" 세계관 (1000년 전 멈춘 세계를 복원하는 스토리)

✅ **레벨 에디터**
- 커스텀 맵 제작 기능
- 관리자 모드로 새 스테이지 생성 가능

---

## 2. 아키텍처 구조

### 2.1 아키텍처 패턴: **MVVM (Model-View-ViewModel)**

프로젝트는 SwiftUI의 권장 패턴인 **MVVM 구조**를 따릅니다.

```
┌─────────────────────────────────────────────────────────┐
│                  Presentation Layer                      │
│         (SwiftUI Views, BlockEditorView)                │
└──────────────────┬──────────────────────────────────────┘
                   │ Data Binding (@Published)
┌──────────────────┴──────────────────────────────────────┐
│                  ViewModel Layer                         │
│    (WorldModel, BlockState, CommandExecutor)            │
└──────────────────┬──────────────────────────────────────┘
                   │ Business Logic
┌──────────────────┴──────────────────────────────────────┐
│                  Business Logic Layer                    │
│         (Interpreter, ChapterSystem)                     │
└──────────────────┬──────────────────────────────────────┘
                   │ Rendering
┌──────────────────┴──────────────────────────────────────┐
│                  Rendering Layer                         │
│              (SceneManager, SceneKit)                    │
└─────────────────────────────────────────────────────────┘
```

### 2.2 레이어별 역할

#### **Model Layer** (Models/)
- 비즈니스 로직과 데이터 구조
- `WorldModel.swift`: 게임 월드 상태 (캐릭터 위치, 타일, 보석, 스위치)
- `ChapterSystem.swift`: 챕터/에피소드 구조
- `LessonSystem.swift`: 학습 레슨 데이터
- **특징**: `@Published` + `ObservableObject`로 반응형 데이터

#### **View Layer** (Views/)
- SwiftUI 선언형 UI
- `MainView.swift`: 최상위 네비게이션
- `CodingWorldGameView.swift`: 게임 플레이 화면 (코드 에디터 + 3D 씬)
- `BlockEditorView.swift`: 블록 프로그래밍 인터페이스

#### **ViewModel Layer**
- SwiftUI에서 Model이 ViewModel 역할 수행
- `CommandExecutor`: 명령 실행 로직
- `SceneManager`: 3D 씬 관리

### 2.3 컴포넌트 관계도

```
┌──────────────┐
│SwiftUI Views │
│ (UI Layer)   │
└──────┬───────┘
       │ uses
       ▼
┌──────────────┐        ┌─────────────┐
│ WorldModel   │◄───────│SceneManager │
│ (State)      │observes│ (3D Render) │
└──────┬───────┘        └─────────────┘
       │
       │ modifies
       ▼
┌──────────────┐        ┌─────────────┐
│CommandExe-   │◄───────│Interpreter  │
│cutor         │uses    │ (AST)       │
└──────────────┘        └─────────────┘
```

---

## 3. 핵심 기능

### 3.1 블록 프로그래밍 시스템

**지원하는 블록 종류**:

| 카테고리 | 블록 | 설명 |
|---------|------|------|
| **동작** | `moveForward()` | 앞으로 이동 |
| | `turnLeft()` | 왼쪽 회전 |
| | `turnRight()` | 오른쪽 회전 |
| | `jump()` | 2칸 점프 |
| **상호작용** | `collectGem()` | 보석 수집 |
| | `toggleSwitch()` | 스위치 토글 |
| **제어 흐름** | `repeat(n) { }` | n번 반복 |
| | `while(조건) { }` | 조건 반복 |
| | `if(조건) { }` | 조건문 |
| | `ifElse { }` | 조건-아니면 |
| | `break` | 반복 중단 |
| **함수** | `defineFunction` | 함수 정의 |
| | `callFunction` | 함수 호출 |
| **변수** | `setVariable` | 변수 설정 |
| | `changeVariable` | 변수 변경 |
| **출력** | `say("메시지")` | 말풍선 표시 |
| | `wait(초)` | 대기 |

### 3.2 3D 월드 시스템

**타일 시스템** (2단계 레이어):
1. **GroundType** (바닥): grass, dirt, stone, path, water, cobblestone, brickPath, woodPath
2. **ObjectType** (오브젝트): rock, tree, gem, switch, stairs 등

**PBR 텍스처 지원**:
- Stone (stone-color.png, stone-normal.png, stone-roughness.png)
- Wood (wood-*)
- Leather (leather-*)
- Metal (metal-color, metal-metalness, metal-normal, metal-roughness)

### 3.3 챕터/에피소드 시스템

**학습 구조**:
```
Chapter (챕터)
  └── Episode (에피소드)
        └── Level (레벨/퍼즐)
```

**현재 챕터**:
- 프롤로그: "깨어남" (8개 에피소드)
- 챕터 1: "태초의 정원" (순차 실행)
- 챕터 2: "루프의 탑" (반복문)
- 챕터 3: "갈림길의 숲" (조건문)
- 챕터 4: "기억의 도서관" (변수)
- 챕터 5: "기능의 공장" (함수)
- 챕터 6: "버그의 늪" (디버깅)
- 챕터 7: "알고리즘 성채" (알고리즘)
- 에필로그: "세계의 심장"

---

## 4. 파일 구조

### 4.1 디렉토리 구조

```
📁 SwiftCodingWorld/
├── 📁 SwiftCodingWorld/              # 메인 소스 코드
│   ├── 📁 App/                       # 앱 진입점
│   │   └── SwiftCodingWorldApp.swift
│   ├── 📁 Admin/                     # 관리자/에디터 도구
│   │   ├── AdminMapSelector.swift
│   │   ├── WorldEditor.swift
│   │   └── MapTemplate.swift
│   ├── 📁 BlockProgramming/         # 블록 프로그래밍 시스템 ⭐
│   │   ├── BlockModels.swift        # 블록 데이터 모델
│   │   ├── BlockState.swift         # 블록 상태 관리
│   │   ├── BlockViews.swift         # 블록 UI 컴포넌트
│   │   ├── BlockEditorView.swift   # 블록 에디터 메인
│   │   ├── CustomBlockViews.swift  # 커스텀 블록 UI
│   │   ├── Interpreter.swift        # 블록 해석/실행 엔진
│   │   └── CommandExecutor.swift    # 명령 실행기
│   ├── 📁 Models/                   # 데이터 모델 계층 ⭐
│   │   ├── WorldModel.swift         # 월드 상태 모델
│   │   ├── ChapterSystem.swift      # 챕터 시스템
│   │   ├── LessonSystem.swift       # 레슨 시스템
│   │   ├── StorySystem.swift        # 스토리 시스템
│   │   ├── SkillSystem.swift        # 스킬 시스템
│   │   ├── ResourceSystem.swift     # 리소스 시스템
│   │   ├── ProjectModel.swift       # 프로젝트 모델
│   │   └── CustomLevelModel.swift   # 커스텀 레벨
│   ├── 📁 Scene/                    # 3D 렌더링 ⭐
│   │   └── SceneManager.swift       # SceneKit 장면 관리
│   ├── 📁 Textures/                 # 3D 텍스처 리소스
│   │   ├── stone-*.png
│   │   ├── wood-*.png
│   │   ├── leather-*.png
│   │   └── metal-*.png
│   └── 📁 Views/                    # UI 화면 ⭐
│       ├── MainView.swift           # 메인 뷰
│       ├── ContentView.swift        # 게임 플레이
│       ├── ProjectsHomeView.swift
│       ├── ChapterViews.swift
│       ├── LessonViews.swift
│       ├── StageSelectionView.swift
│       ├── StoryViews.swift
│       └── CodingWorldGameView.swift
├── 📁 SwiftCodingWorld.xcodeproj/
├── 📄 PROJECT_ARCHITECTURE_ANALYSIS.md  # 기존 분석 문서
├── 📄 COMPONENT_ANALYSIS.md
├── 📄 DEPENDENCIES_ANALYSIS.md
├── 📄 BUSINESS_LOGIC_ANALYSIS.md
└── 📄 todo.md
```

### 4.2 주요 파일별 역할

| 파일 | 라인 수 | 주요 역할 |
|------|--------|-----------|
| `SceneManager.swift` | ~2000+ | 3D 씬 렌더링 (타일, 캐릭터, 오브젝트) |
| `WorldModel.swift` | ~509 | 게임 월드 상태 관리 |
| `ChapterSystem.swift` | ~1346 | 챕터/에피소드 시스템 |
| `MainView.swift` | ~1314 | 메인 UI 컨테이너 |
| `BlockEditorView.swift` | ~800+ | 블록 프로그래밍 UI |
| `CommandExecutor.swift` | ~500+ | 명령 실행 로직 |

---

## 5. 주요 컴포넌트 분석

### 5.1 WorldModel (게임 상태)

**핵심 프로퍼티**:

```swift
class WorldModel: ObservableObject {
    // 캐릭터 상태
    @Published var characterX: Int
    @Published var characterZ: Int
    @Published var characterDirection: Direction

    // 게임 오브젝트
    @Published var gems: [GemState]
    @Published var switches: [SwitchState]

    // 점수/진행
    @Published var gemsCollected: Int
    @Published var switchesActivated: Int

    // 실행 상태
    @Published var isRunning: Bool
    @Published var isComplete: Bool
    @Published var hasError: Bool
    @Published var errorMessage: String

    // 블록 프로그래밍 기능
    @Published var variables: [String: Int]
    @Published var speechBubble: String?
    var userFunctions: [String: [Any]]

    // 월드 데이터
    let width: Int
    let depth: Int
    let tiles: [[TileType]]
    let heights: [[Int]]
}
```

**주요 메서드**:
- `init(level: LevelDefinition)`: 레벨 정의로부터 월드 생성
- `reset()`: 초기 상태로 리셋
- `canMoveTo(x:z:)`: 이동 가능 여부 검사
- `nextPosition()`: 현재 방향 기준 다음 위치 계산

### 5.2 SceneManager (3D 렌더링)

**역할**:
- SCNScene 생성 및 관리
- 타일, 캐릭터, 오브젝트 3D 노드 생성
- PBR 텍스처 로딩 및 적용
- 카메라, 조명 설정
- 애니메이션 실행

**장면 구성**:
```swift
setupScene() {
    setupSkyGradient()      // 배경 하늘
    setupCamera()           // Orthographic 카메라
    setupLighting()         // 조명 (태양광, 앰비언트, 필 라이트)
    setupWater()            // 물 타일 (쉐이더 기반 파도 애니메이션)
    setupTiles()            // 바닥 타일
    setupGems()             // 보석 오브젝트
    setupSwitches()         // 스위치
    setupCharacter()        // 플레이어 캐릭터
    setupFloatingIslands()  // 장식
    setupTrees()            // 나무
    setupGrassBlades()      // 풀
    setupRocks()            // 바위
    setupFlowers()          // 꽃
    setupMushrooms()        // 버섯
    setupCrystals()         // 크리스탈
    setupWaterPlants()      // 수생 식물
    setupAncientRunes()     // 고대 문자
    setupParticles()        // 파티클 효과
}
```

### 5.3 CommandExecutor (명령 실행)

**실행 흐름**:
```swift
func execute(code: String) {
    // 1. 코드 파싱
    let blocks = parseCode(code)

    // 2. Interpreter로 블록 실행
    interpreter.run(blocks: blocks)

    // 3. 각 명령 실행
    for command in commands {
        executeCommand(command)
        updateWorldState()
        animateScene()
    }
}
```

**지원하는 명령**:
- `moveForward()`: 앞으로 이동 (1칸)
- `turnLeft()`, `turnRight()`: 회전
- `collectGem()`: 현재 위치 보석 수집
- `toggleSwitch()`: 현재 위치 스위치 토글
- `jump()`: 2칸 점프

### 5.4 ChapterSystem (학습 구조)

**데이터 구조**:

```swift
struct Chapter {
    let id: String
    let number: Int
    let type: ChapterType  // prologue, story, epilogue, bonus
    let title: String
    let subtitle: String
    let description: String
    let icon: String
    let color: String
    var episodes: [Episode]
}

struct Episode {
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
    let width, depth: Int
    let tiles: [[Int]]
    let heights: [[Int]]
    let startX, startZ: Int
    let startDirection: Direction
    let gems: [(Int, Int)]
    let switches: [(Int, Int)]

    // 개발자 모드
    let showcaseMode: ShowcaseMode
    let groundTypes: [[GroundType]]?
}
```

**ChapterManager**:
- 싱글톤 패턴으로 전역 진행 상황 관리
- UserDefaults로 완료 에피소드 저장
- 자동 언락 시스템

---

## 6. 데이터 흐름

### 6.1 사용자 액션 → 상태 변경 흐름

```
1. User Action (버튼 클릭: "실행")
   ↓
2. CodingWorldGameView.runCode()
   ↓
3. CommandExecutor.execute(code: String)
   ↓
4. Interpreter.run(blocks: [Block])
   ↓
5. CommandExecutor.executeCommand(_ command: Command)
   ↓
6. WorldModel 프로퍼티 변경 (@Published)
   ↓
7. SceneManager가 변화 감지 → updateScene()
   ↓
8. SwiftUI 자동 View 업데이트 (Data Binding)
   ↓
9. 사용자에게 3D 애니메이션 표시
```

### 6.2 상태 관리 패턴

**ObservableObject + @Published**:
```swift
class WorldModel: ObservableObject {
    @Published var characterX: Int {
        didSet {
            // SceneManager가 자동 감지하여 3D 노드 이동
        }
    }
}

// View에서 사용
struct CodingWorldGameView: View {
    @StateObject private var world = WorldModel(level: episode.toLevelDefinition())

    var body: some View {
        Text("Gems: \(world.gemsCollected)/\(world.totalGems)")
        // gemsCollected 변경 시 자동 리렌더링
    }
}
```

---

## 7. 기술 스택

### 7.1 주요 프레임워크

| 프레임워크 | 버전 | 용도 | 주요 타입 |
|-----------|------|------|----------|
| **SwiftUI** | - | UI 프레임워크 | `View`, `@State`, `@Published`, `ObservableObject` |
| **SceneKit** | - | 3D 렌더링 | `SCNScene`, `SCNNode`, `SCNCamera`, `SCNLight` |
| **Foundation** | - | 기본 유틸리티 | `UUID`, `Codable`, `Array`, `Dictionary` |
| **AppKit** | - | macOS 네이티브 | `NSColor`, `NSImage` |

### 7.2 외부 의존성

**현재 외부 라이브러리 없음** (순수 Swift/SwiftUI/SceneKit)

**장점**:
- 의존성 관리 불필요
- 빌드 속도 빠름
- 앱 크기 작음

**단점**:
- 일부 기능을 직접 구현 (예: 코드 에디터, 파싱)

### 7.3 빌드 설정

| 항목 | 값 |
|------|-----|
| Swift Version | 5.0 |
| Deployment Target | macOS 14.0 |
| Code Sign Style | Automatic |
| Bundle ID | com.devplace.SwiftCodingWorld |

---

## 8. 개선 가능 영역

### 8.1 아키텍처 개선

#### ⚠️ **SceneManager 파일 크기**
**문제점**:
- SceneManager.swift가 2000+ 라인으로 매우 큼
- 단일 책임 원칙 위반

**해결 방안**:
```
SceneManager.swift (현재)
  → 분리 →
    - SceneManager.swift (100 lines): 코디네이터
    - TileRenderer.swift: 타일 렌더링
    - CharacterRenderer.swift: 캐릭터 렌더링
    - ObjectRenderer.swift: 오브젝트 렌더링
    - LightingSetup.swift: 조명 설정
    - CameraSetup.swift: 카메라 설정
    - TextureManager.swift: PBR 텍스처 관리
```

#### ⚠️ **타입 시스템 통일**
**문제점**:
- 레거시 `TileType` enum과 새로운 `Tile(ground, object)` 시스템 혼재

**해결 방안**:
1. 모든 LevelDefinition을 새 타입으로 마이그레이션
2. `TileType` 완전히 제거
3. `Tile.from(legacy:)` 메서드 제거

### 8.2 성능 최적화

#### ⚠️ **동기 실행 → 비동기 실행**
**문제점**:
- 현재 블록 실행이 동기적 → UI 블록 가능성

**해결 방안**:
```swift
// 현재
func execute(code: String) {
    for command in commands {
        executeCommand(command)  // 동기
    }
}

// 개선
func execute(code: String) async {
    for command in commands {
        await executeCommand(command)  // 비동기
        try await Task.sleep(nanoseconds: 300_000_000)  // 애니메이션 딜레이
    }
}
```

#### ⚠️ **3D 렌더링 최적화**
**제안**:
1. 텍스처 압축 (PNG → 압축 포맷)
2. LOD (Level of Detail) 시스템
3. 오브젝트 풀링 (재사용)

### 8.3 코드 품질

#### ⚠️ **에러 처리 개선**
**현재**:
```swift
@Published var hasError: Bool = false
@Published var errorMessage: String = ""
```

**개선**:
```swift
enum GameError: Error, LocalizedError {
    case cannotMove(reason: String)
    case noGemAtPosition
    case noSwitchAtPosition
    case invalidCommand

    var errorDescription: String? {
        switch self {
        case .cannotMove(let reason): return "이동할 수 없습니다: \(reason)"
        case .noGemAtPosition: return "여기에 보석이 없습니다"
        // ...
        }
    }
}
```

#### ⚠️ **Unit Test 추가**
**현재 상태**: 테스트 없음

**추천 테스트 영역**:
```swift
// WorldModelTests.swift
func testCanMoveTo_ValidPosition_ReturnsTrue() {
    let world = WorldModel()
    XCTAssertTrue(world.canMoveTo(x: 1, z: 1))
}

// InterpreterTests.swift
func testRun_MoveForwardBlock_UpdatesPosition() {
    let interpreter = Interpreter()
    interpreter.run(blocks: [.moveForward])
    XCTAssertEqual(world.characterZ, 2)
}

// CommandExecutorTests.swift
func testExecute_CollectGem_IncrementsCount() {
    executor.execute(code: "collectGem()")
    XCTAssertEqual(world.gemsCollected, 1)
}
```

### 8.4 문서화

**현재 문서**:
- ✅ PROJECT_ARCHITECTURE_ANALYSIS.md
- ✅ COMPONENT_ANALYSIS.md
- ✅ DEPENDENCIES_ANALYSIS.md
- ✅ BUSINESS_LOGIC_ANALYSIS.md
- ✅ todo.md

**누락된 문서**:
- ⚠️ README.md (프로젝트 소개, 빌드 방법)
- ⚠️ CONTRIBUTING.md (기여 가이드)
- ⚠️ API 문서 (DocC)

**README.md 예시**:
```markdown
# SwiftCodingWorld

교육용 비주얼 프로그래밍 게임

## 빌드 방법
1. Xcode 15.0 이상 필요
2. 프로젝트 열기: `open SwiftCodingWorld.xcodeproj`
3. ⌘ + R로 실행

## 스크린샷
[...]

## 라이선스
[...]
```

---

## 9. 결론

### 9.1 강점 요약

1. ✅ **명확한 MVVM 아키텍처**
   - SwiftUI 권장 패턴 준수
   - 관심사 분리가 잘 되어 있음

2. ✅ **모듈화된 시스템**
   - BlockProgramming, Scene, Models가 독립적
   - 새로운 블록 종류 추가 용이

3. ✅ **확장 가능한 레벨 시스템**
   - `LevelDefinition` 구조로 쉽게 레벨 추가
   - JSON/Codable 지원으로 외부 파일에서 로드 가능

4. ✅ **고품질 3D 렌더링**
   - PBR 텍스처로 사실적인 그래픽
   - SceneKit 활용으로 성능 최적화

5. ✅ **타입 안전성**
   - Swift의 강타입 시스템 활용
   - Enum으로 명확한 상태 정의

### 9.2 개선 우선순위

**높음 (즉시)**:
1. 🔧 SceneManager 리팩토링 (파일 분리)
2. 🔧 타입 시스템 통일 (TileType 제거)
3. 🔧 비동기 실행 (async/await)

**중간 (다음 버전)**:
4. ✅ Unit Test 추가
5. ✅ 에러 처리 개선
6. 📝 README.md 작성

**낮음 (장기)**:
7. 📝 API 문서 (DocC)
8. 🎨 UI/UX 개선
9. 🌍 다국어 지원

### 9.3 프로젝트 성숙도 평가

| 항목 | 평가 | 점수 |
|------|------|------|
| 아키텍처 설계 | 명확한 MVVM 패턴 | ⭐⭐⭐⭐☆ |
| 코드 품질 | 일관된 스타일, 타입 안전 | ⭐⭐⭐⭐☆ |
| 확장성 | 모듈화 잘 되어 있음 | ⭐⭐⭐⭐⭐ |
| 성능 | 3D 렌더링 최적화 필요 | ⭐⭐⭐☆☆ |
| 테스트 | 테스트 없음 | ⭐☆☆☆☆ |
| 문서화 | 부분적 | ⭐⭐⭐☆☆ |

**종합 평가**: ⭐⭐⭐⭐☆ (4/5)

**평가 총평**:
- 교육용 프로토타입으로 매우 잘 설계됨
- 프로덕션 배포 전 리팩토링 및 테스트 필요
- 핵심 기능은 완성도 높음

### 9.4 추천 다음 단계

**단기 (1-2주)**:
1. SceneManager 리팩토링
2. 비동기 실행 구현
3. 기본 Unit Test 추가

**중기 (1-2개월)**:
4. 추가 챕터 개발
5. 레벨 에디터 개선
6. 사용자 테스트 및 피드백 수집

**장기 (3개월+)**:
7. App Store 배포 준비
8. 튜토리얼 개선
9. 커뮤니티 레벨 공유 기능

---

## 부록

### A. 주요 파일 위치 참조

| 기능 | 파일 경로 |
|------|----------|
| 앱 진입점 | `SwiftCodingWorld/App/SwiftCodingWorldApp.swift` |
| 메인 UI | `SwiftCodingWorld/Views/MainView.swift` |
| 게임 뷰 | `SwiftCodingWorld/Views/CodingWorldGameView.swift` |
| 월드 모델 | `SwiftCodingWorld/Models/WorldModel.swift` |
| 3D 렌더링 | `SwiftCodingWorld/Scene/SceneManager.swift` |
| 블록 에디터 | `SwiftCodingWorld/BlockProgramming/BlockEditorView.swift` |
| 명령 실행 | `SwiftCodingWorld/BlockProgramming/CommandExecutor.swift` |
| 챕터 시스템 | `SwiftCodingWorld/Models/ChapterSystem.swift` |

### B. 주요 타입 참조

| 타입 | 정의 위치 | 설명 |
|------|----------|------|
| `WorldModel` | WorldModel.swift | 게임 월드 상태 |
| `Episode` | ChapterSystem.swift | 에피소드 정의 |
| `LevelDefinition` | WorldModel.swift | 레벨 구조 |
| `BlockKind` | BlockModels.swift | 블록 종류 |
| `GroundType` | WorldModel.swift | 바닥 타입 |
| `ObjectType` | WorldModel.swift | 오브젝트 타입 |
| `Direction` | WorldModel.swift | 방향 (북동남서) |

### C. Git 상태

**현재 브랜치**: `main`

**변경된 파일**:
```
M SwiftCodingWorld.xcodeproj/project.pbxproj
M SwiftCodingWorld/Models/ChapterSystem.swift
M SwiftCodingWorld/Models/WorldModel.swift
M SwiftCodingWorld/Scene/SceneManager.swift
M todo.md
```

**최근 커밋**:
```
e1042fb fix: 말풍선 텍스트 렌더링 개선
6ac35cb feat: 다양한 바닥 타입 추가 및 쇼케이스 에피소드
a18e174 feat: 커스텀 블록 UI 개선 및 블록 시스템 업데이트
```

---

**문서 버전**: 1.0
**마지막 업데이트**: 2026-02-15

*이 문서는 프로젝트 변경에 따라 주기적으로 업데이트가 필요합니다.*
