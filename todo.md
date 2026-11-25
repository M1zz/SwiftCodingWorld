# SwiftCodingWorld 작업 목록

## 완료된 작업
- [x] 빌드 에러 수정
- [x] 프로젝트 구조 재설계
- [x] 공유 모델 생성 (ProjectModel, Stage)
- [x] 프로젝트 홈 화면 구현 (ProjectsHomeView)
- [x] 스테이지 선택 화면 구현 (StageSelectionView)
- [x] 코딩 월드 게임 뷰 재구성 (CodingWorldGameView)
- [x] WorldModel에 LevelDefinition 생성자 추가
- [x] 주요 컴포넌트 코드 리뷰 및 분석
  - [x] SwiftCodingWorldApp.swift (엔트리포인트)
  - [x] ContentView.swift (프로토타입 게임 뷰)
  - [x] MainView.swift (메인 UI 컨테이너)
- [x] 의존성 및 외부 라이브러리 분석 (2026-02-15)

## 분석 문서
- PROJECT_ARCHITECTURE_ANALYSIS.md - 프로젝트 아키텍처 분석
- COMPONENT_ANALYSIS.md - 컴포넌트 분석 리포트
- DEPENDENCIES_ANALYSIS.md - 의존성 및 외부 라이브러리 분석
- BUSINESS_LOGIC_ANALYSIS.md - 비즈니스 로직 분석 (2026-02-15)
- PROJECT_ANALYSIS.md - 프로젝트 종합 분석 문서 ✅ (2026-02-15)
  - 프로젝트 개요
  - 아키텍처 구조 (MVVM 패턴)
  - 핵심 기능 상세
  - 파일 구조
  - 주요 컴포넌트 분석 (WorldModel, SceneManager, CommandExecutor, ChapterSystem)
  - 데이터 흐름
  - 기술 스택
  - 개선 가능 영역
  - 결론 및 추천 사항

## 최근 완료 작업
- [x] 프로젝트 파일 정리 완료 (2026-02-15)
  - 중복 폴더 4개 제거
  - 백업 파일 2개 제거
  - 임시 스크립트 5개 제거
  - 분석 문서 docs/analysis/로 이동
- [x] 리소스 프리뷰 화면 추가 (2026-02-15)
  - 모든 렌더링 가능한 3D 리소스를 미리 볼 수 있는 카탈로그 뷰
  - 카테고리별 분류: 타일, 장식, 게임 오브젝트, 건축물, 캐릭터
  - 실시간 3D 프리뷰 (SceneKit)
  - 검색 기능 지원

## 진행 중인 작업
- [x] 비즈니스 로직 분석 완료 (2026-02-15)
- [x] 프로젝트 종합 분석 문서 작성 완료 (2026-02-15)
- [x] ✅ **Xcode 프로젝트에 새 파일 추가 및 빌드 성공** (2026-02-15)
- [x] **Phase 1: SceneManager 리팩토링 (2,935줄 → 7개 파일)** ✅ (2026-02-15)
  - [x] 1. PBRTextureLoader.swift 생성 ✅ (166줄) - SwiftCodingWorld/Scene/Terrain/
  - [x] 2. AnimationController.swift 생성 ✅ (346줄) - SwiftCodingWorld/Scene/Animations/
  - [x] 3. DecorationManager.swift 생성 ✅ (919줄) - SwiftCodingWorld/Scene/Decorations/
  - [x] 4. GameObjectManager.swift 생성 ✅ (569줄) - SwiftCodingWorld/Scene/GameObjects/
  - [x] 5. TerrainManager.swift 생성 ✅ (428줄) - SwiftCodingWorld/Scene/Terrain/
  - [x] 6. SceneRenderer.swift 생성 ✅ (151줄) - SwiftCodingWorld/Scene/
  - [x] 7. SceneManager.swift 리팩토링 ✅ (476줄) - SwiftCodingWorld/Scene/

  **📝 생성된 파일 목록**:
  ```
  SwiftCodingWorld/Scene/
    ├── SceneManager.swift (리팩토링 완료 - 백업: SceneManager_OLD_BACKUP.swift)
    ├── SceneRenderer.swift (NEW)
    ├── Terrain/
    │   ├── PBRTextureLoader.swift (기존)
    │   └── TerrainManager.swift (NEW)
    ├── GameObjects/
    │   └── GameObjectManager.swift (NEW)
    ├── Animations/
    │   └── AnimationController.swift (기존)
    └── Decorations/
        └── DecorationManager.swift (기존)
  ```

  **Phase 1 최종 검증**:
  - [x] 파일 생성 완료 (7개 파일)
  - [x] 코드 구조 정리 및 모듈화
  - [x] ✅ **Xcode 프로젝트에 새 파일 추가** (완료)
  - [x] ✅ **빌드 에러 수정** (완료 - 2026-02-15)
    - TerrainManager.swift: switch 문에 .water case 추가
    - SceneManager.swift: @MainActor 어노테이션 추가
  - [x] ✅ **빌드 테스트** (성공)
  - [ ] 기능 테스트 (간단한 확인)

## 생성된 파일
- SwiftCodingWorld/Shared/Models/ProjectModel.swift
- SwiftCodingWorld/ProjectsHomeView.swift
- SwiftCodingWorld/StageSelectionView.swift
- SwiftCodingWorld/Games/CodingWorld/CodingWorldGameView.swift

## 최근 완료 작업 (2026-02-15)

### ✅ 스토리 아크 및 NPC 10명 완성
- [x] **스토리 문서 작성**: docs/STORY_ARC.md
  - 전체 세계관 및 스토리 구조
  - 8개 챕터 설계 (프롤로그 + 7챕터 + 에필로그)
  - 10명의 NPC 상세 설정
  - 각 챕터별 학습 개념 매핑
- [x] **StorySystem.swift에 NPC 10명 추가**
  1. 바이트 (Byte) - 가이드 AI
  2. 촌장 엘더 (Elder) - 마을 리더
  3. 목수 카펜터 (Carpenter) - 건축가
  4. 농부 파머 (Farmer) - 농장 관리자
  5. 탐험가 익스플로러 (Explorer) - 루프 전문가
  6. 현자 세이지 (Sage) - 조건문 멘토
  7. 사서 라이브러리안 (Librarian) - 변수 스승
  8. 공장장 팩토리 (Factory) - 함수 전문가
  9. 수호자 가디언 (Guardian) - 디버깅 마스터
  10. 설계자 아키텍트 (Architect) - 최종 보스
- [x] **퀘스트 8개 추가**
  - quest-bridge (무너진 다리)
  - quest-farm (농장 자동화)
  - quest-forest (끝없는 숲)
  - quest-truth (진실의 길)
  - quest-library (잊힌 이름들)
  - quest-factory (공장 재가동)
  - quest-debug (늪의 정화)
  - quest-final (세계의 재부팅)
- [x] **리소스 프리뷰에 NPC 10명 추가**
  - ResourcePreviewView.swift 수정
  - 캐릭터 카테고리에 10명의 NPC 프리뷰 추가
  - 각 NPC별 고유 색상 및 이모지 표시
  - 3D 프리뷰로 확인 가능

## 최근 완료 작업 (2026-02-16)

### ✅ Color Extension 생성 완료 (2026-02-16)
- [x] Color+Theme.swift 파일 생성 (기존 ColorExtensions.swift에서 이름 변경)
- [x] ColorSystemDemoView.swift 파일 생성 (데모 뷰)
- [x] Assets.xcassets/Colors/ 색상 세트 확인
  - Background, Surface (배경색)
  - TextPrimary, TextSecondary (텍스트 색상)
  - AccentColor, Success, Warning, Error (시맨틱 색상)
- [x] Color Extension 구현
  - `Color.appBackground`, `Color.appSurface`
  - `Color.appTextPrimary`, `Color.appTextSecondary`
  - `Color.appAccent`, `Color.appSuccess`, `Color.appWarning`, `Color.appError`
- [x] Xcode 프로젝트에 파일 추가
- [x] 빌드 성공 및 검증 완료

**파일 위치**:
- SwiftCodingWorld/Views/Color+Theme.swift (113줄)
- SwiftCodingWorld/Views/ColorSystemDemoView.swift (302줄)

### ✅ ChapterViews 및 LessonViews 다크모드 적용 완료 (2026-02-16)
- [x] ChapterViews.swift 다크모드 적용
  - 하드코딩된 배경색 → `Color.appBackground`, `Color.appSurface`로 교체
  - 하드코딩된 텍스트 색상 → `Color.appTextPrimary`, `Color.appTextSecondary`로 교체
  - 시맨틱 색상 → `Color.appAccent`, `Color.appSuccess`, `Color.appWarning` 사용
  - 총 24개 색상 참조 업데이트
- [x] LessonViews.swift 다크모드 적용
  - `Color(.windowBackgroundColor)` → `Color.appBackground`
  - `Color(.controlBackgroundColor)` → `Color.appSurface`
  - `.foregroundColor(.primary)` → `.foregroundColor(.appTextPrimary)`
  - 총 6개 색상 참조 업데이트

**변경 사항 요약**:
- ChapterViews.swift: 24개 색상 참조 업데이트
- LessonViews.swift: 6개 색상 참조 업데이트
- 모든 주요 화면이 다크모드를 지원하도록 변경됨

### ✅ BlockEditorView 다크모드 적용 완료 (2026-02-16)
- [x] BlockEditorView.swift 다크모드 색상 적용
  - `Color(nsColor: .controlBackgroundColor)` → `Color.appSurface`
  - `Color(nsColor: .textBackgroundColor)` → `Color.appBackground`
  - `.foregroundColor(.secondary)` → `.foregroundColor(.appTextSecondary)`
  - `.foregroundColor(.primary)` → `.foregroundColor(.appTextPrimary)`

### ✅ Admin 화면 다크모드 적용 완료 (2026-02-16)
- [x] AdminMapSelector.swift 다크모드 색상 적용
  - 배경색: `Color(nsColor: .controlBackgroundColor)` → `Color.appSurface`
  - 배경색: `Color(nsColor: .textBackgroundColor)` → `Color.appBackground`

### ✅ MainView 다크모드 적용 완료 (2026-02-16)
- [x] MainView.swift 다크모드 색상 적용
  - 배경색 변경:
    - `Color(nsColor: .windowBackgroundColor)` → `Color.appBackground`
    - `Color(nsColor: .controlBackgroundColor)` → `Color.appSurface`
    - `Color(nsColor: .textBackgroundColor)` → `Color.appBackground`
  - 텍스트 색상 변경:
    - `.foregroundColor(.secondary)` → `.foregroundColor(.appTextSecondary)`
    - `.foregroundColor(.primary)` → `.foregroundColor(.appTextPrimary)`
  - 에러 색상 변경:
    - `.foregroundColor(.red)` → `.foregroundColor(.appError)`
- [x] 빌드 성공 및 검증 완료

**적용된 뷰 컴포넌트**:
- MainView (메인 레이아웃)
- LessonStageRow (레슨 스테이지 행)
- SelectLessonPrompt (레슨 선택 프롬프트)
- LessonStagePreviewView (레슨 프리뷰)
- LessonGamePlayView (레슨 게임 플레이)
- StageRow (스테이지 행)
- StagePreviewView (스테이지 프리뷰)
- SelectStagePrompt (스테이지 선택 프롬프트)
- CustomModeView (커스텀 모드)
- GamePlayView (게임 플레이)
  - 배경색: `Color(nsColor: .windowBackgroundColor)` → `Color.appBackground`
  - 텍스트: `.foregroundColor(.secondary)` → `.foregroundColor(.appTextSecondary)`
  - 액센트: `Color.accentColor` → `Color.appAccent`
- [x] WorldEditor.swift 다크모드 색상 적용
  - 배경색: `Color(.controlBackgroundColor)` → `Color.appSurface`
  - 배경색: `Color(.windowBackgroundColor)` → `Color.appBackground`
  - 배경색: `Color(.textBackgroundColor)` → `Color.appSurface`
  - 텍스트: `.foregroundColor(.secondary)` → `.foregroundColor(.appTextSecondary)`
  - 텍스트: `.foregroundColor(.primary)` → `.foregroundColor(.appTextPrimary)`
  - 액센트: `Color.accentColor` → `Color.appAccent`
- [x] 빌드 성공 및 검증 완료

**수정된 파일**:
- SwiftCodingWorld/Admin/AdminMapSelector.swift (918줄)
- SwiftCodingWorld/Admin/WorldEditor.swift (603줄)
- [x] BlockViews.swift 다크모드 색상 적용
  - 드롭 타겟 영역 텍스트 색상 변경
  - 빈 블록 영역 안내 텍스트 색상 변경
  - 카테고리 헤더 텍스트 색상 변경
  - 팔레트 블록 텍스트 색상 변경
  - 커스텀 블록 팔레트 아이템 텍스트 색상 변경
- [x] 빌드 성공 및 검증 완료

**변경된 파일**:
- SwiftCodingWorld/BlockProgramming/BlockEditorView.swift
- SwiftCodingWorld/BlockProgramming/BlockViews.swift

**적용된 테마 색상**:
- `Color.appBackground` - 메인 배경색 (다크모드 대응)
- `Color.appSurface` - 카드/패널 배경색 (다크모드 대응)
- `Color.appTextPrimary` - 주요 텍스트 색상 (다크모드 대응)
- `Color.appTextSecondary` - 보조 텍스트 색상 (다크모드 대응)

### ✅ CodingWorldGameView 다크모드 적용 완료 (2026-02-16)
- [x] 게임 뷰의 모든 UI 요소에 테마 색상 적용
- [x] leftPanel 배경색: `Color.appSurface`
- [x] headerView:
  - 배경색: `Color.appBackground`
  - 스테이지 번호: `Color.appTextPrimary`
  - 스테이지 제목: `Color.appTextSecondary`
- [x] instructionsView:
  - 목표 및 설명: `Color.appTextPrimary`
  - 힌트 번호: `Color.appTextSecondary`
  - 스위치 정보 박스: `Color.appBackground` (배경), `Color.appSuccess` (열림 상태)
- [x] codeEditorView:
  - 배경색: `Color.appBackground`
  - 테두리: `Color.appTextSecondary.opacity(0.3)`
  - 에러 메시지: `Color.appError`
- [x] commandBar:
  - 배경색: `Color.appSurface`
  - 버튼 배경: `Color.appBackground`
  - 버튼 텍스트: `Color.appTextPrimary`
  - 버튼 테두리: `Color.appTextSecondary.opacity(0.3)`
- [x] rightPanel 오버레이:
  - 점수 오버레이: 보석 (`Color.appError`), 스위치 (`Color.appSuccess`)
  - 실행 버튼: 실행 (`Color.appAccent`), 중지 (`Color.appError`)
  - NPC 대화 버튼: `Color.appAccent`
  - 힌트 팝오버: `Color.appSurface` (배경), `Color.appTextPrimary` (텍스트)
- [x] 코드 변경 완료 및 검증

**변경된 파일**:
- SwiftCodingWorld/Views/CodingWorldGameView.swift (508줄)

### ✅ NPC 시각적 품질 개선 완료
- [x] 조명 시스템 수정 (메인 라이트, 백라이트, 앰비언트)
- [x] 10개 NPC 고유 로봇 디자인 구현
  - 각 NPC별 특징적인 형태와 액세서리 추가
  - 다양한 지오메트리 활용 (피라미드, 구, 캡슐, 원뿔, 토러스 등)
  - 역할에 맞는 시각적 요소 (안테나, 지팡이, 도구벨트, 모자, 백팩, 마법 구슬, 책, 톱니바퀴, 방패, 왕관 등)
- [x] 빌드 성공 및 검증 완료

### ✅ NPC 시스템 구현 완료 (2026-02-15)
- [x] Phase 1: 데이터 모델 확장 (WorldModel, ChapterSystem)
  - NPCInstance 구조체 추가
  - WorldModel.getNearbyNPC() 메서드
  - Episode에 npcs 필드 추가
- [x] Phase 2: NPCManager 생성 (3D 렌더링)
  - NPCManager.swift 새 파일 생성
  - NPC 3D 모델 렌더링 (바디 + 이모지 얼굴 + 베이스)
  - 퀘스트 인디케이터 (!/?로 퀘스트 상태 표시)
  - Idle 바운싱 애니메이션
- [x] Phase 3: SceneManager 통합
  - NPCManager 인스턴스 추가
  - setupScene에 NPCManager 통합
  - updateQuestIndicators() 메서드
- [x] Phase 4: 상호작용 UI (CodingWorldGameView)
  - nearbyNPC 상태 추가
  - checkNearbyNPC() 메서드
  - "대화하기" 버튼 (조건부 표시)
  - DialogueBoxView 통합
- [x] Phase 5: 샘플 에피소드 추가
  - 프롤로그 EP 0-8: 촌장 할아버지 NPC 테스트 에피소드
- [ ] **Xcode 프로젝트에 파일 추가 필요**
- [ ] 빌드 및 테스트

## 다음 단계

### ⚠️ 즉시 수행 필요: Xcode 프로젝트에 파일 추가

다음 파일들을 Xcode 프로젝트에 **수동으로** 추가해야 합니다:

1. **Xcode 열기**:
   ```bash
   open SwiftCodingWorld.xcodeproj
   ```

2. **파일 추가 방법 (가장 쉬운 방법)**:
   - Project Navigator에서 `Scene` 폴더 우클릭
   - "Add Files to SwiftCodingWorld..." 선택
   - 다음 파일/폴더 선택:
     - `Scene/SceneRenderer.swift` ✅
     - `Scene/Animations` 폴더 (AnimationController.swift 포함) ✅
     - `Scene/Decorations` 폴더 (DecorationManager.swift 포함) ✅
     - `Scene/GameObjects` 폴더 (GameObjectManager.swift 포함) ✅
     - `Scene/Terrain/TerrainManager.swift` (PBRTextureLoader.swift는 이미 있음) ✅

3. **중요한 옵션**:
   - ☐ "Copy items if needed" **체크 해제** (파일이 이미 올바른 위치에 있음)
   - ☑️ "Add to targets: SwiftCodingWorld" **체크**
   - ☑️ "Create groups" 선택

4. **빌드 및 테스트**:
   ```bash
   # Xcode에서 Cmd+B로 빌드
   # 또는 터미널에서:
   xcodebuild -project SwiftCodingWorld.xcodeproj -scheme SwiftCodingWorld build
   ```

### 리팩토링 요약

**Before**: SceneManager.swift (2,935줄) - 단일 파일
**After**: 7개 파일 (총 ~2,059줄)
- SceneManager.swift (476줄) - 메인 조율자
- SceneRenderer.swift (151줄) - 렌더링 설정
- TerrainManager.swift (428줄) - 지형 관리
- GameObjectManager.swift (569줄) - 게임 오브젝트
- PBRTextureLoader.swift (166줄) - 텍스처 로딩
- AnimationController.swift (346줄) - 애니메이션
- DecorationManager.swift (919줄) - 장식 요소

**개선 효과**:
- ✅ 단일 책임 원칙 (SRP) 준수
- ✅ 코드 가독성 향상 (파일당 평균 ~294줄)
- ✅ 유지보수성 개선
- ✅ 테스트 용이성 증가
- ✅ 재사용성 향상
