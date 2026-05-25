import SwiftUI

private struct ThemePaletteKey: EnvironmentKey {
    static let defaultValue = AppTheme.palette(for: .light)
}

extension EnvironmentValues {
    var themePalette: AppTheme.Palette {
        get { self[ThemePaletteKey.self] }
        set { self[ThemePaletteKey.self] = newValue }
    }
}

extension View {
    func themePalette(_ palette: AppTheme.Palette) -> some View {
        environment(\.themePalette, palette)
    }
}
