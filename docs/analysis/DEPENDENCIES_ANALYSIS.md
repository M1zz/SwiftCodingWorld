# 의존성 및 외부 라이브러리 분석 보고서

**프로젝트**: SwiftCodingWorld
**분석 날짜**: 2026-02-15
**분석자**: 타이슨 (시니어 개발자)

---

## 📋 요약

SwiftCodingWorld는 **순수 Apple 네이티브 프레임워크만을 사용**하는 macOS 애플리케이션입니다.
외부 의존성 관리 시스템(CocoaPods, Swift Package Manager, Carthage)을 사용하지 않으며, 모든 기능을 Apple의 표준 프레임워크로 구현했습니다.

---

## 🔍 의존성 관리 시스템 분석

### 검증된 의존성 관리 도구

| 도구 | 파일명 | 검색 결과 | 사용 여부 |
|------|--------|-----------|-----------|
| Swift Package Manager | `Package.swift` | ❌ 없음 | 미사용 |
| CocoaPods | `Podfile` | ❌ 없음 | 미사용 |
| Carthage | `Cartfile` | ❌ 없음 | 미사용 |

### Xcode 프로젝트 설정 확인

- **프로젝트 파일**: `SwiftCodingWorld.xcodeproj/project.pbxproj`
- **Frameworks 섹션 확인**:
  ```
  /* Begin PBXFrameworksBuildPhase section */
  E8FFFD002B000001 /* Frameworks */ = {
      isa = PBXFrameworksBuildPhase;
      buildActionMask = 2147483647;
      files = (
      );
      runOnlyForDeploymentPostprocessing = 0;
  };
  ```
  → **외부 프레임워크 링크 없음**

---

## 📦 사용 중인 프레임워크 및 라이브러리

### 1. Apple 표준 프레임워크 (Foundation)

**라이브러리**: `Foundation`
**타입**: Apple 네이티브 프레임워크
**사용 파일 수**: 11개

**사용 위치**:
- `WorldModel.swift` - 데이터 모델
- `ChapterSystem.swift` - 챕터 시스템
- `SkillSystem.swift` - 스킬 관리
- `StorySystem.swift` - 스토리 시스템
- `ResourceSystem.swift` - 리소스 관리
- `ProjectModel.swift` - 프로젝트 모델
- `LessonSystem.swift` - 레슨 시스템
- `CustomLevelModel.swift` - 커스텀 레벨
- `Interpreter.swift` - 블록 인터프리터
- `CommandExecutor.swift` - 명령 실행기
- `MapTemplate.swift` - 맵 템플릿

**주요 기능**:
- 기본 데이터 타입 (String, Int, Array, Dictionary)
- Codable 프로토콜을 통한 직렬화/역직렬화
- UUID 생성
- 기타 기본 시스템 기능

---

### 2. SwiftUI

**라이브러리**: `SwiftUI`
**타입**: Apple 네이티브 UI 프레임워크
**사용 파일 수**: 18개

**사용 위치**:
#### Views (뷰 레이어)
- `ContentView.swift` - 메인 콘텐츠 뷰
- `MainView.swift` - 메인 화면
- `StageSelectionView.swift` - 스테이지 선택
- `StoryViews.swift` - 스토리 화면
- `ChapterViews.swift` - 챕터 화면
- `LessonViews.swift` - 레슨 화면
- `CodingWorldGameView.swift` - 게임 화면
- `ProjectsHomeView.swift` - 프로젝트 홈
- `AdminMapSelector.swift` - 관리자 맵 선택

#### BlockProgramming (블록 프로그래밍)
- `BlockState.swift` - 블록 상태 관리
- `BlockEditorView.swift` - 블록 에디터 UI
- `BlockViews.swift` - 블록 UI 컴포넌트
- `CustomBlockViews.swift` - 커스텀 블록 뷰
- `BlockModels.swift` - 블록 모델 (ObservableObject)

#### Admin & Models
- `WorldEditor.swift` - 월드 에디터
- `MapTemplate.swift` - 맵 템플릿 UI
- 각종 Model 파일들 (ObservableObject 패턴)

**주요 기능**:
- 선언형 UI 구성
- 상태 관리 (`@Published`, `@State`, `@ObservableObject`)
- 뷰 레이아웃 및 스타일링
- 사용자 인터랙션 처리

---

### 3. SceneKit

**라이브러리**: `SceneKit`
**타입**: Apple 네이티브 3D 그래픽 프레임워크
**사용 파일 수**: 7개

**사용 위치**:
- `SceneManager.swift` - 3D 씬 관리 (핵심)
- `WorldModel.swift` - 3D 오브젝트 상태 (`SCNNode`)
- `CommandExecutor.swift` - 3D 애니메이션 제어
- `ContentView.swift` - SceneView 통합
- `MainView.swift` - SceneView 통합
- `ChapterViews.swift` - 3D 씬 표시
- `CodingWorldGameView.swift` - 게임 3D 렌더링
- `WorldEditor.swift` - 에디터 3D 씬

**주요 기능**:
- 3D 씬 렌더링 (`SCNScene`, `SCNNode`)
- 3D 지오메트리 생성 (큐브, 평면, 피라미드 등)
- 재질 및 조명 (`SCNMaterial`, `SCNLight`)
- 물리 엔진 (`SCNPhysicsBody`)
- 카메라 제어 (`SCNCamera`)
- 애니메이션 (`SCNAction`)
- PBR 텍스처 렌더링 (color, normal, roughness, metalness)

**SceneKit 활용 세부사항**:
- **캐릭터**: 3D 박스 지오메트리로 표현
- **지형**: 높이맵 기반 타일 시스템
- **오브젝트**: 보석, 스위치, 바위, 나무 등
- **텍스처**: PBR(Physically Based Rendering) 텍스처 지원
  - `metal-color.png`, `metal-normal.png`, `metal-roughness.png`, `metal-metalness.png`
  - `leather-color.png`, `leather-normal.png`, `leather-roughness.png`
  - `stone-color.png`, `stone-normal.png`, `stone-roughness.png`
  - `wood-color.png`, `wood-normal.png`, `wood-roughness.png`

---

### 4. Combine

**라이브러리**: `Combine`
**타입**: Apple 네이티브 반응형 프로그래밍 프레임워크
**사용 파일 수**: 1개

**사용 위치**:
- `CommandExecutor.swift`

**주요 기능**:
- 비동기 이벤트 처리
- 퍼블리셔-구독자 패턴
- 데이터 스트림 변환

**사용 목적**: 블록 명령어 실행 시 비동기 애니메이션 체이닝

---

## 🗂️ 리소스 파일 (Assets)

### PBR 텍스처 에셋

**위치**: `SwiftCodingWorld/Textures/`

| 재질 타입 | 파일 수 | 텍스처 맵 종류 |
|-----------|---------|----------------|
| Metal (금속) | 4 | color, normal, roughness, metalness |
| Leather (가죽) | 3 | color, normal, roughness |
| Stone (돌) | 3 | color, normal, roughness |
| Wood (나무) | 3 | color, normal, roughness |

**총 리소스**: 13개 PNG 파일

**용도**: SceneKit의 PBR(Physically Based Rendering) 재질 시스템에서 사용
→ 사실적인 3D 타일 렌더링 (금속 타일, 가죽 타일, 돌 타일, 나무 타일)

---

## 🏗️ 아키텍처 패턴

### MVVM (Model-View-ViewModel)

- **Model**: `WorldModel`, `ProjectModel`, `CustomLevelModel` 등
- **View**: SwiftUI Views
- **ViewModel**: `@ObservableObject` 패턴 사용

### 상태 관리

- **SwiftUI State Management**
  - `@Published`: 모델의 변경사항을 뷰에 자동 반영
  - `@State`: 뷰 로컬 상태
  - `@ObservableObject`: 공유 상태 관리

### 블록 프로그래밍 시스템

- 자체 구현 블록 인터프리터
- 드래그 앤 드롭 블록 에디터
- 실시간 코드 실행 및 애니메이션

---

## 📊 프로젝트 빌드 설정

### 타겟 플랫폼

- **플랫폼**: macOS
- **최소 배포 타겟**: macOS 14.0
- **SDK**: `macosx`
- **Swift 버전**: 5.0

### 컴파일러 설정

```
SWIFT_VERSION = 5.0
CLANG_ENABLE_MODULES = YES
CLANG_ENABLE_OBJC_ARC = YES
ENABLE_PREVIEWS = YES (SwiftUI Preview 지원)
```

### 빌드 구성

- **Debug**: `-Onone` (최적화 없음)
- **Release**: `-O` (전체 모듈 최적화)

---

## ✅ 의존성 분석 결론

### 외부 의존성: **0개**

SwiftCodingWorld 프로젝트는:
- ✅ **외부 라이브러리를 사용하지 않음**
- ✅ 모든 기능을 Apple 표준 프레임워크로 구현
- ✅ 의존성 관리 도구 불필요
- ✅ 빌드 프로세스 단순화
- ✅ 앱 번들 사이즈 최소화

### 사용 중인 Apple 프레임워크

| 프레임워크 | 버전 | 타입 | 사용 범위 |
|-----------|------|------|-----------|
| **Foundation** | macOS 14.0+ | 시스템 | 데이터 모델, 비즈니스 로직 |
| **SwiftUI** | macOS 14.0+ | UI | 전체 사용자 인터페이스 |
| **SceneKit** | macOS 14.0+ | 3D 그래픽 | 3D 월드 렌더링 및 애니메이션 |
| **Combine** | macOS 14.0+ | 반응형 | 비동기 명령 실행 |

---

## 🎯 장점 및 고려사항

### 장점

1. **의존성 없음**: 외부 라이브러리 버전 충돌 없음
2. **빠른 빌드**: 별도 의존성 다운로드/컴파일 불필요
3. **안정성**: Apple의 공식 지원 프레임워크만 사용
4. **호환성**: macOS 업데이트와 높은 호환성
5. **유지보수 용이**: 외부 라이브러리 업데이트 불필요

### 고려사항

1. **최소 macOS 버전**: 14.0 이상 필요 (SceneKit, SwiftUI 최신 기능 사용)
2. **macOS 전용**: iOS/iPadOS 포팅 시 코드 수정 필요
3. **3D 성능**: SceneKit은 Metal 기반으로 충분한 성능 제공

---

## 🔧 개발 환경 요구사항

### 필수 요구사항

- **Xcode**: 15.0 이상
- **macOS**: 14.0 (Sonoma) 이상
- **Swift**: 5.0 이상

### 빌드 방법

```bash
# Xcode에서 열기
open SwiftCodingWorld.xcodeproj

# 또는 명령줄 빌드
xcodebuild -project SwiftCodingWorld.xcodeproj \
           -scheme SwiftCodingWorld \
           -configuration Release \
           build
```

### 의존성 설치 불필요

```bash
# ✅ 다음 명령어들이 필요 없음:
# pod install         (CocoaPods)
# swift package resolve (SPM)
# carthage update     (Carthage)

# 즉시 빌드 가능!
```

---

## 📝 추천사항

### 현재 아키텍처 유지 권장

현재 프로젝트는 교육용 코딩 게임으로서:
- **순수 Apple 프레임워크 사용**이 적합함
- 외부 라이브러리 추가 시 복잡도 증가 우려
- 학습 콘텐츠의 안정성이 최우선

### 향후 고려 가능한 라이브러리

만약 기능 확장이 필요하다면:

| 기능 | 추천 라이브러리 | 이유 |
|------|----------------|------|
| 네트워크 통신 | Alamofire | RESTful API 통신 |
| JSON 파싱 | 없음 (Codable 사용 중) | Foundation의 Codable로 충분 |
| 데이터베이스 | CoreData | Apple 네이티브, 이미 사용 가능 |
| 애널리틱스 | Firebase Analytics | 사용자 행동 분석 |
| 크래시 리포팅 | Sentry | 에러 추적 |

**현재는 추가 불필요**: 기존 기능으로 충분히 동작 중

---

## 📂 프로젝트 구조 요약

```
SwiftCodingWorld/
├── App/
│   └── SwiftCodingWorldApp.swift        (SwiftUI)
├── Models/
│   ├── WorldModel.swift                  (Foundation, SceneKit)
│   ├── ChapterSystem.swift               (Foundation, SwiftUI)
│   ├── LessonSystem.swift                (Foundation, SwiftUI)
│   ├── StorySystem.swift                 (Foundation, SwiftUI)
│   ├── SkillSystem.swift                 (Foundation, SwiftUI)
│   ├── ResourceSystem.swift              (Foundation, SwiftUI)
│   ├── ProjectModel.swift                (Foundation, SwiftUI)
│   └── CustomLevelModel.swift            (Foundation)
├── Views/
│   ├── MainView.swift                    (SwiftUI, SceneKit)
│   ├── ContentView.swift                 (SwiftUI, SceneKit)
│   ├── ProjectsHomeView.swift            (SwiftUI)
│   ├── ChapterViews.swift                (SwiftUI, SceneKit)
│   ├── LessonViews.swift                 (SwiftUI)
│   ├── StageSelectionView.swift          (SwiftUI)
│   ├── StoryViews.swift                  (SwiftUI)
│   └── CodingWorldGameView.swift         (SwiftUI, SceneKit)
├── BlockProgramming/
│   ├── BlockModels.swift                 (SwiftUI)
│   ├── BlockState.swift                  (SwiftUI)
│   ├── BlockViews.swift                  (SwiftUI)
│   ├── BlockEditorView.swift             (SwiftUI)
│   ├── CustomBlockViews.swift            (SwiftUI)
│   ├── Interpreter.swift                 (Foundation)
│   └── CommandExecutor.swift             (Foundation, SceneKit, Combine)
├── Scene/
│   └── SceneManager.swift                (SceneKit, SwiftUI)
├── Admin/
│   ├── AdminMapSelector.swift            (SwiftUI)
│   ├── WorldEditor.swift                 (SwiftUI, SceneKit)
│   └── MapTemplate.swift                 (Foundation, SwiftUI)
└── Textures/                             (PBR Assets)
    ├── metal-color.png
    ├── metal-normal.png
    ├── metal-roughness.png
    ├── metal-metalness.png
    ├── leather-color.png
    ├── leather-normal.png
    ├── leather-roughness.png
    ├── stone-color.png
    ├── stone-normal.png
    ├── stone-roughness.png
    ├── wood-color.png
    ├── wood-normal.png
    └── wood-roughness.png
```

---

## 🎓 결론

**SwiftCodingWorld**는 외부 의존성 없이 Apple의 네이티브 프레임워크만으로 구현된 **자급자족형(Self-contained) macOS 애플리케이션**입니다.

- ✅ **의존성 관리 불필요**
- ✅ **빌드 프로세스 단순**
- ✅ **안정성 및 호환성 우수**
- ✅ **교육용 앱으로서 적합한 아키텍처**

현재 구조를 유지하는 것을 권장합니다.

---

**작성자**: 타이슨 (시니어 개발자)
**작성일**: 2026-02-15
