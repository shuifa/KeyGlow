import Foundation
import SwiftUI

enum KeyStyle: String, CaseIterable, Codable, Identifiable {
    case skeuomorph = "Skeuomorph"
    case flat = "Flat"

    var id: String { rawValue }
}

enum KeySize: String, CaseIterable, Codable, Identifiable {
    case small = "Small"
    case medium = "Medium"
    case regular = "Regular"
    case large = "Large"

    var id: String { rawValue }

    var baseHeight: CGFloat {
        switch self {
        case .small: return 44
        case .medium: return 56
        case .regular: return 64
        case .large: return 76
        }
    }
}

enum KeyTransition: String, CaseIterable, Codable, Identifiable {
    case tick = "Tick"
    case jump = "Jump"
    case flip = "Flip"
    case snap = "Snap"
    case warp = "Warp"
    case boop = "Boop"
    case glue = "Glue"

    var id: String { rawValue }
}

enum DisplayMode: String, CaseIterable, Codable, Identifiable {
    case allKeystrokes = "Show all keystrokes"
    case modifiersOnly = "Show keystrokes with modifier only"

    var id: String { rawValue }
}

enum KeyThemeColor: String, CaseIterable, Codable, Identifiable {
    case aluminium = "Aluminium"
    case space = "Space"
    case agateGray = "Agate Gray"
    case black = "Black"
    case accentColor = "Accent Color"
    case blue = "Blue"
    case purple = "Purple"
    case green = "Green"
    case yellow = "Yellow"
    case orange = "Orange"
    case magenta = "Magenta"
    case red = "Red"

    var id: String { rawValue }
}

enum BorderThemeColor: String, CaseIterable, Codable, Identifiable {
    case black = "Black"
    case space = "Space"
    case agateGray = "Agate Gray"
    case white = "White"
    case liquidGlass = "Liquid Glass"
    case transparent = "Transparent"

    var id: String { rawValue }
}

enum DisplayPosition: String, CaseIterable, Codable, Identifiable {
    case topLeading = "Top Leading"
    case topCenter = "Top Center"
    case topTrailing = "Top Trailing"
    case centerLeading = "Center Leading"
    case centerTrailing = "Center Trailing"
    case bottomLeading = "Bottom Leading"
    case bottomCenter = "Bottom Center"
    case bottomTrailing = "Bottom Trailing"

    var id: String { rawValue }

    var arrowSymbol: String {
        switch self {
        case .topLeading: return "↖"
        case .topCenter: return "↑"
        case .topTrailing: return "↗"
        case .centerLeading: return "←"
        case .centerTrailing: return "→"
        case .bottomLeading: return "↙"
        case .bottomCenter: return "↓"
        case .bottomTrailing: return "↘"
        }
    }

    var displayName: String {
        switch self {
        case .topLeading: return "Top Left"
        case .topCenter: return "Top Center"
        case .topTrailing: return "Top Right"
        case .centerLeading: return "Center Left"
        case .centerTrailing: return "Center Right"
        case .bottomLeading: return "Bottom Left"
        case .bottomCenter: return "Bottom Center"
        case .bottomTrailing: return "Bottom Right"
        }
    }

    var menuTitle: String {
        "\(arrowSymbol) \(displayName)"
    }

    var alignment: Alignment {
        switch self {
        case .topLeading: return .topLeading
        case .topCenter: return .top
        case .topTrailing: return .topTrailing
        case .centerLeading: return .leading
        case .centerTrailing: return .trailing
        case .bottomLeading: return .bottomLeading
        case .bottomCenter: return .bottom
        case .bottomTrailing: return .bottomTrailing
        }
    }
}

enum DisplaySpacing: String, CaseIterable, Codable, Identifiable {
    case compact = "Compact"
    case regular = "Regular"
    case large = "Large"

    var id: String { rawValue }

    var insetPoints: CGFloat {
        switch self {
        case .compact: return 20
        case .regular: return 34
        case .large: return 56
        }
    }
}

struct DisplayConfig: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var isEnabled: Bool
    var position: DisplayPosition
    var spacing: DisplaySpacing

    static func `default`(id: String, name: String) -> DisplayConfig {
        DisplayConfig(
            id: id,
            name: name,
            isEnabled: true,
            position: .bottomCenter,
            spacing: .regular
        )
    }
}

struct HotKeyOption: Identifiable, Hashable {
    let keyCode: UInt16
    let label: String
    var id: UInt16 { keyCode }

    static let allOptions: [HotKeyOption] = [
        HotKeyOption(keyCode: 0, label: "A"),
        HotKeyOption(keyCode: 11, label: "B"),
        HotKeyOption(keyCode: 8, label: "C"),
        HotKeyOption(keyCode: 2, label: "D"),
        HotKeyOption(keyCode: 14, label: "E"),
        HotKeyOption(keyCode: 3, label: "F"),
        HotKeyOption(keyCode: 5, label: "G"),
        HotKeyOption(keyCode: 4, label: "H"),
        HotKeyOption(keyCode: 34, label: "I"),
        HotKeyOption(keyCode: 38, label: "J"),
        HotKeyOption(keyCode: 40, label: "K"),
        HotKeyOption(keyCode: 37, label: "L"),
        HotKeyOption(keyCode: 46, label: "M"),
        HotKeyOption(keyCode: 45, label: "N"),
        HotKeyOption(keyCode: 31, label: "O"),
        HotKeyOption(keyCode: 35, label: "P"),
        HotKeyOption(keyCode: 12, label: "Q"),
        HotKeyOption(keyCode: 15, label: "R"),
        HotKeyOption(keyCode: 1, label: "S"),
        HotKeyOption(keyCode: 17, label: "T"),
        HotKeyOption(keyCode: 32, label: "U"),
        HotKeyOption(keyCode: 9, label: "V"),
        HotKeyOption(keyCode: 13, label: "W"),
        HotKeyOption(keyCode: 7, label: "X"),
        HotKeyOption(keyCode: 16, label: "Y"),
        HotKeyOption(keyCode: 6, label: "Z"),
    ]
}

struct HotKeyConfig: Codable, Equatable {
    var useShift: Bool = false
    var useControl: Bool = false
    var useOption: Bool = true
    var useCommand: Bool = true
    var keyCode: UInt16 = 40 // K

    var keyLabel: String {
        HotKeyOption.allOptions.first(where: { $0.keyCode == keyCode })?.label ?? "K"
    }

    var hasAnyModifier: Bool {
        useShift || useControl || useOption || useCommand
    }

    var formattedShortcut: String {
        var result = ""
        if useShift { result += "⇧" }
        if useControl { result += "⌃" }
        if useOption { result += "⌥" }
        if useCommand { result += "⌘" }
        result += keyLabel
        return result
    }
}

enum ModifierType: String, Codable, CaseIterable {
    case fn = "fn"
    case capsLock = "caps lock"
    case shift = "shift"
    case control = "control"
    case option = "option"
    case command = "command"

    var sfSymbolName: String? {
        switch self {
        case .fn: return "globe"
        case .capsLock: return "capslock"
        case .shift: return "shift"
        case .control: return "control"
        case .option: return "option"
        case .command: return "command"
        }
    }
}

enum KeyColorGroup: String, Codable, CaseIterable, Identifiable {
    case character = "Key"
    case modifier = "Modifier"
    case escape = "Escape"
    case action = "Action"
    case space = "Space"
    case navigation = "Navigation"
    case function = "Function"

    var id: String { rawValue }
}

enum KeyTokenCategory: Equatable {
    case modifier(ModifierType)
    case character, escape, tab, returnKey, delete, space
    case horizontalArrow, verticalArrow, navigation, utility, function

    var colorGroup: KeyColorGroup {
        switch self {
        case .character: return .character
        case .modifier: return .modifier
        case .escape: return .escape
        case .tab, .returnKey, .delete, .utility: return .action
        case .space: return .space
        case .horizontalArrow, .verticalArrow, .navigation: return .navigation
        case .function: return .function
        }
    }
}

struct KeyToken: Identifiable, Equatable {
    let id: String
    let category: KeyTokenCategory
    let label: String
    let sfSymbolName: String?
    var isPressed: Bool
    var isCapsLockActive = false

    var colorGroup: KeyColorGroup { category.colorGroup }
    var isModifierStyle: Bool { colorGroup == .modifier }
    var isEscapeStyle: Bool { category == .escape }

    static func modifier(_ type: ModifierType, isPressed: Bool = true, isCapsLockActive: Bool = false) -> KeyToken {
        KeyToken(
            id: "mod-\(type.rawValue)", category: .modifier(type), label: type.rawValue,
            sfSymbolName: type.sfSymbolName, isPressed: isPressed, isCapsLockActive: isCapsLockActive
        )
    }

    static func escape(isPressed: Bool = true) -> KeyToken {
        KeyToken(id: "key-escape", category: .escape, label: "escape", sfSymbolName: "escape", isPressed: isPressed)
    }

    static func character(_ text: String, keyCode: UInt16 = 0, isPressed: Bool = true) -> KeyToken {
        KeyToken(id: "char-\(keyCode)", category: .character, label: text, sfSymbolName: nil, isPressed: isPressed)
    }
}

struct KeystrokeSequence: Identifiable, Equatable {
    let id: UUID
    var keys: [KeyToken]
    var updatedAt: Date

    init(id: UUID = UUID(), keys: [KeyToken], updatedAt: Date = Date()) {
        self.id = id
        self.keys = keys
        self.updatedAt = updatedAt
    }

    static let sampleCommandOptionA = KeystrokeSequence(keys: [
        .modifier(.command, isPressed: false),
        .modifier(.option, isPressed: false),
        .character("A", keyCode: 0, isPressed: false)
    ])

    static let sampleCapsShiftX = KeystrokeSequence(keys: [
        .modifier(.capsLock, isPressed: false, isCapsLockActive: true),
        .modifier(.shift, isPressed: false),
        .character("X", keyCode: 7, isPressed: false)
    ])
}
