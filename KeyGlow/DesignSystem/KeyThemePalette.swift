import SwiftUI

struct KeycapSwatch: Equatable {
    let top: Color
    let bottom: Color
    let lip: Color
    let foreground: Color
    let innerHighlightOpacity: Double
}

enum BorderSurfaceStyle: Equatable {
    case solid
    case liquidGlass
    case transparent
}

struct BorderSwatch: Equatable {
    let background: Color
    let edgeHighlight: Color
    let surfaceStyle: BorderSurfaceStyle

    init(
        background: Color,
        edgeHighlight: Color,
        surfaceStyle: BorderSurfaceStyle = .solid
    ) {
        self.background = background
        self.edgeHighlight = edgeHighlight
        self.surfaceStyle = surfaceStyle
    }
}

enum KeyThemePalette {
    // MARK: - Brand & Chrome Colors
    static let accentLight = Color(hex: 0x19E4BC)
    static let accentDark = Color(hex: 0x01C8A3)
    static let capsLockLED = Color(hex: 0x6FDD19)

    static let previewCanvasBg = Color(hex: 0x252525)
    static let displayRectFill = Color(hex: 0x474747)
    static let displayPositionUnselected = Color(hex: 0x8A8A8A)

    static func accent(for scheme: ColorScheme) -> Color {
        scheme == .dark ? accentDark : accentLight
    }

    static func headerBackground(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0x363636) : Color(hex: 0xFBFBFB)
    }

    static func bodyBackground(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0x292929) : Color(hex: 0xF6F6F6)
    }

    static func tabActivePill(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0x4A4A4A) : Color(hex: 0xEDEDED)
    }

    static func cardBackground(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0x323232) : Color(hex: 0xFFFFFF)
    }

    static func controlBackground(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0x3C3C3C) : Color(hex: 0xFFFFFF)
    }

    static func controlBorder(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: 0x4D4D4D) : Color(hex: 0xDFDFDF)
    }

    static func dividerColor(for scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.08)
    }

    // MARK: - Keycap Swatches (sampled from Keystroke Pro Press Kit)
    static func swatch(for color: KeyThemeColor) -> KeycapSwatch {
        switch color {
        case .aluminium:
            return KeycapSwatch(
                top: Color(hex: 0xF5F5F5),
                bottom: Color(hex: 0xC7C7C7),
                lip: Color(hex: 0xB1B1B1),
                foreground: Color(hex: 0x1D1D1D),
                innerHighlightOpacity: 0.75
            )
        case .space:
            return KeycapSwatch(
                top: Color(hex: 0x3B3B3B),
                bottom: Color(hex: 0x252525),
                lip: Color(hex: 0x1B1A1A),
                foreground: .white,
                innerHighlightOpacity: 0.16
            )
        case .agateGray:
            return KeycapSwatch(
                top: Color(hex: 0x686868),
                bottom: Color(hex: 0x565656),
                lip: Color(hex: 0x434343),
                foreground: .white,
                innerHighlightOpacity: 0.24
            )
        case .black:
            return KeycapSwatch(
                top: Color(hex: 0x242424),
                bottom: Color(hex: 0x141414),
                lip: Color(hex: 0x0A0A0A),
                foreground: .white,
                innerHighlightOpacity: 0.12
            )
        case .accentColor:
            return KeycapSwatch(
                top: Color(hex: 0x19E4BC),
                bottom: Color(hex: 0x00CF96),
                lip: Color(hex: 0x02B07F),
                foreground: .white,
                innerHighlightOpacity: 0.35
            )
        case .blue:
            return KeycapSwatch(
                top: Color(hex: 0x4E74FA),
                bottom: Color(hex: 0x4567EC),
                lip: Color(hex: 0x3452C9),
                foreground: .white,
                innerHighlightOpacity: 0.28
            )
        case .purple:
            return KeycapSwatch(
                top: Color(hex: 0x7257F3),
                bottom: Color(hex: 0x6C4FFB),
                lip: Color(hex: 0x5E48C7),
                foreground: .white,
                innerHighlightOpacity: 0.28
            )
        case .green:
            return KeycapSwatch(
                top: Color(hex: 0x7AD61E),
                bottom: Color(hex: 0x6AC700),
                lip: Color(hex: 0x56A300),
                foreground: .white,
                innerHighlightOpacity: 0.34
            )
        case .yellow:
            return KeycapSwatch(
                top: Color(hex: 0xFEB632),
                bottom: Color(hex: 0xFCAD26),
                lip: Color(hex: 0xDD9E2A),
                foreground: .white,
                innerHighlightOpacity: 0.36
            )
        case .orange:
            return KeycapSwatch(
                top: Color(hex: 0xFF7E34),
                bottom: Color(hex: 0xFF5D1F),
                lip: Color(hex: 0xE35C19),
                foreground: .white,
                innerHighlightOpacity: 0.32
            )
        case .magenta:
            return KeycapSwatch(
                top: Color(hex: 0xF83CD8),
                bottom: Color(hex: 0xD82FC0),
                lip: Color(hex: 0xB02599),
                foreground: .white,
                innerHighlightOpacity: 0.28
            )
        case .red:
            return KeycapSwatch(
                top: Color(hex: 0xFF4F46),
                bottom: Color(hex: 0xF8453E),
                lip: Color(hex: 0xCC302A),
                foreground: .white,
                innerHighlightOpacity: 0.30
            )
        }
    }

    static func borderSwatch(for color: BorderThemeColor) -> BorderSwatch {
        switch color {
        case .black:
            return BorderSwatch(
                background: Color(hex: 0x1D1D1D).opacity(0.94),
                edgeHighlight: Color.white.opacity(0.10)
            )
        case .space:
            return BorderSwatch(
                background: Color(hex: 0x464646).opacity(0.92),
                edgeHighlight: Color.white.opacity(0.14)
            )
        case .agateGray:
            return BorderSwatch(
                background: Color(hex: 0x737373).opacity(0.92),
                edgeHighlight: Color.white.opacity(0.22)
            )
        case .white:
            return BorderSwatch(
                background: Color(hex: 0xF0F0F0).opacity(0.95),
                edgeHighlight: Color.white.opacity(0.85)
            )
        case .liquidGlass:
            return BorderSwatch(
                background: Color.white.opacity(0.18),
                edgeHighlight: Color.white.opacity(0.55),
                surfaceStyle: .liquidGlass
            )
        case .transparent:
            return BorderSwatch(
                background: .clear,
                edgeHighlight: .clear,
                surfaceStyle: .transparent
            )
        }
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
