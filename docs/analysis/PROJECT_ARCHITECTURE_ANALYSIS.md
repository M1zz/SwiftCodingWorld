# SwiftCodingWorld 프로젝트 구조 분석 리포트

**분석일**: 2026-02-15
**분석자**: 타이슨 (시니어 개발자)
**프로젝트 경로**: `/Users/leeo/Documents/code/SwiftCodingWorld`

---

## 1. 프로젝트 개요

### 1.1 프로젝트 정보
- **이름**: SwiftCodingWorld (코딩 월드)
- **플랫폼**: macOS
- **언어**: Swift 5.0
- **프레임워크**: SwiftUI, SceneKit
- **최소 배포 타겟**: macOS 14.0
- **번들 ID**: `com.devplace.SwiftCodingWorld`
- **프로젝트 타입**: macOS 데스크톱 애플리케이션

### 1.2 프로젝트 목적
교육용 비주얼 프로그래밍 게임으로, 사용자가 블록 기반 프로그래밍을 통해 3D 세계에서 캐릭터를 조작하고 퍼즐을 해결하는 인터랙티브 학습 도구입니다.

**주요 기능**:
- 블록 기반 프로그래밍 인터페이스
- 3D 월드 시각화 (SceneKit)
- 레벨/챕터/에피소드 시스템
- 실시간 코드 실행 및 애니메이션

---

## 2. 프로젝트 디렉토리 구조

### 2.1 전체 구조도

```
📁 SwiftCodingWorld/
├── 📁 SwiftCodingWorld/              # 메인 소스 코드
│   ├── 📁 App/                       # 앱 진입점
│   │   └── SwiftCodingWorldApp.swift
│   ├── 📁 Admin/                     # 관리자/에디터 도구
│   │   ├── AdminMapSelector.swift   # 맵 선택 인터페이스
│   │   ├── WorldEditor.swift        # 월드 에디터
│   │   └── MapTemplate.swift        # 맵 템플릿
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
│   │   ├── stone-*.png              # PBR 텍스처 (stone)
│   │   ├── wood-*.png               # PBR 텍스처 (wood)
│   │   ├── leather-*.png            # PBR 텍스처 (leather)
│   │   └── metal-*.png              # PBR 텍스처 (metal)
│   └── 📁 Views/                    # UI 화면 ⭐
│       ├── MainView.swift           # 메인 뷰
│       ├── ContentView.swift        # 게임 플레이 메인
│       ├── ProjectsHomeView.swift   # 프로젝트 홈
│       ├── ChapterViews.swift       # 챕터 UI
│       ├── LessonViews.swift        # 레슨 UI
│       ├── StageSelectionView.swift # 스테이지 선택
│       ├── StoryViews.swift         # 스토리 UI
│       └── CodingWorldGameView.swift # 게임 뷰
├── 📁 SwiftCodingWorld.xcodeproj/   # Xcode 프로젝트
├── 📄 WORLDBUILDING.md              # 세계관 설정 문서
├── 📄 UI_IMPROVEMENTS.md            # UI 개선 계획
└── 📄 todo.md                       # 작업 목록
```

---

## 3. 아키텍처 패턴 분석

### 3.1 아키텍처 패턴: **MVVM (Model-View-ViewModel)**

프로젝트는 SwiftUI의 권장 패턴인 MVVM 구조를 따르고 있습니다.

#### 3.1.1 Model Layer (Models/)
**역할**: 비즈니스 로직과 데이터 구조
- `WorldModel.swift`: 게임 월드의 상태 관리 (캐릭터 위치, 타일, 보석, 스위치 등)
- `ChapterSystem.swift`: 챕터/에피소드 구조
- `LessonSystem.swift`: 학습 레슨 데이터
- `StorySystem.swift`: 스토리 진행
- `ResourceSystem.swift`: 게임 리소스 관리
- `SkillSystem.swift`: 스킬 시스템

**특징**:
- `@Published` 프로퍼티 래퍼를 통한 반응형 데이터
- `ObservableObject` 프로토콜 준수
- 상태 변화를 자동으로 View에 전달

#### 3.1.2 View Layer (Views/)
**역할**: UI 렌더링 및 사용자 인터랙션
- SwiftUI 선언형 UI
- 컴포넌트 기반 구조
- 뷰 계층 구조:
  - `MainView`: 최상위 네비게이션
  - `ContentView`: 게임 플레이 화면 (Split View: 코드 에디터 + 3D 씬)
  - `ProjectsHomeView`: 프로젝트 선택 화면
  - 기타 UI 컴포넌트들

#### 3.1.3 ViewModel Layer
**특징**: SwiftUI에서 ViewModel은 주로 `@StateObject`, `@ObservedObject`로 관리되는 Model 자체가 ViewModel 역할을 수행합니다.

- `WorldModel`: 게임 상태 (ViewModel)
- `CommandExecutor`: 명령 실행 로직 (ViewModel)
- `SceneManager`: 3D 씬 관리 (ViewModel)
- `BlockState`: 블록 에디터 상태 (ViewModel)

---

### 3.2 주요 컴포넌트 상호작용

```
┌─────────────────────────────────────────────────────────────┐
│                       SwiftUI View Layer                     │
├─────────────────────────────────────────────────────────────┤
│  ContentView                                                 │
│    ├─ leftPanel (Code Editor + Instructions)               │
│    └─ rightPanel (3D SceneView)                            │
└────────────┬──────────────────────────────┬─────────────────┘
             │                              │
             ▼                              ▼
    ┌────────────────┐           ┌─────────────────┐
    │  WorldModel    │◄──────────│ SceneManager    │
    │  (@Published)  │           │  (3D Rendering) │
    └────────┬───────┘           └─────────────────┘
             │
             ▼
    ┌────────────────┐
    │CommandExecutor │
    │  (Interpreter) │
    └────────────────┘
```

**데이터 흐름**:
1. 사용자가 `BlockEditorView`에서 블록 조합
2. "실행" 버튼 클릭 → `CommandExecutor.execute(code:)`
3. `Interpreter`가 블록을 해석하여 명령 실행
4. `WorldModel` 상태 변경 (`@Published` 프로퍼티)
5. `SceneManager`가 상태 변화를 감지하여 3D 씬 업데이트
6. SwiftUI가 자동으로 View 리렌더링

---

## 4. 주요 시스템 상세 분석

### 4.1 BlockProgramming System (핵심 시스템)

#### 구성 요소
| 파일 | 역할 |
|------|------|
| `BlockModels.swift` | 블록 데이터 구조 정의 (BlockKind, BlockParameter 등) |
| `BlockState.swift` | 블록 에디터 상태 관리 (@Published) |
| `BlockViews.swift` | 블록 UI 컴포넌트 렌더링 |
| `CustomBlockViews.swift` | 특수 블록 (반복문, 조건문) UI |
| `BlockEditorView.swift` | 메인 에디터 인터페이스 |
| `Interpreter.swift` | 블록 해석 엔진 (AST 실행) |
| `CommandExecutor.swift` | 실제 게임 명령 실행 |

#### 블록 종류 (BlockKind enum)
```swift
// 기본 동작
- moveForward, turnLeft, turnRight, jump

// 상호작용
- collectGem, toggleSwitch

// 제어 흐름
- repeatTimes, repeatWhile, ifThen, ifElse, breakLoop

// 함수
- defineFunction, callFunction

// 변수
- setVariable, changeVariable

// 출력
- say, wait, printMessage
```

#### 실행 흐름
```
[BlockEditorView]
    → [User Blocks Array]
    → [Interpreter.run(blocks:)]
    → [CommandExecutor.execute()]
    → [WorldModel state change]
    → [SceneManager update]
    → [3D Animation]
```

---

### 4.2 World Model (게임 상태)

#### 주요 타입 정의

**TileType (레거시)**:
```swift
enum TileType: Int {
    case empty, ground, groundWithGem,
         groundWithSwitch, wall, stair
}
```

**New Type System (분리된 레이어)**:
```swift
// 바닥 타입
enum GroundType: String {
    case grass, dirt, stone, path, water
    case cobblestone, brickPath, woodPath
    case metalTile, leatherTile, stonePBR, woodPBR
}

// 오브젝트 타입
enum ObjectType: String {
    case none, rock, tree, grassTuft, flower
    case gem, switchObj
    case stairNorth, stairEast, stairSouth, stairWest
}

// 타일 = 바닥 + 오브젝트
struct Tile {
    var ground: GroundType
    var object: ObjectType
}
```

#### WorldModel 클래스 구조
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

---

### 4.3 SceneKit 3D Rendering

#### SceneManager 역할
- `SCNScene` 생성 및 관리
- 타일, 캐릭터, 오브젝트 3D 노드 생성
- PBR 텍스처 로딩 및 적용
- 카메라, 조명 설정
- 애니메이션 실행

#### PBR 텍스처 시스템
```swift
struct PBRTextureSet {
    var color: NSImage?      // Base Color
    var normal: NSImage?     // Normal Map
    var roughness: NSImage?  // Roughness Map
    var metalness: NSImage?  // Metalness Map
    var ao: NSImage?         // Ambient Occlusion
}
```

**지원 텍스처 세트**:
- Stone (stone-color.png, stone-normal.png, stone-roughness.png)
- Wood (wood-*)
- Leather (leather-*)
- Metal (metal-color, metal-metalness, metal-normal, metal-roughness)

#### 3D 장면 구성
```swift
setupScene() {
    setupSkyGradient()      // 배경 하늘
    setupCamera()           // Orthographic 카메라
    setupLighting()         // 조명
    setupWater()            // 물 타일
    setupTiles()            // 바닥 타일
    setupGems()             // 보석 오브젝트
    setupSwitches()         // 스위치
    setupCharacter()        // 플레이어 캐릭터
    setupFloatingIslands()  // 장식 (떠있는 섬)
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

---

### 4.4 Chapter/Lesson System (학습 구조)

#### 계층 구조
```
Chapter (챕터)
  └── Episode (에피소드)
        └── Level (레벨/퍼즐)
```

**ChapterSystem.swift** 예시:
```swift
struct Chapter {
    let id: String
    let title: String
    let description: String
    let episodes: [Episode]
}

struct Episode {
    let id: String
    let title: String
    let levels: [LevelDefinition]
    let allowedBlocks: [BlockKind]  // 사용 가능한 블록 제한
}
```

**LevelDefinition**:
```swift
struct LevelDefinition {
    let title: String
    let subtitle: String
    let goal: String
    let description: String
    let width: Int
    let depth: Int
    let tiles: [[TileType]]
    let heights: [[Int]]
    let startX, startZ: Int
    let startDirection: Direction
    let gems: [(Int, Int)]
    let switches: [(Int, Int)]
    let hints: [String]
}
```

---

## 5. UI/UX 구조

### 5.1 ContentView 레이아웃

```
┌─────────────────────────────────────────────────────────────┐
│                      HSplitView                              │
├───────────────────────────┬─────────────────────────────────┤
│   Left Panel (400-500px)  │   Right Panel (500px+)         │
│                           │                                 │
│  ┌─────────────────────┐ │  ┌──────────────────────────┐  │
│  │ Header (Nav)        │ │  │   3D SceneView           │  │
│  │  - Level selector   │ │  │   (SceneKit)             │  │
│  ├─────────────────────┤ │  │                          │  │
│  │ Instructions        │ │  │   [Score Overlay]        │  │
│  │  - Goal             │ │  │                          │  │
│  │  - Description      │ │  │                          │  │
│  │  - Hints            │ │  │                          │  │
│  ├─────────────────────┤ │  │                          │  │
│  │ Code Editor         │ │  │                          │  │
│  │  (TextEditor)       │ │  └──────────────────────────┘  │
│  │  - Monospace        │ │  ┌──────────────────────────┐  │
│  │  - Swift syntax     │ │  │ Controls (Bottom)        │  │
│  └─────────────────────┘ │  │  [▶ Run] [↻ Reset] [?]  │  │
│  ┌─────────────────────┐ │  └──────────────────────────┘  │
│  │ Command Bar         │ │                                 │
│  │  [collectGem()]     │ │                                 │
│  │  [moveForward()]    │ │                                 │
│  │  [toggleSwitch()]   │ │                                 │
│  │  [turnLeft()]       │ │                                 │
│  └─────────────────────┘ │                                 │
└───────────────────────────┴─────────────────────────────────┘
```

### 5.2 뷰 계층 구조

```
MainView (Root)
  └── ContentView
        ├── leftPanel
        │     ├── headerView (Level navigation)
        │     ├── instructionsView (Goal, Description, Hints)
        │     ├── codeEditorView (TextEditor)
        │     └── commandBar (Quick insert buttons)
        └── rightPanel
              ├── SceneView (3D World)
              ├── scoreOverlay (Gems/Switches count)
              ├── completionOverlay (Success screen)
              └── controls (Run, Reset, Hint buttons)
```

---

## 6. 코드 스타일 및 컨벤션

### 6.1 명명 규칙

**Swift Naming Conventions** 준수:
- **Type**: PascalCase (`WorldModel`, `BlockKind`)
- **Function/Variable**: camelCase (`moveForward()`, `characterX`)
- **Enum Cases**: camelCase (`.moveForward`, `.collectGem`)
- **Constants**: camelCase (`tileSize`, `waterLevel`)

### 6.2 파일 구성 패턴

모든 Swift 파일에서 공통적인 구조:
```swift
import SwiftUI / Foundation / SceneKit

// MARK: - Section 1
// ...

// MARK: - Section 2
// ...
```

`// MARK:` 주석을 활용한 섹션 분리:
- `// MARK: - Main Content View`
- `// MARK: - Left Panel`
- `// MARK: - Actions`

### 6.3 SwiftUI 패턴

**Computed Properties for Views**:
```swift
var body: some View { ... }
var leftPanel: some View { ... }
var rightPanel: some View { ... }
```

**State Management**:
```swift
@StateObject private var world = WorldModel()
@State private var code: String = "moveForward()\n"
@Published var characterX: Int
```

---

## 7. 기술 스택 상세

### 7.1 주요 프레임워크

| 프레임워크 | 용도 | 주요 타입 |
|-----------|------|----------|
| **SwiftUI** | UI 프레임워크 | `View`, `@State`, `@Published`, `ObservableObject` |
| **SceneKit** | 3D 렌더링 | `SCNScene`, `SCNNode`, `SCNCamera`, `SCNLight` |
| **Foundation** | 기본 유틸리티 | `UUID`, `Codable`, `Array`, `Dictionary` |
| **AppKit** | macOS 네이티브 | `NSColor`, `NSImage` (텍스처 로딩) |

### 7.2 SwiftUI 특징 활용

**Declarative UI**:
```swift
VStack {
    Text("Goal:")
    Button("Run Code") { runCode() }
}
.padding()
.background(Color.blue)
```

**Data Binding**:
```swift
@StateObject private var world = WorldModel()
// ...
Text("\(world.gemsCollected)/\(world.totalGems)")
```

**Reactive Programming**:
```swift
.onChange(of: world.isComplete) { _, newValue in
    if newValue { showCompletion = true }
}
```

---

## 8. 데이터 흐름 분석

### 8.1 사용자 액션 → 상태 변경 흐름

```
1. User Action (Button Click: "Run Code")
   ↓
2. ContentView.runCode()
   ↓
3. CommandExecutor.execute(code: String)
   ↓
4. Interpreter.run(blocks: [Block])
   ↓
5. CommandExecutor.executeCommand(_ command: Command)
   ↓
6. WorldModel property change (@Published)
   ↓
7. SceneManager observes change → updateScene()
   ↓
8. SwiftUI auto-updates View (Data Binding)
   ↓
9. User sees animation in SceneView
```

### 8.2 상태 관리 패턴

**ObservableObject Pattern**:
```swift
class WorldModel: ObservableObject {
    @Published var characterX: Int {
        didSet {
            // SceneManager가 자동으로 감지
        }
    }
}

// View에서 사용
@StateObject private var world = WorldModel()
```

**Command Pattern** (CommandExecutor):
```swift
func execute(code: String) {
    let commands = parseCode(code)
    for command in commands {
        executeCommand(command)
        updateWorldState()
    }
}
```

---

## 9. 확장성 분석

### 9.1 강점

✅ **모듈화된 구조**
- 각 시스템(Block, Scene, Models)이 독립적
- 새로운 블록 종류 추가 용이 (`BlockKind` enum 확장)
- 새로운 레벨/챕터 추가 간단 (LevelDefinition 배열)

✅ **타입 안전성**
- Swift의 강타입 시스템 활용
- Enum으로 명확한 상태 정의
- Codable 프로토콜로 직렬화 지원

✅ **반응형 UI**
- SwiftUI의 자동 리렌더링
- @Published로 자동 데이터 바인딩

### 9.2 개선 가능 영역

⚠️ **레거시 타입 시스템**
- `TileType`과 새로운 `Tile(ground, object)` 시스템 혼재
- 마이그레이션 필요

⚠️ **SceneManager 파일 크기**
- SceneManager.swift가 43,000+ 토큰으로 매우 큼
- 리팩토링 권장: 렌더링 로직을 별도 파일로 분리

⚠️ **에러 처리**
- 현재 단순 String 기반 에러 메시지
- `Error` 프로토콜 기반 타입화된 에러 시스템 도입 권장

---

## 10. 아키텍처 다이어그램

### 10.1 레이어 아키텍처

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

### 10.2 컴포넌트 관계도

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

## 11. 보안 및 안정성

### 11.1 샌드박싱
- macOS 앱으로 샌드박스 제약 없음 (현재)
- 향후 App Store 배포 시 샌드박싱 고려 필요

### 11.2 메모리 관리
- **ARC (Automatic Reference Counting)** 사용
- SwiftUI의 `@StateObject`, `@ObservedObject`로 자동 메모리 관리
- 강한 참조 순환 가능성: `CommandExecutor ↔ WorldModel`
  - 현재 `setSceneManager()` 메서드로 수동 설정
  - `weak` 참조 사용 권장

### 11.3 크래시 방지
- 옵셔널 체이닝 사용
- `guard` 문으로 유효성 검사

---

## 12. 성능 고려사항

### 12.1 3D 렌더링
- **Orthographic Camera** 사용 → 성능 효율적
- **PBR 텍스처** → GPU 부하 있음 (고품질 그래픽)
- 텍스처 캐싱으로 재사용 최적화

### 12.2 블록 실행
- 동기 실행 → UI 블록 가능성
- 비동기 실행 권장 (Task/async-await)

---

## 13. 테스트 가능성

### 13.1 현재 상태
- 현재 Unit Test / UI Test 파일 없음

### 13.2 테스트 추천 영역
- `Interpreter.run()` 로직 테스트
- `WorldModel.canMoveTo()` 경계 케이스 테스트
- `CommandExecutor` 명령 실행 검증

---

## 14. 문서화

### 14.1 기존 문서
- ✅ `WORLDBUILDING.md`: 세계관/스토리 설정
- ✅ `UI_IMPROVEMENTS.md`: UI 개선 계획
- ✅ `todo.md`: 작업 목록

### 14.2 누락된 문서
- ⚠️ API 문서 (주요 클래스/함수 설명)
- ⚠️ 기여 가이드 (CONTRIBUTING.md)
- ⚠️ 빌드/실행 가이드 (README.md)

---

## 15. 결론 및 권장사항

### 15.1 강점 요약
1. ✅ **명확한 MVVM 아키텍처**: SwiftUI 권장 패턴 준수
2. ✅ **모듈화된 시스템**: BlockProgramming, Scene, Models 독립적
3. ✅ **확장 가능한 레벨 시스템**: 새 레벨 추가 용이
4. ✅ **고품질 3D 렌더링**: PBR 텍스처, SceneKit 활용
5. ✅ **타입 안전성**: Swift의 강타입 시스템 활용

### 15.2 개선 권장사항

**우선순위 높음**:
1. 🔧 **SceneManager 리팩토링**
   - 파일 분리 (TileRenderer.swift, CharacterRenderer.swift 등)
   - 각 렌더링 로직을 별도 클래스로 추출

2. 🔧 **타입 시스템 통일**
   - 레거시 `TileType` 완전히 제거
   - 새로운 `Tile(ground, object)` 시스템으로 마이그레이션

3. 🔧 **에러 처리 개선**
   - `GameError` enum 정의
   - 명확한 에러 타입과 복구 전략

**우선순위 중간**:
4. ✅ **Unit Test 추가**
   - Interpreter, CommandExecutor 핵심 로직 테스트

5. ✅ **비동기 실행**
   - `async/await`로 블록 실행 비동기화
   - UI 프리징 방지

**우선순위 낮음**:
6. 📝 **문서화 강화**
   - README.md 작성
   - API 문서 생성 (DocC)

---

## 16. 프로젝트 성숙도 평가

| 항목 | 평가 | 점수 |
|------|------|------|
| 아키텍처 설계 | 명확한 MVVM 패턴 | ⭐⭐⭐⭐☆ |
| 코드 품질 | 일관된 스타일, 타입 안전 | ⭐⭐⭐⭐☆ |
| 확장성 | 모듈화 잘 되어 있음 | ⭐⭐⭐⭐⭐ |
| 성능 | 3D 렌더링 최적화 필요 | ⭐⭐⭐☆☆ |
| 테스트 | 테스트 없음 | ⭐☆☆☆☆ |
| 문서화 | 부분적 | ⭐⭐☆☆☆ |

**종합 평가**: ⭐⭐⭐⭐☆ (4/5)
- 교육용 프로토타입으로 매우 잘 설계됨
- 프로덕션 배포 전 리팩토링 및 테스트 필요

---

**문서 끝**

*이 문서는 2026-02-15 기준으로 작성되었으며, 프로젝트 변경에 따라 업데이트가 필요할 수 있습니다.*
