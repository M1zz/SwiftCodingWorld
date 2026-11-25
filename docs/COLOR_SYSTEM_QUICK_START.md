# 다크모드 컬러 시스템 빠른 시작 가이드

## 5분 안에 시작하기

### 1. 색상 사용하기

```swift
import SwiftUI

struct MyView: View {
    var body: some View {
        VStack {
            Text("제목")
                .foregroundColor(.appTextPrimary)  // 주요 텍스트

            Text("설명")
                .foregroundColor(.appTextSecondary)  // 보조 텍스트
        }
        .padding()
        .background(.appSurface)  // 카드 배경
        .cornerRadius(12)
    }
}
```

### 2. 주요 색상 6가지

| 색상 | 용도 | 코드 |
|------|------|------|
| 🔵 Accent | 버튼, 링크 | `.appAccent` |
| ⚫️ Background | 메인 배경 | `.appBackground` |
| ⬜️ Surface | 카드, 패널 | `.appSurface` |
| ✅ Success | 성공 메시지 | `.appSuccess` |
| ⚠️ Warning | 경고 메시지 | `.appWarning` |
| ❌ Error | 오류 메시지 | `.appError` |

### 3. 버튼 만들기

```swift
// Accent 버튼
Button("확인") {
    // action
}
.foregroundColor(.white)
.padding()
.background(.appAccent)
.cornerRadius(8)

// 오류 버튼
Button("삭제") {
    // action
}
.foregroundColor(.white)
.padding()
.background(.appError)
.cornerRadius(8)
```

### 4. 알림 배너 만들기

```swift
// 성공 메시지
HStack {
    Image(systemName: "checkmark.circle.fill")
    Text("저장되었습니다")
}
.foregroundColor(.appSuccess)
.padding()
.background(.appSuccess.opacity(0.1))
.cornerRadius(8)

// 오류 메시지
HStack {
    Image(systemName: "xmark.circle.fill")
    Text("오류가 발생했습니다")
}
.foregroundColor(.appError)
.padding()
.background(.appError.opacity(0.1))
.cornerRadius(8)
```

### 5. 데모 보기

Xcode에서 `ColorSystemDemoView.swift` 파일을 열고 프리뷰를 실행하면 모든 색상을 한눈에 볼 수 있습니다.

```swift
#Preview {
    ColorSystemDemoView()
}
```

### 6. 다크모드 테스트

- Xcode 메뉴: **Debug → View Debugging → Toggle Appearance**
- 또는 시스템 환경설정에서 다크모드 on/off

## 자주 묻는 질문

### Q: 기존 `.red`, `.green` 같은 색상은 어떻게 바꾸나요?
A: 용도에 맞는 시맨틱 색상으로 변경하세요:
- `.red` → `.appError` (오류)
- `.green` → `.appSuccess` (성공)
- `.orange` → `.appWarning` (경고)
- `.blue` → `.appAccent` (강조)

### Q: 투명도는 어떻게 적용하나요?
A: `.opacity()` 수정자를 사용하세요:
```swift
.background(.appError.opacity(0.15))  // 15% 투명도
```

### Q: 시스템 색상과 비교하면?
A:
- ❌ `Color(nsColor: .windowBackgroundColor)` → ✅ `.appBackground`
- ❌ `.foregroundColor(.primary)` → ✅ `.foregroundColor(.appTextPrimary)`
- ❌ `.foregroundColor(.secondary)` → ✅ `.foregroundColor(.appTextSecondary)`

## 다음 단계

- 📖 전체 문서: [COLOR_SYSTEM.md](./COLOR_SYSTEM.md)
- 🎨 데모 파일: `Views/ColorSystemDemoView.swift`
- 🔧 Extension: `Views/ColorExtensions.swift`

## 파일 위치

```
Assets.xcassets/Colors/     # 색상 정의 (Asset Catalog)
Views/ColorExtensions.swift  # Swift 확장 (Color.appXXX)
Views/ColorSystemDemoView.swift  # 데모 & 예제
```

---

💡 **팁**: Xcode에서 `.app` 을 입력하면 자동완성으로 모든 색상을 볼 수 있습니다!
