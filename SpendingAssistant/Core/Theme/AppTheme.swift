import SwiftUI

enum AppTheme {
    static let cardRadius: CGFloat = 20
    static let buttonRadius: CGFloat = 12
    static let inputRadius: CGFloat = 12

    struct Palette: Equatable {
        let isDark: Bool
        let background: Color
        let surface: Color
        let primary: Color
        let primaryHover: Color
        let primarySoft: Color
        let accent: Color
        let text: Color
        let textMuted: Color
        let border: Color
        let destructive: Color
    }

    static func palette(for scheme: ColorScheme) -> Palette {
        switch scheme {
        case .dark:
            return Palette(
                isDark: true,
                background: Color(hex: 0x0F1419),
                surface: Color(hex: 0x1A2332),
                primary: Color(hex: 0x9B8AFB),
                primaryHover: Color(hex: 0x8B7AEF),
                primarySoft: Color(hex: 0x2D2640),
                accent: Color(hex: 0x4ADE80),
                text: Color(hex: 0xE8ECF1),
                textMuted: Color(hex: 0x94A3B8),
                border: Color(hex: 0x2D3A4D),
                destructive: Color(hex: 0xF87171)
            )
        default:
            return Palette(
                isDark: false,
                background: Color(hex: 0xF8F9FB),
                surface: Color(hex: 0xFFFFFF),
                primary: Color(hex: 0x7B61FF),
                primaryHover: Color(hex: 0x6B4FF0),
                primarySoft: Color(hex: 0xEDE9FE),
                accent: Color(hex: 0x4ADE80),
                text: Color(hex: 0x1E293B),
                textMuted: Color(hex: 0x64748B),
                border: Color(hex: 0xE8ECF1),
                destructive: Color(hex: 0xDC2626)
            )
        }
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

struct ThemedBackground: ViewModifier {
    @Environment(\.themePalette) private var palette

    func body(content: Content) -> some View {
        content
            .background(palette.background.ignoresSafeArea())
    }
}

struct CardStyle: ViewModifier {
    @Environment(\.themePalette) private var palette

    func body(content: Content) -> some View {
        content
            .padding()
            .background(palette.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous)
                    .stroke(palette.border, lineWidth: 1)
            )
            .shadow(color: .black.opacity(palette.isDark ? 0.2 : 0.04), radius: 8, y: 2)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.themePalette) private var palette
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let p = palette
        configuration.label
            .font(.subheadline.weight(.medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(isEnabled ? (configuration.isPressed ? p.primaryHover : p.primary) : p.primary.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonRadius, style: .continuous))
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.themePalette) private var palette

    func makeBody(configuration: Configuration) -> some View {
        let p = palette
        configuration.label
            .font(.subheadline.weight(.medium))
            .foregroundStyle(p.textMuted)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(p.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.buttonRadius, style: .continuous)
                    .stroke(p.border, lineWidth: 1)
            )
    }
}

struct ThemedTextField: ViewModifier {
    @Environment(\.themePalette) private var palette

    func body(content: Content) -> some View {
        let p = palette
        content
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(p.surface)
            .foregroundStyle(p.text)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.inputRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.inputRadius, style: .continuous)
                    .stroke(p.border, lineWidth: 1)
            )
    }
}

extension View {
    func themedBackground() -> some View { modifier(ThemedBackground()) }
    func cardStyle(cardPadding: CGFloat = 16) -> some View {
        padding(cardPadding).modifier(CardStyle())
    }
    func themedTextField() -> some View { modifier(ThemedTextField()) }
}
