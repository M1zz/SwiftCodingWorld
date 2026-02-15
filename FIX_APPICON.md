# 🎨 앱 아이콘 표시 수정 가이드

## 문제
AppIcon이 Assets에 있지만 앱 실행 시 Dock에 표시되지 않음

## ✅ 해결 방법

### 1. Xcode에서 DerivedData 정리

```bash
# 방법 A: Xcode 메뉴에서
Xcode → Product → Clean Build Folder (Shift + Cmd + K)

# 방법 B: 터미널에서 완전 삭제
rm -rf ~/Library/Developer/Xcode/DerivedData
```

### 2. 앱 아이콘 캐시 정리

```bash
# 시스템 아이콘 캐시 삭제
sudo rm -rf /Library/Caches/com.apple.iconservices.store
killall Dock
killall Finder
```

### 3. Xcode에서 재빌드

```bash
# Xcode에서
Cmd + Shift + K  (Clean Build Folder)
Cmd + B          (Build)
Cmd + R          (Run)
```

### 4. 확인

앱 실행 후 Dock에 아이콘이 표시되는지 확인
- ✅ 아이콘이 보이면 성공!
- ❌ 여전히 안 보이면 아래 추가 방법 시도

## 🔧 추가 해결 방법

### 방법 1: Xcode에서 AppIcon 재설정

1. Xcode에서 프로젝트 열기
2. Project Navigator → `SwiftCodingWorld/Assets.xcassets` 클릭
3. `AppIcon` 클릭
4. 각 크기별로 이미지가 제대로 표시되는지 확인
5. 문제가 있다면:
   - 모든 이미지 삭제 (우클릭 → Remove Image)
   - 다시 드래그 앤 드롭으로 추가

### 방법 2: 프로젝트 설정 확인

1. Xcode에서 프로젝트 선택
2. Targets → SwiftCodingWorld 선택
3. General 탭
4. App Icon Source 확인:
   - `AppIcon` (기본값)으로 설정되어 있어야 함

### 방법 3: Info.plist 확인

프로젝트 설정에서 자동으로 관리되므로 보통 수정 불필요
하지만 확인하려면:
1. `SwiftCodingWorld/Info.plist` (없을 수 있음)
2. 또는 Project Settings → Build Settings → `ASSETCATALOG_COMPILER_APPICON_NAME` 확인
   - 값이 `AppIcon`이어야 함 ✅

## 📁 현재 AppIcon 파일 현황

```
SwiftCodingWorld/Assets.xcassets/AppIcon.appiconset/
├── 16.png     (16x16)     ✅
├── 32.png     (32x32)     ✅
├── 64.png     (64x64)     ✅
├── 128.png    (128x128)   ✅
├── 256.png    (256x256)   ✅
├── 512.png    (512x512)   ✅
├── 1024.png   (1024x1024) ✅
└── Contents.json          ✅
```

모든 파일이 있고 Contents.json 설정도 올바릅니다.

## 🎯 가장 빠른 해결책

대부분의 경우 **DerivedData 정리 + 재빌드**로 해결됩니다:

```bash
# 1. DerivedData 삭제
rm -rf ~/Library/Developer/Xcode/DerivedData

# 2. Xcode 재시작
# Cmd + Q로 종료 후 다시 실행

# 3. 프로젝트 열고 빌드
open SwiftCodingWorld.xcodeproj
# Cmd + Shift + K (Clean)
# Cmd + R (Run)
```

## ⚠️ 주의사항

- 앱을 빌드하지 않고 그냥 실행만 하면 아이콘이 업데이트되지 않을 수 있음
- DerivedData를 삭제하면 모든 프로젝트의 빌드 캐시가 사라짐 (재빌드 시간 증가)
- 시스템 아이콘 캐시를 삭제하면 Dock과 Finder가 재시작됨

## ✅ 성공 확인

앱 실행 후:
1. Dock에서 SwiftCodingWorld 아이콘 확인
2. Cmd + Tab으로 앱 전환 시 아이콘 확인
3. Finder에서 Applications 폴더의 앱 아이콘 확인

---

**마지막 업데이트**: 2026-02-15
