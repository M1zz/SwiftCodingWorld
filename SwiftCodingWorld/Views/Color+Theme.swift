import SwiftUI

// MARK: - Color System Extension
/// 다크모드를 지원하는 앱 전용 색상 시스템
/// Assets.xcassets의 Color Set을 기반으로 합니다.
extension Color {

    // MARK: - Background Colors
    /// 메인 배경색 (라이트: 흰색, 다크: 매우 어두운 회색)
    static let appBackground = Color("Background")

    /// 카드/패널 배경색 (라이트: 연한 회색, 다크: 어두운 회색)
    static let appSurface = Color("Surface")

    // MARK: - Text Colors
    /// 주요 텍스트 색상 (라이트: 검정, 다크: 흰색)
    static let appTextPrimary = Color("TextPrimary")

    /// 보조 텍스트 색상 (라이트: 중간 회색, 다크: 연한 회색)
    static let appTextSecondary = Color("TextSecondary")

    // MARK: - Semantic Colors
    /// 액센트 색상 (라이트: 파랑, 다크: 밝은 파랑)
    static let appAccent = Color("AccentColor")

    /// 성공 상태 색상 (라이트: 초록, 다크: 밝은 초록)
    static let appSuccess = Color("Success")

    /// 경고 상태 색상 (라이트: 주황, 다크: 밝은 주황)
    static let appWarning = Color("Warning")

    /// 오류 상태 색상 (라이트: 빨강, 다크: 밝은 빨강)
    static let appError = Color("Error")
}

// MARK: - Preview Helper
#Preview("Color Palette") {
    ScrollView {
        VStack(alignment: .leading, spacing: 20) {
            Text("다크모드 컬러 시스템")
                .font(.title)
                .bold()
                .padding(.bottom)

            // Background Colors
            VStack(alignment: .leading, spacing: 10) {
                Text("배경색")
                    .font(.headline)

                HStack {
                    ColorSwatch(color: .appBackground, name: "Background")
                    ColorSwatch(color: .appSurface, name: "Surface")
                }
            }

            Divider()

            // Text Colors
            VStack(alignment: .leading, spacing: 10) {
                Text("텍스트")
                    .font(.headline)

                HStack {
                    ColorSwatch(color: .appTextPrimary, name: "Text Primary")
                    ColorSwatch(color: .appTextSecondary, name: "Text Secondary")
                }
            }

            Divider()

            // Semantic Colors
            VStack(alignment: .leading, spacing: 10) {
                Text("시맨틱 색상")
                    .font(.headline)

                HStack {
                    ColorSwatch(color: .appAccent, name: "Accent")
                    ColorSwatch(color: .appSuccess, name: "Success")
                }

                HStack {
                    ColorSwatch(color: .appWarning, name: "Warning")
                    ColorSwatch(color: .appError, name: "Error")
                }
            }
        }
        .padding()
    }
    .frame(width: 500, height: 600)
}

// MARK: - Preview Color Swatch
private struct ColorSwatch: View {
    let color: Color
    let name: String

    var body: some View {
        VStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(color)
                .frame(width: 100, height: 100)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )

            Text(name)
                .font(.caption)
                .foregroundColor(.appTextSecondary)
        }
    }
}
