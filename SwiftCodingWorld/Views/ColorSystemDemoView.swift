import SwiftUI

/// 다크모드 컬러 시스템 데모 뷰
/// 모든 색상을 실제 UI 컴포넌트에서 확인할 수 있습니다.
struct ColorSystemDemoView: View {
    @State private var showSuccess = false
    @State private var showWarning = false
    @State private var showError = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text("다크모드 컬러 시스템")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.appTextPrimary)

                    Text("라이트/다크 모드를 전환하여 색상 변화를 확인하세요")
                        .font(.system(size: 14))
                        .foregroundColor(.appTextSecondary)
                }
                .padding(.top, 32)

                Divider()

                // Text Colors Section
                textColorsSection

                Divider()

                // Background Colors Section
                backgroundColorsSection

                Divider()

                // Semantic Colors Section
                semanticColorsSection

                Divider()

                // Interactive Examples
                interactiveExamplesSection
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
    }

    // MARK: - Text Colors Section
    private var textColorsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("텍스트 색상")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.appTextPrimary)

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Primary Text")
                        .font(.system(size: 16))
                        .foregroundColor(.appTextPrimary)
                    Spacer()
                    Text(".appTextPrimary")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(.appTextSecondary)
                }

                HStack {
                    Text("Secondary Text")
                        .font(.system(size: 16))
                        .foregroundColor(.appTextSecondary)
                    Spacer()
                    Text(".appTextSecondary")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(.appTextSecondary)
                }
            }
            .padding()
            .background(Color.appSurface)
            .cornerRadius(12)
        }
    }

    // MARK: - Background Colors Section
    private var backgroundColorsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("배경 색상")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.appTextPrimary)

            HStack(spacing: 16) {
                VStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.appBackground)
                        .frame(height: 100)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )

                    Text("Background")
                        .font(.system(size: 13))
                        .foregroundColor(.appTextSecondary)

                    Text(".appBackground")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(.appTextSecondary)
                }

                VStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.appSurface)
                        .frame(height: 100)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )

                    Text("Surface")
                        .font(.system(size: 13))
                        .foregroundColor(.appTextSecondary)

                    Text(".appSurface")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(.appTextSecondary)
                }
            }
        }
    }

    // MARK: - Semantic Colors Section
    private var semanticColorsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("시맨틱 색상")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.appTextPrimary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                SemanticColorCard(color: .appAccent, name: "Accent", systemIcon: "star.fill")
                SemanticColorCard(color: .appSuccess, name: "Success", systemIcon: "checkmark.circle.fill")
                SemanticColorCard(color: .appWarning, name: "Warning", systemIcon: "exclamationmark.triangle.fill")
                SemanticColorCard(color: .appError, name: "Error", systemIcon: "xmark.circle.fill")
            }
        }
    }

    // MARK: - Interactive Examples Section
    private var interactiveExamplesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("인터랙티브 예제")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.appTextPrimary)

            VStack(spacing: 12) {
                // Accent Button
                Button(action: {}) {
                    Label("액센트 버튼", systemImage: "star.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.appAccent)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .buttonStyle(.plain)

                // Alert Messages
                HStack(spacing: 12) {
                    Button(action: { showSuccess.toggle() }) {
                        Text("성공")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.appSuccess.opacity(0.15))
                            .foregroundColor(.appSuccess)
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)

                    Button(action: { showWarning.toggle() }) {
                        Text("경고")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.appWarning.opacity(0.15))
                            .foregroundColor(.appWarning)
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)

                    Button(action: { showError.toggle() }) {
                        Text("오류")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.appError.opacity(0.15))
                            .foregroundColor(.appError)
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                }

                // Alert Banners
                if showSuccess {
                    AlertBanner(
                        icon: "checkmark.circle.fill",
                        message: "작업이 성공적으로 완료되었습니다!",
                        color: .appSuccess
                    )
                }

                if showWarning {
                    AlertBanner(
                        icon: "exclamationmark.triangle.fill",
                        message: "주의가 필요한 상황입니다.",
                        color: .appWarning
                    )
                }

                if showError {
                    AlertBanner(
                        icon: "xmark.circle.fill",
                        message: "오류가 발생했습니다. 다시 시도해주세요.",
                        color: .appError
                    )
                }

                // Card Example
                VStack(alignment: .leading, spacing: 8) {
                    Text("카드 예제")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.appTextPrimary)

                    Text("이것은 Surface 색상을 배경으로 사용하는 카드 컴포넌트입니다. 다크모드에서는 자동으로 어두운 색상으로 전환됩니다.")
                        .font(.system(size: 13))
                        .foregroundColor(.appTextSecondary)
                        .lineSpacing(4)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.appSurface)
                .cornerRadius(12)
            }
        }
    }
}

// MARK: - Semantic Color Card
private struct SemanticColorCard: View {
    let color: Color
    let name: String
    let systemIcon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: systemIcon)
                .font(.system(size: 32))
                .foregroundColor(color)
                .frame(maxWidth: .infinity)
                .frame(height: 80)
                .background(color.opacity(0.15))
                .cornerRadius(12)

            Text(name)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.appTextPrimary)

            Text(".app\(name)")
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(.appTextSecondary)
        }
    }
}

// MARK: - Alert Banner
private struct AlertBanner: View {
    let icon: String
    let message: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)

            Text(message)
                .font(.system(size: 13))
                .foregroundColor(color)

            Spacer()
        }
        .padding()
        .background(color.opacity(0.15))
        .cornerRadius(10)
    }
}

// MARK: - Preview
#Preview {
    ColorSystemDemoView()
        .frame(width: 700, height: 900)
}
