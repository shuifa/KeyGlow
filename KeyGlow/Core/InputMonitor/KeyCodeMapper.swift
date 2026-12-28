import Carbon.HIToolbox
import Foundation

enum KeyCodeMapper {
    @MainActor
    static func token(for keyCode: UInt16, isPressed: Bool = true) -> KeyToken {
        switch Int(keyCode) {
        case kVK_Escape:
            return .escape(isPressed: isPressed)
        case kVK_Return:
            return .special(id: "key-return", label: "return", sfSymbol: "return", widthMultiplier: 1.60, colorGroup: .action, isPressed: isPressed)
        case kVK_ANSI_KeypadEnter:
            return .special(id: "key-enter", label: "enter", sfSymbol: "return", widthMultiplier: 1.60, colorGroup: .action, isPressed: isPressed)
        case kVK_Tab:
            return .special(id: "key-tab", label: "tab", sfSymbol: "arrow.right.to.line", widthMultiplier: 1.60, colorGroup: .action, isPressed: isPressed)
        case kVK_Space:
            return .special(id: "key-space", label: "space", widthMultiplier: 3.42, colorGroup: .space, isPressed: isPressed)
        case kVK_Delete:
            return .special(id: "key-backspace", label: "backspace", sfSymbol: "delete.left", widthMultiplier: 1.73, colorGroup: .action, isPressed: isPressed)
        case kVK_ForwardDelete:
            return .special(id: "key-fwd-delete", label: "delete", sfSymbol: "delete.right", widthMultiplier: 1.60, colorGroup: .action, isPressed: isPressed)
        case kVK_ANSI_KeypadClear:
            return .special(id: "key-clear", label: "clear", sfSymbol: "xmark.rectangle", widthMultiplier: 1.50, colorGroup: .action, isPressed: isPressed)
        case kVK_LeftArrow:
            return .special(id: "key-left", label: "", sfSymbol: "arrow.left", widthMultiplier: 1.0, colorGroup: .navigation, isPressed: isPressed)
        case kVK_RightArrow:
            return .special(id: "key-right", label: "", sfSymbol: "arrow.right", widthMultiplier: 1.0, colorGroup: .navigation, isPressed: isPressed)
        case kVK_DownArrow:
            return .special(id: "key-down", label: "", sfSymbol: "arrow.down", widthMultiplier: 1.0, colorGroup: .navigation, isPressed: isPressed)
        case kVK_UpArrow:
            return .special(id: "key-up", label: "", sfSymbol: "arrow.up", widthMultiplier: 1.0, colorGroup: .navigation, isPressed: isPressed)
        case kVK_Home:
            return .special(id: "key-home", label: "home", sfSymbol: "arrow.up.to.line", widthMultiplier: 1.05, colorGroup: .navigation, isPressed: isPressed)
        case kVK_End:
            return .special(id: "key-end", label: "end", sfSymbol: "arrow.down.to.line", widthMultiplier: 1.05, colorGroup: .navigation, isPressed: isPressed)
        case kVK_PageUp:
            return .special(id: "key-pageup", label: "page up", sfSymbol: "arrow.up", widthMultiplier: 1.36, colorGroup: .navigation, isPressed: isPressed)
        case kVK_PageDown:
            return .special(id: "key-pagedown", label: "page down", sfSymbol: "arrow.down", widthMultiplier: 1.36, colorGroup: .navigation, isPressed: isPressed)
        case kVK_Help:
            return .special(id: "key-help", label: "help", sfSymbol: "questionmark.circle", widthMultiplier: 1.45, colorGroup: .navigation, isPressed: isPressed)
        case kVK_F1: return .character("F1", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F2: return .character("F2", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F3, 160:
            return .special(id: "key-mission-control", label: "mission control", sfSymbol: "macwindow.on.rectangle", widthMultiplier: 2.38, colorGroup: .function, isPressed: isPressed)
        case kVK_F4, 131:
            return .special(id: "key-launchpad", label: "launch pad", sfSymbol: "square.grid.3x3", widthMultiplier: 1.80, colorGroup: .function, isPressed: isPressed)
        case kVK_F5: return .character("F5", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F6: return .character("F6", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F7: return .character("F7", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F8: return .character("F8", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F9: return .character("F9", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F10: return .character("F10", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F11: return .character("F11", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F12: return .character("F12", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F13: return .character("F13", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F14: return .character("F14", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F15: return .character("F15", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F16: return .character("F16", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F17: return .character("F17", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F18: return .character("F18", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F19: return .character("F19", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case kVK_F20: return .character("F20", keyCode: keyCode, colorGroup: .function, isPressed: isPressed)
        case 144:
            return .special(id: "key-bright-up", label: "brightness", sfSymbol: "sun.max", widthMultiplier: 1.80, colorGroup: .function, isPressed: isPressed)
        case 145:
            return .special(id: "key-bright-down", label: "brightness", sfSymbol: "sun.min", widthMultiplier: 1.80, colorGroup: .function, isPressed: isPressed)
        case 176:
            return .special(id: "key-dictation", label: "dictation", sfSymbol: "mic", widthMultiplier: 1.70, colorGroup: .function, isPressed: isPressed)
        case 177:
            return .special(id: "key-spotlight", label: "spotlight", sfSymbol: "magnifyingglass", widthMultiplier: 1.75, colorGroup: .function, isPressed: isPressed)
        case 178:
            return .special(id: "key-focus", label: "focus", sfSymbol: "moon", widthMultiplier: 1.50, colorGroup: .function, isPressed: isPressed)
        case kVK_VolumeUp:
            return .special(id: "key-vol-up", label: "volume up", sfSymbol: "speaker.wave.3", widthMultiplier: 1.80, colorGroup: .function, isPressed: isPressed)
        case kVK_VolumeDown:
            return .special(id: "key-vol-down", label: "volume down", sfSymbol: "speaker.wave.1", widthMultiplier: 1.95, colorGroup: .function, isPressed: isPressed)
        case kVK_Mute:
            return .special(id: "key-mute", label: "mute", sfSymbol: "speaker.slash", widthMultiplier: 1.60, colorGroup: .function, isPressed: isPressed)
        default:
            let charString = translateKeyCode(keyCode) ?? fallbackLabel(for: keyCode)
            return .character(charString, keyCode: keyCode, isPressed: isPressed)
        }
    }

    @MainActor
    static func translateKeyCode(_ keyCode: UInt16) -> String? {
        guard let inputSource = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(),
              let rawLayoutData = TISGetInputSourceProperty(inputSource, kTISPropertyUnicodeKeyLayoutData) else {
            return nil
        }

        let layoutData = unsafeBitCast(rawLayoutData, to: CFData.self)
        guard let bytePtr = CFDataGetBytePtr(layoutData) else { return nil }
        let keyboardLayout = UnsafeRawPointer(bytePtr).assumingMemoryBound(to: UCKeyboardLayout.self)

        var deadKeyState: UInt32 = 0
        var length = 0
        var chars = [UniChar](repeating: 0, count: 4)

        let status = UCKeyTranslate(
            keyboardLayout,
            keyCode,
            UInt16(kUCKeyActionDisplay),
            0,
            UInt32(LMGetKbdType()),
            OptionBits(kUCKeyTranslateNoDeadKeysBit),
            &deadKeyState,
            chars.count,
            &length,
            &chars
        )

        guard status == noErr, length > 0 else { return nil }
        let result = String(utf16CodeUnits: chars, count: length)
            .trimmingCharacters(in: .controlCharacters)
        guard !result.isEmpty else { return nil }
        return result.uppercased()
    }

    static func fallbackLabel(for keyCode: UInt16) -> String {
        switch Int(keyCode) {
        case kVK_ANSI_A: return "A"
        case kVK_ANSI_B: return "B"
        case kVK_ANSI_C: return "C"
        case kVK_ANSI_D: return "D"
        case kVK_ANSI_E: return "E"
        case kVK_ANSI_F: return "F"
        case kVK_ANSI_G: return "G"
        case kVK_ANSI_H: return "H"
        case kVK_ANSI_I: return "I"
        case kVK_ANSI_J: return "J"
        case kVK_ANSI_K: return "K"
        case kVK_ANSI_L: return "L"
        case kVK_ANSI_M: return "M"
        case kVK_ANSI_N: return "N"
        case kVK_ANSI_O: return "O"
        case kVK_ANSI_P: return "P"
        case kVK_ANSI_Q: return "Q"
        case kVK_ANSI_R: return "R"
        case kVK_ANSI_S: return "S"
        case kVK_ANSI_T: return "T"
        case kVK_ANSI_U: return "U"
        case kVK_ANSI_V: return "V"
        case kVK_ANSI_W: return "W"
        case kVK_ANSI_X: return "X"
        case kVK_ANSI_Y: return "Y"
        case kVK_ANSI_Z: return "Z"
        case kVK_ANSI_0, kVK_ANSI_Keypad0: return "0"
        case kVK_ANSI_1, kVK_ANSI_Keypad1: return "1"
        case kVK_ANSI_2, kVK_ANSI_Keypad2: return "2"
        case kVK_ANSI_3, kVK_ANSI_Keypad3: return "3"
        case kVK_ANSI_4, kVK_ANSI_Keypad4: return "4"
        case kVK_ANSI_5, kVK_ANSI_Keypad5: return "5"
        case kVK_ANSI_6, kVK_ANSI_Keypad6: return "6"
        case kVK_ANSI_7, kVK_ANSI_Keypad7: return "7"
        case kVK_ANSI_8, kVK_ANSI_Keypad8: return "8"
        case kVK_ANSI_9, kVK_ANSI_Keypad9: return "9"
        case kVK_ANSI_Minus, kVK_ANSI_KeypadMinus: return "-"
        case kVK_ANSI_Equal, kVK_ANSI_KeypadEquals: return "="
        case kVK_ANSI_LeftBracket: return "["
        case kVK_ANSI_RightBracket: return "]"
        case kVK_ANSI_Backslash: return "\\"
        case kVK_ANSI_Semicolon: return ";"
        case kVK_ANSI_Quote: return "'"
        case kVK_ANSI_Comma: return ","
        case kVK_ANSI_Period, kVK_ANSI_KeypadDecimal: return "."
        case kVK_ANSI_Slash, kVK_ANSI_KeypadDivide: return "/"
        case kVK_ANSI_Grave: return "`"
        case kVK_ANSI_KeypadMultiply: return "*"
        case kVK_ANSI_KeypadPlus: return "+"
        default: return "?"
        }
    }

    static func token(forSystemKeyType keyType: Int, isPressed: Bool = true) -> KeyToken? {
        switch keyType {
        case 0: // NX_KEYTYPE_SOUND_UP
            return .special(id: "sys-vol-up", label: "volume up", sfSymbol: "speaker.wave.3", widthMultiplier: 1.80, colorGroup: .function, isPressed: isPressed)
        case 1: // NX_KEYTYPE_SOUND_DOWN
            return .special(id: "sys-vol-down", label: "volume down", sfSymbol: "speaker.wave.1", widthMultiplier: 1.95, colorGroup: .function, isPressed: isPressed)
        case 2: // NX_KEYTYPE_BRIGHTNESS_UP
            return .special(id: "sys-bright-up", label: "brightness", sfSymbol: "sun.max", widthMultiplier: 1.80, colorGroup: .function, isPressed: isPressed)
        case 3: // NX_KEYTYPE_BRIGHTNESS_DOWN
            return .special(id: "sys-bright-down", label: "brightness", sfSymbol: "sun.min", widthMultiplier: 1.80, colorGroup: .function, isPressed: isPressed)
        case 7: // NX_KEYTYPE_MUTE
            return .special(id: "sys-mute", label: "mute", sfSymbol: "speaker.slash", widthMultiplier: 1.60, colorGroup: .function, isPressed: isPressed)
        case 16: // NX_KEYTYPE_PLAY
            return .special(id: "sys-play", label: "play", sfSymbol: "playpause", widthMultiplier: 1.60, colorGroup: .function, isPressed: isPressed)
        case 17: // NX_KEYTYPE_NEXT
            return .special(id: "sys-next", label: "next", sfSymbol: "forward", widthMultiplier: 1.60, colorGroup: .function, isPressed: isPressed)
        case 18: // NX_KEYTYPE_PREVIOUS
            return .special(id: "sys-prev", label: "previous", sfSymbol: "backward", widthMultiplier: 1.65, colorGroup: .function, isPressed: isPressed)
        case 21: // NX_KEYTYPE_ILLUMINATION_UP
            return .special(id: "sys-kbd-up", label: "keyboard", sfSymbol: "light.max", widthMultiplier: 1.75, colorGroup: .function, isPressed: isPressed)
        case 22: // NX_KEYTYPE_ILLUMINATION_DOWN
            return .special(id: "sys-kbd-down", label: "keyboard", sfSymbol: "light.min", widthMultiplier: 1.75, colorGroup: .function, isPressed: isPressed)
        default:
            return nil
        }
    }
}
