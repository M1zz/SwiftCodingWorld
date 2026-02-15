# 🔧 빌드 수정 가이드

## 문제
새로 생성된 파일들이 Xcode 프로젝트에 올바르게 추가되지 않아 빌드 실패

## ✅ 해결 방법 (5분)

### 1. Xcode 열기
```bash
open SwiftCodingWorld.xcodeproj
```

### 2. 파일 추가
Project Navigator(왼쪽)에서:

**방법 A: 폴더별로 추가 (권장)**
1. `Scene` 폴더 우클릭 → "Add Files to SwiftCodingWorld..."
2. 다음 **폴더**들을 선택:
   - `Animations` 폴더 전체
   - `Decorations` 폴더 전체
   - `GameObjects` 폴더 전체
3. `Terrain` 폴더 우클릭 → "Add Files to SwiftCodingWorld..."
   - `TerrainManager.swift` 파일만 선택 (PBRTextureLoader.swift는 이미 있음)
4. `Scene` 폴더 우클릭 → "Add Files to SwiftCodingWorld..."
   - `SceneRenderer.swift` 파일 선택

**방법 B: 한 번에 추가**
1. `Scene` 폴더 우클릭 → "Add Files to SwiftCodingWorld..."
2. Cmd+클릭으로 다음 선택:
   - `SceneRenderer.swift`
   - `Animations/AnimationController.swift`
   - `Decorations/DecorationManager.swift`
   - `GameObjects/GameObjectManager.swift`
   - `Terrain/TerrainManager.swift`

### 3. 중요한 옵션 설정
추가 대화상자에서:
- ☐ **"Copy items if needed"** → **체크 해제** (파일이 이미 올바른 위치에 있음)
- ☑️ **"Create groups"** → **체크**
- ☑️ **"Add to targets: SwiftCodingWorld"** → **체크**

### 4. 빌드 및 실행
- **Cmd+B** (빌드)
- **Cmd+R** (실행)

## 🎯 빌드 성공 시
- ✅ 앱이 정상 실행됨
- ✅ AppIcon이 Dock에 표시됨
- ✅ 리팩토링된 코드가 정상 작동

## 📁 추가할 파일 목록
```
SwiftCodingWorld/Scene/
├── SceneRenderer.swift          ← 추가
├── Animations/
│   └── AnimationController.swift  ← 추가
├── Decorations/
│   └── DecorationManager.swift    ← 추가
├── GameObjects/
│   └── GameObjectManager.swift    ← 추가
└── Terrain/
    ├── PBRTextureLoader.swift     (이미 있음)
    └── TerrainManager.swift        ← 추가
```

## ⚠️ 주의사항
- **절대로** "Copy items if needed" 체크하지 말 것!
- 파일이 이미 올바른 위치에 있으므로, 복사하면 중복됨
- **반드시** "Add to targets: SwiftCodingWorld" 체크할 것!

## 🆘 문제 발생 시
프로젝트 파일이 손상되었다면:
```bash
cd /Users/leeo/Documents/code/SwiftCodingWorld
git checkout SwiftCodingWorld.xcodeproj/project.pbxproj
```
그 다음 Xcode에서 파일을 다시 추가하세요.
