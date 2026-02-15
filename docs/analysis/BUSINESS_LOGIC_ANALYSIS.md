# 비즈니스 로직 분석 보고서

**프로젝트**: SwiftCodingWorld
**작성일**: 2026-02-15
**분석자**: 타이슨 (시니어 개발자)

---

## 📋 목차

1. [개요](#개요)
2. [핵심 메서드 분석](#핵심-메서드-분석)
3. [레슨/챕터 시스템](#레슨챕터-시스템)
4. [게임플레이 로직](#게임플레이-로직)
5. [데이터 흐름](#데이터-흐름)
6. [아키텍처 패턴](#아키텍처-패턴)

---

## 개요

SwiftCodingWorld는 **비주얼 블록 프로그래밍을 통한 교육용 게임**으로, 사용자가 블록을 조합하여 캐릭터를 제어하고 퍼즐을 해결합니다.

### 핵심 개념
- **WorldModel**: 게임 세계의 상태 관리 (캐릭터 위치, 보석, 스위치 등)
- **SceneManager**: 3D 씬 렌더링 및 애니메이션
- **CommandExecutor**: 블록/명령어 실행 엔진
- **Interpreter**: 코드 파싱 및 AST 생성
- **LessonSystem**: 교육 단원 시스템
- **ChapterSystem**: 스토리 기반 챕터/에피소드 시스템

---

## 핵심 메서드 분석

### 1. **WorldModel**

#### `init(level: LevelDefinition)`
**목적**: 레벨 정의에서 월드 생성

```swift
init(level: LevelDefinition) {
    self.width = level.width
    self.depth = level.depth
    self.tiles = level.tiles
    self.heights = level.heights

    self.startX = level.startX
    self.startZ = level.startZ
    self.startDirection = level.startDirection

    self.characterX = level.startX
    self.characterZ = level.startZ
    self.characterDirection = level.startDirection

    self.gems = level.gems.map { GemState(x: $0.0, z: $0.1) }
    self.switches = level.switches.map { SwitchState(x: $0.0, z: $0.1) }

    self.totalGems = level.gems.count
    self.totalSwitches = level.switches.count
}
```

**처리 흐름**:
1. 레벨 크기 (width, depth) 설정
2. 타일 배열 및 높이 맵 복사
3. 시작 위치 및 방향 초기화
4. 보석(GemState) 및 스위치(SwitchState) 생성
5. 목표 개수 설정

**특징**:
- 불변 레벨 정의에서 가변 게임 상태 생성
- 타일은 `TileType` enum (레거시) 또는 `Tile` struct (신규)
- `GemState`, `SwitchState`는 `Identifiable`로 SwiftUI 호환

---

#### `reset()`
**목적**: 게임 상태를 초기값으로 리셋

```swift
func reset() {
    characterX = startX
    characterZ = startZ
    characterDirection = startDirection
    gemsCollected = 0
    switchesActivated = 0
    isComplete = false
    hasError = false
    errorMessage = ""

    // 변수/함수 초기화
    variables.removeAll()
    userFunctions.removeAll()
    speechBubble = nil

    for i in gems.indices {
        gems[i].collected = false
    }
    for i in switches.indices {
        switches[i].isOpen = false
    }
}
```

**처리 흐름**:
1. 캐릭터 위치/방향 초기화
2. 수집 카운터 리셋
3. 완료/에러 플래그 클리어
4. 변수 및 사용자 정의 함수 삭제
5. 보석/스위치 상태 리셋

**사용 시점**:
- 코드 실행 시작 전
- 레벨 재시작
- 다른 레벨 로드

---

#### `canMoveTo(x:z:)` / `nextPosition()`
**목적**: 이동 가능 여부 검증

```swift
func canMoveTo(x: Int, z: Int) -> Bool {
    guard x >= 0, x < width, z >= 0, z < depth else { return false }
    return tiles[z][x] != .empty
}

func nextPosition() -> (Int, Int) {
    let (dx, dz) = characterDirection.vector
    return (characterX + dx, characterZ + dz)
}
```

**처리 흐름**:
1. 경계 검사 (범위 내)
2. 타일 타입 검사 (`.empty`가 아님)
3. 방향 벡터 계산
4. 다음 위치 반환

**특징**:
- **방향 벡터**: `Direction.vector`가 `(dx, dz)` 반환
  - `.north = (0, -1)`, `.east = (1, 0)`, `.south = (0, 1)`, `.west = (-1, 0)`
- 타일 타입 확장: `Tile` 구조체는 `ground.isWalkable && !object.isBlocking` 체크

---

### 2. **CommandExecutor**

#### `execute(code: String)`
**목적**: 텍스트 코드 실행 (제어문 포함)

```swift
func execute(code: String) {
    guard !isExecuting else { return }

    world.isRunning = true
    isExecuting = true
    currentCommandIndex = -1

    // 제어문이 있으면 인터프리터 사용, 아니면 단순 파서
    if CommandParser.hasControlFlow(code) {
        executeWithInterpreter(code: code)
    } else {
        executeSimple(code: code)
    }
}
```

**분기 로직**:
- **단순 모드**: `for`, `while`, `if`, `func` 없음 → `CommandParser`
- **인터프리터 모드**: 제어문 포함 → `Interpreter` (AST 파싱)

**처리 흐름**:
1. 실행 중 체크 (중복 실행 방지)
2. 월드 상태 업데이트 (`isRunning = true`)
3. 코드 분석 후 적절한 실행 경로 선택
4. 비동기 실행 (Task)

---

#### `executeBlocks(program: BlockProgram)`
**목적**: 블록 프로그램 직접 실행 (UI에서 조합된 블록)

```swift
func executeBlocks(program: BlockProgram) {
    guard !isExecuting else { return }

    world.isRunning = true
    isExecuting = true
    currentCommandIndex = -1

    executionTask = Task { @MainActor in
        sceneManager?.resetCharacterPosition()
        try? await Task.sleep(nanoseconds: 500_000_000)

        let success = await executeBlockList(program.blocks)

        if !success && !world.hasError {
            world.hasError = true
        }

        // Check completion
        if world.gemsCollected == world.totalGems &&
           world.switchesActivated == world.totalSwitches {
            world.isComplete = true
        }

        world.isRunning = false
        isExecuting = false
    }
}
```

**처리 흐름**:
1. 캐릭터 리셋 (애니메이션 준비)
2. 0.5초 대기 (시각적 준비)
3. 블록 리스트 순차 실행
4. 성공/실패 처리
5. **완료 조건 체크**: 모든 보석 수집 + 모든 스위치 활성화
6. 상태 클리어

**특징**:
- `@MainActor` 사용 (UI 업데이트 안전)
- 비동기 실행으로 애니메이션과 동기화
- `Task.isCancelled` 체크로 중단 가능

---

#### `executeBlock(_ block: CommandBlock)`
**목적**: 개별 블록 실행 (재귀적)

```swift
@MainActor
private func executeBlock(_ block: CommandBlock) async -> Bool {
    switch block.kind {
    // 동작
    case .moveForward:
        return await executeMoveForward()
    case .turnLeft:
        return await executeTurnLeft()
    case .turnRight:
        return await executeTurnRight()
    case .jump:
        return await executeJump()

    // 상호작용
    case .collectGem:
        return await executeCollectGem()
    case .toggleSwitch:
        return await executeToggleSwitch()

    // 제어문
    case .repeatTimes:
        for _ in 1...block.repeatCount {
            if Task.isCancelled { return false }
            let success = await executeBlockList(block.children)
            if !success { return false }
        }
        return true

    case .repeatWhile:
        var iterations = 0
        let maxIterations = 1000 // 무한루프 방지
        while evaluateBlockCondition(block.condition) && iterations < maxIterations {
            if Task.isCancelled { return false }
            let success = await executeBlockList(block.children)
            if !success { return false }
            iterations += 1
        }
        return true

    case .ifThen:
        if evaluateBlockCondition(block.condition) {
            return await executeBlockList(block.children)
        }
        return true

    case .ifElse:
        if evaluateBlockCondition(block.condition) {
            return await executeBlockList(block.children)
        } else {
            return await executeBlockList(block.elseChildren)
        }

    // 함수
    case .defineFunction:
        // 함수 정의 저장
        world.userFunctions[block.functionName] = block.children
        return true

    case .callFunction:
        // 저장된 함수 실행
        if let funcBlocks = world.userFunctions[block.functionName] as? [CommandBlock] {
            return await executeBlockList(funcBlocks)
        }
        world.errorMessage = "함수 '\(block.functionName)'을(를) 찾을 수 없습니다."
        return false

    // 변수
    case .setVariable:
        world.variables[block.variableName] = block.variableValue
        return true

    case .changeVariable:
        let current = world.variables[block.variableName] ?? 0
        world.variables[block.variableName] = current + block.variableValue
        return true

    case .randomNumber:
        let value = Int.random(in: 1...max(1, block.repeatCount))
        world.variables[block.variableName] = value
        return true

    // 출력
    case .say:
        world.speechBubble = block.message
        sceneManager?.showSpeechBubble(text: block.message)
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        sceneManager?.hideSpeechBubble()
        world.speechBubble = nil
        return true

    case .wait:
        try? await Task.sleep(nanoseconds: UInt64(block.waitSeconds * 1_000_000_000))
        return true
    }
}
```

**블록 종류별 처리**:

| 카테고리 | 블록 타입 | 처리 방식 |
|---------|----------|----------|
| **동작** | `moveForward`, `turnLeft`, `turnRight`, `jump` | 월드 상태 변경 + 씬 애니메이션 |
| **상호작용** | `collectGem`, `toggleSwitch` | 위치 검증 + 오브젝트 상태 변경 |
| **제어문** | `repeatTimes`, `repeatWhile`, `ifThen`, `ifElse` | 재귀 호출 (`executeBlockList(children)`) |
| **함수** | `defineFunction`, `callFunction` | 딕셔너리 저장/불러오기 |
| **변수** | `setVariable`, `changeVariable`, `randomNumber` | `world.variables` 딕셔너리 조작 |
| **출력** | `say`, `wait`, `printMessage` | 말풍선 표시, 대기 |

**안전장치**:
- `maxIterations = 1000`: 무한루프 방지
- `Task.isCancelled`: 사용자 중단 처리
- 에러 메시지 설정 (함수 호출 실패 등)

---

### 3. **Interpreter**

#### AST 생성 흐름
**Lexer (토큰화)** → **Parser (구문 분석)** → **Interpreter (실행)**

```swift
// 1. 토큰화
let lexer = Lexer(input: code)
let tokens = lexer.tokenize()

// 2. 파싱
let parser = Parser(tokens: tokens)
let ast = parser.parse()

// 3. 실행
let interpreter = Interpreter(world: world, sceneManager: sceneManager)
await interpreter.execute(ast: ast)
```

**Token 종류**:
```swift
enum Token {
    case command(CommandType)
    case forKeyword
    case whileKeyword
    case ifKeyword
    case elseKeyword
    case funcKeyword
    case inKeyword
    case number(Int)
    case range         // ...
    case identifier(String)
    case leftBrace     // {
    case rightBrace    // }
    case leftParen     // (
    case rightParen    // )
    case conditionToken(String)
    case newline
    case eof
}
```

**AST Node 종류**:
```swift
indirect enum ASTNode {
    case command(CommandType)
    case forLoop(times: Int, body: [ASTNode])
    case whileLoop(condition: Condition, body: [ASTNode])
    case ifStatement(condition: Condition, thenBody: [ASTNode], elseBody: [ASTNode]?)
    case functionDef(name: String, body: [ASTNode])
    case functionCall(name: String)
    case block([ASTNode])
}
```

**Condition 평가**:
```swift
indirect enum Condition {
    // 감지 조건
    case isOnGem
    case isOnSwitch
    case isOnOpenSwitch
    case isOnClosedSwitch
    case isBlocked
    case isBlockedLeft
    case isBlockedRight

    // 논리 연산
    case not(Condition)
    case and(Condition, Condition)
    case or(Condition, Condition)

    // 리터럴
    case `true`
    case `false`
}
```

**특징**:
- **재귀 하강 파서** (Recursive Descent Parser)
- **간접 재귀 enum** (`indirect enum ASTNode`)
- **컴파일러 이론** 적용 (정통 파이프라인)

---

### 4. **SceneManager**

#### `init(world: WorldModel)`
**목적**: 3D 씬 초기화

```swift
init(world: WorldModel) {
    self.scene = SCNScene()
    self.world = world
    setupScene()
}
```

**setupScene() 호출 체인**:
```
setupScene()
├── setupSkyGradient()      // 하늘 그라데이션
├── setupCamera()            // 카메라 (등각 투영)
├── setupLighting()          // 4방향 조명 (Sun, Ambient, Fill, Rim)
├── setupWater()             // 물 평면 (셰이더 애니메이션)
├── setupTiles()             // 타일 생성 (PBR 텍스처 지원)
├── setupGems()              // 보석 노드
├── setupSwitches()          // 스위치 노드
├── setupCharacter()         // 캐릭터 노드
├── setupFloatingIslands()   // 떠있는 섬
├── setupTrees()             // 나무
├── setupGrassBlades()       // 잔디
├── setupRocks()             // 바위
├── setupFlowers()           // 꽃
├── setupMushrooms()         // 버섯
├── setupCrystals()          // 크리스탈
├── setupWaterPlants()       // 수초
├── setupAncientRunes()      // 고대 룬
└── setupParticles()         // 파티클 효과
```

**조명 시스템**:
- **Sun Light** (Directional): 주광원, 그림자 생성
- **Ambient Light**: 전체 밝기
- **Fill Light** (Directional): 반대편 보조광
- **Rim Light** (Directional): 가장자리 하이라이트

**카메라 설정**:
- **등각 투영** (Orthographic): 원근 왜곡 없음
- **각도**: 위에서 45도 내려다보기
- **시야**: `orthographicScale = 4.0`

---

#### PBR 텍스처 시스템
**목적**: 고품질 물리 기반 렌더링

```swift
struct PBRTextureSet {
    var color: NSImage?
    var normal: NSImage?
    var roughness: NSImage?
    var metalness: NSImage?
    var ao: NSImage?
}

private var pbrTextureCache: [String: PBRTextureSet] = [:]
```

**지원 타일**:
- `metalTile`: Metal 폴더
- `leatherTile`: Leather 폴더
- `stonePBR`: Stone 폴더
- `woodPBR`: Wood 폴더

**텍스처 폴더 구조**:
```
SwiftCodingWorld/Textures/
├── Metal/
│   ├── Metal_Color.png
│   ├── Metal_Normal.png
│   ├── Metal_Roughness.png
│   ├── Metal_Metalness.png
│   └── Metal_AO.png
├── Leather/
├── Stone/
└── Wood/
```

---

#### 애니메이션 메서드

**이동 애니메이션**:
```swift
func moveCharacterForward(completion: @escaping () -> Void)
func rotateCharacterLeft(completion: @escaping () -> Void)
func rotateCharacterRight(completion: @escaping () -> Void)
```

**특징**:
- `SCNAction` 사용
- 이동: `move(to:duration:)` (0.3초)
- 회전: `rotate(by:around:duration:)` (0.2초)
- **완료 핸들러**: 블록 실행 흐름과 동기화

**보석 수집 애니메이션**:
```swift
func collectGemAt(x: Int, z: Int)
```
1. 해당 위치 보석 찾기
2. 파티클 효과
3. 스케일 축소 + 페이드아웃
4. 노드 제거
5. `world.gemsCollected += 1`

**스위치 토글 애니메이션**:
```swift
func toggleSwitchAt(x: Int, z: Int)
```
1. 스위치 상태 반전 (`isOpen = !isOpen`)
2. 색상 변경 (닫힘: 빨강 → 열림: 초록)
3. 라이트 노드 밝기 변경
4. `world.switchesActivated` 업데이트

---

## 레슨/챕터 시스템

### Lesson System (교육 단원)

#### 구조
```swift
struct Lesson {
    let id: String
    let unitNumber: Int
    let title: String
    let subtitle: String
    let learningObjectives: [String]
    let keyConcepts: [Concept]
    let prerequisites: [String]
    let motivationQuestion: String
    let stages: [LessonStage]
    let summary: String
}
```

#### Concept (핵심 개념)
```swift
struct Concept {
    let id: String
    let title: String
    let explanation: String
    let codeExample: String?
    let visualExample: String?
    let commonMistakes: [String]?
}
```

#### LessonStage (학습 스테이지)
```swift
struct LessonStage {
    let id: String
    let number: Int
    let title: String
    let stageType: StageType  // tutorial, practice, challenge, freePlay
    let goal: String
    let description: String
    let conceptsToLearn: [String]
    let newCommands: [String]?
    let hints: [String]
    let successCriteria: String
    let failureFeedback: [FailureFeedback]?
    var isCompleted: Bool
    var isLocked: Bool
}
```

#### 진행 상태 관리
```swift
class LessonProgress: ObservableObject {
    @Published var currentLessonId: String?
    @Published var completedLessons: Set<String> = []
    @Published var completedStages: Set<String> = []
    @Published var unlockedConcepts: Set<String> = []
    @Published var conceptMastery: [String: Int] = [:]  // 0-100
}
```

**특징**:
- **순차적 잠금 해제**: 이전 스테이지 완료 시 다음 스테이지 언락
- **개념 숙달도**: `conceptMastery`로 이해도 추적
- **실패 피드백**: 조건별 맞춤 힌트 제공

---

### Chapter System (스토리 챕터)

#### 구조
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
```

#### Episode (에피소드/스테이지)
```swift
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
    let width: Int
    let depth: Int
    let tiles: [[Int]]
    let heights: [[Int]]
    let startX: Int
    let startZ: Int
    let startDirection: Direction
    let gems: [(Int, Int)]
    let switches: [(Int, Int)]

    // 쇼케이스 모드
    let showcaseMode: ShowcaseMode
    let groundTypes: [[GroundType]]?

    var isCompleted: Bool
    var isLocked: Bool
}
```

#### DialogueLine (대화)
```swift
struct DialogueLine {
    let id: String
    let speaker: String
    let text: String
    let emotion: String?
}
```

#### ChapterManager (진행 상태)
```swift
class ChapterManager: ObservableObject {
    @Published var chapters: [Chapter]
    @Published var completedEpisodes: Set<String> = []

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

    private func saveProgress() {
        UserDefaults.standard.set(Array(completedEpisodes), forKey: "completedEpisodes")
    }

    private func loadProgress() {
        if let saved = UserDefaults.standard.array(forKey: "completedEpisodes") as? [String] {
            completedEpisodes = Set(saved)
            // ... 잠금 해제 처리
        }
    }
}
```

**특징**:
- **스토리 통합**: 각 에피소드에 `story`, `dialogue` 포함
- **자동 진행**: 에피소드 완료 시 다음 에피소드 언락
- **UserDefaults 저장**: 진행 상태 영속화
- **ShowcaseMode**: 개발자용 타일/오브젝트 테스트 맵

---

### 챕터 구성

| 챕터 | 제목 | 테마 | 에피소드 수 |
|------|------|------|------------|
| **프롤로그** | 깨어남 | 기본 조작 학습 | 8 |
| **챕터 1** | 태초의 정원 | 순차 실행 | 5 |
| **챕터 2** | 루프의 탑 | 반복문 | 6 |
| **챕터 3** | 갈림길의 숲 | 조건문 | 7 |
| **챕터 4** | 기억의 도서관 | 변수 | 6 |
| **챕터 5** | 기능의 공장 | 함수 | 7 |
| **챕터 6** | 버그의 늪 | 디버깅 | 6 |
| **챕터 7** | 알고리즘 성채 | 컴퓨팅 사고 | 7 |
| **에필로그** | 세계의 심장 | 종합 | 4 |
| **보너스** | 개발자 모드 | 쇼케이스 | 5 |

---

## 게임플레이 로직

### 레벨 로드 흐름

```
사용자가 에피소드 선택
    ↓
Episode → LevelDefinition 변환
    ↓
WorldModel(level:) 초기화
    ↓
SceneManager(world:) 초기화
    ↓
setupScene() - 3D 씬 생성
    ↓
게임 화면 표시
```

**변환 메서드**:
```swift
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
```

---

### 코드 실행 흐름

```
사용자가 "실행" 버튼 클릭
    ↓
CommandExecutor.execute(code:) 또는 executeBlocks(program:)
    ↓
[텍스트 코드 경로]              [블록 프로그램 경로]
    ↓                              ↓
제어문 체크                     직접 블록 실행
    ↓                              ↓
[YES] Interpreter              executeBlockList()
    ↓                              ↓
Lexer → Parser → AST          executeBlock() (재귀)
    ↓                              ↓
Interpreter.execute(ast:)      동작별 처리
    ↓                              ↓
[NO] CommandParser             월드 상태 변경
    ↓                              ↓
단순 명령 리스트              SceneManager 애니메이션
    ↓                              ↓
순차 실행                      다음 블록
    ↓                              ↓
    └──────────┬──────────────────┘
               ↓
         완료 조건 체크
               ↓
   [모든 보석 수집 + 모든 스위치 활성화]
               ↓
         world.isComplete = true
               ↓
      ChapterManager.completeEpisode()
               ↓
         다음 에피소드 언락
```

---

### 에러 처리

**에러 발생 시점**:
1. **이동 불가**: `canMoveTo()` 실패
2. **보석 없음**: 수집 위치에 보석 부재
3. **스위치 없음**: 토글 위치에 스위치 부재
4. **함수 미정의**: 호출하려는 함수 없음
5. **무한루프**: `maxIterations` 초과

**에러 처리 로직**:
```swift
if !success && !world.hasError {
    world.hasError = true
}

// 또는 명시적 에러
world.errorMessage = "앞으로 갈 수 없습니다."
world.hasError = true
return false
```

**UI 표시**:
- `world.hasError` → 에러 배너 표시
- `world.errorMessage` → 구체적 메시지

---

### 완료 조건

**성공 체크**:
```swift
if world.gemsCollected == world.totalGems &&
   world.switchesActivated == world.totalSwitches {
    world.isComplete = true
}
```

**특징**:
- **AND 조건**: 모든 보석 **그리고** 모든 스위치
- 일부 레벨은 보석만 (스위치 0개)
- 일부 레벨은 스위치만 (보석 0개)

---

## 데이터 흐름

### 상태 관리 아키텍처

```
┌──────────────────────────────────────────────────────────┐
│                    SwiftUI Views                         │
│  (CodingWorldGameView, BlockEditorView, ChapterViews)   │
└─────────────────────┬────────────────────────────────────┘
                      │ @ObservedObject / @StateObject
                      ↓
┌──────────────────────────────────────────────────────────┐
│              ObservableObject 계층                        │
│                                                           │
│  ┌─────────────┐  ┌──────────────┐  ┌────────────────┐ │
│  │ WorldModel  │  │CommandExecutor│  │ ChapterManager │ │
│  │ @Published  │←─│  @Published   │  │   @Published   │ │
│  └─────────────┘  └──────────────┘  └────────────────┘ │
│         ↓                 ↓                     ↓        │
│    게임 상태          실행 상태            진행 상태     │
└──────────────────────────────────────────────────────────┘
                      ↓
┌──────────────────────────────────────────────────────────┐
│                   SceneManager                           │
│            (SceneKit 씬 렌더링)                          │
│                                                           │
│  - characterNode: SCNNode                                │
│  - gemNodes: [String: SCNNode]                           │
│  - switchNodes: [String: SCNNode]                        │
│  - animations (moveCharacterForward, collectGemAt)       │
└──────────────────────────────────────────────────────────┘
                      ↓
┌──────────────────────────────────────────────────────────┐
│                   SCNScene                               │
│                  (3D 렌더링)                             │
└──────────────────────────────────────────────────────────┘
```

**데이터 흐름**:
1. **사용자 입력** → SwiftUI View
2. **View** → `WorldModel` 업데이트
3. **WorldModel** → `@Published` 변경 감지
4. **View** → 자동 리렌더링
5. **CommandExecutor** → `WorldModel` 상태 변경
6. **SceneManager** → 3D 애니메이션 실행

---

### 블록 프로그램 데이터 구조

```swift
struct BlockProgram {
    var blocks: [CommandBlock]
}

struct CommandBlock: Identifiable {
    let id: UUID
    var kind: BlockKind
    var children: [CommandBlock]      // 제어문 본문
    var elseChildren: [CommandBlock]  // else 블록

    var repeatCount: Int              // for문 횟수
    var condition: BlockCondition?    // while/if 조건

    var functionName: String          // 함수명
    var variableName: String          // 변수명
    var variableValue: Int            // 변수값

    var message: String               // say() 메시지
    var waitSeconds: Double           // wait() 시간
}

enum BlockKind {
    // 동작
    case moveForward, turnLeft, turnRight, jump
    // 상호작용
    case collectGem, toggleSwitch
    // 제어문
    case repeatTimes, repeatWhile, repeatForever
    case ifThen, ifElse
    case breakLoop
    // 함수
    case defineFunction, callFunction
    // 변수
    case setVariable, changeVariable, randomNumber
    // 출력
    case say, wait, printMessage
}

enum BlockCondition {
    case isOnGem
    case isOnSwitch
    case isBlocked
    case isBlockedLeft
    case isBlockedRight
    case notBlocked
}
```

**계층 구조**:
- `BlockProgram` (루트)
  - `blocks: [CommandBlock]` (최상위 블록 리스트)
    - `children: [CommandBlock]` (중첩 블록)
      - `children: [CommandBlock]` (더 깊은 중첩)
        - ...

**특징**:
- **트리 구조**: 제어문 중첩 표현
- **Identifiable**: SwiftUI `ForEach` 호환
- **재귀 실행**: `executeBlockList(children)`

---

### 변수 시스템

```swift
// WorldModel
@Published var variables: [String: Int] = [:]
```

**변수 블록**:
```swift
case .setVariable:
    world.variables[block.variableName] = block.variableValue
    return true

case .changeVariable:
    let current = world.variables[block.variableName] ?? 0
    world.variables[block.variableName] = current + block.variableValue
    return true

case .randomNumber:
    let value = Int.random(in: 1...max(1, block.repeatCount))
    world.variables[block.variableName] = value
    return true
```

**사용 예시**:
```
setVariable("gems", 0)
changeVariable("gems", 1)
randomNumber("dice", 6)
```

**한계**:
- **타입**: Int만 지원
- **스코프**: 전역 변수만
- **연산**: 간단한 증감만

---

### 함수 시스템

```swift
// WorldModel
var userFunctions: [String: [Any]] = [:]  // 함수명 -> 블록 배열
```

**함수 블록**:
```swift
case .defineFunction:
    // 함수 정의 저장
    world.userFunctions[block.functionName] = block.children
    return true

case .callFunction:
    // 저장된 함수 실행
    if let funcBlocks = world.userFunctions[block.functionName] as? [CommandBlock] {
        return await executeBlockList(funcBlocks)
    }
    world.errorMessage = "함수 '\(block.functionName)'을(를) 찾을 수 없습니다."
    return false
```

**사용 예시**:
```swift
// 함수 정의
defineFunction("collectAndTurn") {
    collectGem()
    turnRight()
}

// 함수 호출
callFunction("collectAndTurn")
```

**한계**:
- **매개변수 없음**
- **반환값 없음**
- **재귀 제한** (스택 오버플로우 방지 없음)

---

## 아키텍처 패턴

### 1. MVVM (Model-View-ViewModel)

**Model**:
- `WorldModel`: 게임 상태
- `Episode`, `Lesson`: 레벨 데이터
- `BlockProgram`: 블록 프로그램

**View**:
- `CodingWorldGameView`: 메인 게임 화면
- `BlockEditorView`: 블록 편집기
- `ChapterViews`: 챕터 선택 화면

**ViewModel**:
- `WorldModel` (@ObservedObject)
- `CommandExecutor` (@ObservedObject)
- `ChapterManager` (@ObservedObject)

---

### 2. 커맨드 패턴

**Command 인터페이스**:
```swift
enum Command {
    case moveForward
    case turnLeft
    case collectGem
    // ...
}
```

**Executor**:
```swift
class CommandExecutor {
    func execute(command: Command) async -> Bool {
        switch command {
        case .moveForward: return await executeMoveForward()
        case .turnLeft: return await executeTurnLeft()
        // ...
        }
    }
}
```

**특징**:
- **실행 취소 가능** (`reset()`)
- **명령 큐** (블록 리스트)
- **비동기 실행** (async/await)

---

### 3. 인터프리터 패턴

**Lexer → Parser → Interpreter**:
```swift
let lexer = Lexer(input: code)
let tokens = lexer.tokenize()

let parser = Parser(tokens: tokens)
let ast = parser.parse()

let interpreter = Interpreter(world: world)
await interpreter.execute(ast: ast)
```

**AST (Abstract Syntax Tree)**:
```swift
indirect enum ASTNode {
    case command(CommandType)
    case forLoop(times: Int, body: [ASTNode])
    case whileLoop(condition: Condition, body: [ASTNode])
    case ifStatement(condition: Condition, thenBody: [ASTNode], elseBody: [ASTNode]?)
}
```

---

### 4. 싱글톤 패턴

```swift
class ChapterManager: ObservableObject {
    static let shared = ChapterManager()
    private init() { ... }
}

class LessonManager: ObservableObject {
    static let shared = LessonManager()
    private init() { ... }
}
```

**이유**:
- 전역 진행 상태 관리
- UserDefaults 동기화

---

### 5. 전략 패턴

**실행 전략 선택**:
```swift
func execute(code: String) {
    if CommandParser.hasControlFlow(code) {
        executeWithInterpreter(code: code)  // 전략 A
    } else {
        executeSimple(code: code)           // 전략 B
    }
}
```

**전략 A**: AST 파싱 (복잡한 제어문)
**전략 B**: 단순 파싱 (명령어 리스트만)

---

### 6. 관찰자 패턴 (Combine)

```swift
@Published var characterX: Int
@Published var gemsCollected: Int
@Published var isComplete: Bool
```

**UI 자동 업데이트**:
```swift
class WorldModel: ObservableObject {
    @Published var isComplete: Bool = false
}

struct GameView: View {
    @ObservedObject var world: WorldModel

    var body: some View {
        if world.isComplete {
            Text("완료!")
        }
    }
}
```

---

## 주요 비즈니스 룰

### 1. 레벨 완료 조건
```
모든 보석 수집 AND 모든 스위치 활성화
```

### 2. 에피소드 잠금 해제
```
이전 에피소드 완료 → 다음 에피소드 언락
```

### 3. 무한루프 방지
```
maxIterations = 1000
```

### 4. 이동 가능 검증
```
1. 맵 범위 내 (0 <= x < width, 0 <= z < depth)
2. 타일이 .empty가 아님
3. (신규) ground.isWalkable && !object.isBlocking
```

### 5. 블록 실행 중단
```
Task.isCancelled 체크 → 즉시 중단
```

### 6. 에러 시 실행 중단
```
실행 중 에러 → 즉시 중단 (return false)
```

---

## 확장성 고려사항

### 1. 새로운 블록 타입 추가
**필요한 작업**:
1. `BlockKind` enum에 케이스 추가
2. `executeBlock()` switch에 처리 로직 추가
3. `BlockEditorView`에 UI 추가

**예시**:
```swift
// 1. enum 추가
case playSound(soundName: String)

// 2. 실행 로직
case .playSound:
    playSound(block.soundName)
    return true

// 3. UI 팔레트
BlockButton(kind: .playSound, label: "소리 재생")
```

---

### 2. 새로운 조건 추가
**필요한 작업**:
1. `BlockCondition` enum에 추가
2. `evaluateBlockCondition()` 처리 추가

**예시**:
```swift
// 1. enum 추가
case isOnGoal

// 2. 평가 로직
case .isOnGoal:
    return world.characterX == goalX && world.characterZ == goalZ
```

---

### 3. 매개변수 있는 함수
**현재 한계**:
- 매개변수 없음
- 반환값 없음

**확장 방안**:
```swift
struct FunctionDefinition {
    let name: String
    let parameters: [String]  // 매개변수명
    let body: [CommandBlock]
}

case .defineFunction:
    let funcDef = FunctionDefinition(
        name: block.functionName,
        parameters: block.parameters,
        body: block.children
    )
    world.userFunctions[block.functionName] = funcDef

case .callFunction:
    guard let funcDef = world.userFunctions[block.functionName] as? FunctionDefinition else {
        return false
    }

    // 매개변수 값 매핑
    for (param, value) in zip(funcDef.parameters, block.arguments) {
        world.variables[param] = value
    }

    return await executeBlockList(funcDef.body)
```

---

### 4. 타일 타입 확장
**현재 지원**:
- `grass`, `dirt`, `stone`, `path`, `water`
- `cobblestone`, `brickPath`, `woodPath`
- `metalTile`, `leatherTile`, `stonePBR`, `woodPBR`

**추가 방법**:
1. `GroundType` enum에 케이스 추가
2. `color` computed property 추가
3. (PBR) `pbrTextureName` 추가
4. 텍스처 파일 추가

---

## 성능 고려사항

### 1. 무한루프 방지
```swift
let maxIterations = 1000
```
- 1000회 초과 시 강제 종료
- 사용자 교육용이므로 충분

### 2. 비동기 실행
```swift
executionTask = Task { @MainActor in
    // ...
}
```
- UI 블로킹 방지
- 메인 스레드에서 애니메이션 실행

### 3. PBR 텍스처 캐싱
```swift
private var pbrTextureCache: [String: PBRTextureSet] = [:]
```
- 디스크 I/O 최소화
- 메모리 사용 증가 (트레이드오프)

### 4. 노드 재사용
```swift
private var gemNodes: [String: SCNNode] = [:]
private var switchNodes: [String: SCNNode] = [:]
```
- 키: `"gem_\(x)_\(z)"`
- 중복 생성 방지

---

## 개선 제안

### 1. 함수 매개변수 지원
**현재**: 매개변수 없음
**개선**:
```swift
defineFunction("move", params: ["steps"]) {
    repeat(variable["steps"]) {
        moveForward()
    }
}

callFunction("move", args: [3])
```

### 2. 변수 타입 확장
**현재**: Int만
**개선**: String, Bool, Array 지원
```swift
enum VariableValue {
    case int(Int)
    case string(String)
    case bool(Bool)
    case array([VariableValue])
}
```

### 3. 에러 복구
**현재**: 에러 시 즉시 중단
**개선**: try-catch 블록
```swift
case .tryCatch:
    let success = await executeBlockList(block.tryChildren)
    if !success {
        await executeBlockList(block.catchChildren)
    }
```

### 4. 디버깅 모드
**기능**:
- 한 줄씩 실행 (step)
- 중단점 (breakpoint)
- 변수 감시 (watch)

**구현**:
```swift
@Published var debugMode: Bool = false
@Published var breakpoints: Set<Int> = []
@Published var currentLine: Int = -1

if debugMode && breakpoints.contains(currentLine) {
    // 실행 일시 중지
    await pauseExecution()
}
```

### 5. 성능 프로파일링
**기능**:
- 실행 시간 측정
- 명령어별 카운트
- 효율성 점수

**구현**:
```swift
struct ExecutionProfile {
    var totalTime: TimeInterval
    var commandCounts: [Command: Int]
    var loopIterations: Int

    func efficiencyScore() -> Int {
        // 짧은 코드 + 빠른 실행 = 높은 점수
    }
}
```

---

## 결론

SwiftCodingWorld의 비즈니스 로직은 **교육적 게임플레이**와 **블록 프로그래밍**을 중심으로 설계되었습니다.

### 핵심 강점
1. ✅ **명확한 분리**: WorldModel (상태) ↔ SceneManager (렌더링) ↔ CommandExecutor (로직)
2. ✅ **교육 중심**: Lesson/Chapter 시스템으로 학습 곡선 관리
3. ✅ **확장성**: 블록/조건/타일 추가 용이
4. ✅ **안전성**: 무한루프 방지, 에러 처리

### 개선 여지
1. ⚠️ 함수 매개변수 미지원
2. ⚠️ 변수 타입 제한 (Int만)
3. ⚠️ 디버깅 도구 부재
4. ⚠️ 성능 프로파일링 없음

### 다음 단계
- [ ] 매개변수 있는 함수 구현
- [ ] 변수 타입 확장 (String, Bool)
- [ ] 스텝 디버거 추가
- [ ] 코드 효율성 점수 시스템

---

**작성자**: 타이슨 (시니어 개발자)
**날짜**: 2026-02-15
**버전**: 1.0
