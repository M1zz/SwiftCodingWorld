# 다크모드 컬러 시스템

## 개요
SwiftCodingWorld 앱의 다크모드를 지원하는 색상 시스템입니다. Assets.xcassets에 Color Set을 정의하여 라이트/다크 모드에 따라 자동으로 색상이 전환됩니다.

## 색상 구조

### 1. 배경색 (Background Colors)
| 이름 | 라이트 모드 | 다크 모드 | 용도 |
|------|------------|----------|------|
| **Background** | 흰색 (#FFFFFF) | 매우 어두운 회색 (#1A1C1E) | 메인 배경 |
| **Surface** | 연한 회색 (#F5F8F9) | 어두운 회색 (#2B2E31) | 카드, 패널 배경 |

### 2. 텍스트 색상 (Text Colors)
| 이름 | 라이트 모드 | 다크 모드 | 용도 |
|------|------------|----------|------|
| **TextPrimary** | 검정 (#000000) | 흰색 (#FFFFFF) | 주요 텍스트 |
| **TextSecondary** | 중간 회색 (#666666) | 연한 회색 (#B3B3B3) | 보조 텍스트, 설명 |

### 3. 시맨틱 색상 (Semantic Colors)
| 이름 | 라이트 모드 | 다크 모드 | 용도 |
|------|------------|----------|------|
| **AccentColor** | 파랑 (#0095FF) | 밝은 파랑 (#64B2FF) | 버튼, 링크, 강조 |
| **Success** | 초록 (#33BA44) | 밝은 초록 (#66D76A) | 성공 메시지, 완료 상태 |
| **Warning** | 주황 (#FF9800) | 밝은 주황 (#FFB949) | 경고 메시지 |
| **Error** | 빨강 (#DF3A3A) | 밝은 빨강 (#FF6D6E) | 오류 메시지 |

## 사용 방법

### Swift 코드에서 사용
```swift
import SwiftUI

// 기본 사용
Text("안녕하세요")
    .foregroundColor(.appTextPrimary)
    .background(.appBackground)

// 버튼
Button("확인") {
    // action
}
.foregroundColor(.white)
.background(.appAccent)

// 카드 뷰
VStack {
    Text("제목")
        .foregroundColor(.appTextPrimary)
    Text("설명")
        .foregroundColor(.appTextSecondary)
}
.padding()
.background(.appSurface)
.cornerRadius(12)

// 오류 메시지
Text("오류가 발생했습니다")
    .foregroundColor(.appError)
    .background(.appError.opacity(0.1))
```

### 시스템 색상 대신 사용하기

#### Before (시스템 색상 사용)
```swift
.background(Color(nsColor: .windowBackgroundColor))
.foregroundColor(.primary)
.foregroundColor(.secondary)
```

#### After (앱 전용 색상 사용)
```swift
.background(.appBackground)
.foregroundColor(.appTextPrimary)
.foregroundColor(.appTextSecondary)
```

## 마이그레이션 가이드

기존 코드를 새로운 컬러 시스템으로 변경하려면 다음과 같이 치환하세요:

| 기존 코드 | 새 코드 |
|----------|--------|
| `Color(nsColor: .windowBackgroundColor)` | `.appBackground` |
| `Color(nsColor: .textBackgroundColor)` | `.appSurface` |
| `Color(nsColor: .controlBackgroundColor)` | `.appSurface` |
| `.foregroundColor(.primary)` | `.foregroundColor(.appTextPrimary)` |
| `.foregroundColor(.secondary)` | `.foregroundColor(.appTextSecondary)` |
| `.accentColor` | `.appAccent` |
| `.red` (오류 표시) | `.appError` |
| `.green` (성공 표시) | `.appSuccess` |
| `.orange` (경고 표시) | `.appWarning` |

## 파일 구조

```
SwiftCodingWorld/
├── Assets.xcassets/
│   └── Colors/
│       ├── Background.colorset/
│       │   └── Contents.json
│       ├── Surface.colorset/
│       │   └── Contents.json
│       ├── TextPrimary.colorset/
│       │   └── Contents.json
│       ├── TextSecondary.colorset/
│       │   └── Contents.json
│       ├── AccentColor.colorset/
│       │   └── Contents.json
│       ├── Success.colorset/
│       │   └── Contents.json
│       ├── Warning.colorset/
│       │   └── Contents.json
│       └── Error.colorset/
│           └── Contents.json
└── Views/
    └── ColorExtensions.swift
```

## 프리뷰

`ColorExtensions.swift` 파일에 포함된 프리뷰를 사용하여 모든 색상을 한눈에 확인할 수 있습니다:

```swift
#Preview("Color Palette") {
    // 모든 색상을 표시하는 프리뷰
}
```

Xcode에서 `ColorExtensions.swift` 파일을 열고 Canvas 프리뷰를 활성화하면 라이트/다크 모드별 색상을 확인할 수 있습니다.

## 베스트 프랙티스

1. **일관성 유지**: 항상 정의된 색상을 사용하고, 하드코딩된 색상은 피하세요.
2. **시맨틱 색상 사용**: 상황에 맞는 시맨틱 색상(Success, Warning, Error)을 사용하세요.
3. **투명도 활용**: 배경에 투명도를 적용할 때는 `.opacity()` 수정자를 사용하세요.
   ```swift
   .background(.appError.opacity(0.1))  // 연한 오류 배경
   ```
4. **테스트**: 라이트 모드와 다크 모드 모두에서 UI가 잘 보이는지 확인하세요.

## 다크모드 토글 테스트

Xcode에서 다크모드 테스트하기:
1. 앱 실행
2. 메뉴바 → Debug → View Debugging → Toggle Appearance
3. 또는 시스템 환경설정에서 다크모드 전환

## 향후 확장

필요에 따라 추가 색상을 정의할 수 있습니다:
- 차트 색상 (Chart1, Chart2, Chart3...)
- 게임 요소 색상 (Gem, Switch, Character...)
- 추가 시맨틱 색상 (Info, Link...)

새로운 Color Set 추가 방법:
1. `Assets.xcassets/Colors/`에 새 `.colorset` 폴더 생성
2. `Contents.json` 파일 작성 (라이트/다크 모드 색상 정의)
3. `ColorExtensions.swift`에 static 속성 추가
