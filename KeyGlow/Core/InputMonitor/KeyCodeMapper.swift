import Carbon.HIToolbox
import Foundation

enum KeyCodeMapper {
    @MainActor
    static func token(for keyCode: UInt16, isPressed: Bool = true) -> KeyToken {
        func function(_ label: String) -> KeyToken {
            KeyToken(id: "key-\(keyCode)", category: .function, label: label, sfSymbolName: nil, isPressed: isPressed)
        }

        switch Int(keyCode) {
        case kVK_Escape:
            return .escape(isPressed: isPressed)
        case kVK_Return:
            return KeyToken(id: "key-return", category: .returnKey, label: "return", sfSymbolName: "return", isPressed: isPressed)
        case kVK_ANSI_KeypadEnter:
            return KeyToken(id: "key-enter", category: .returnKey, label: "enter", sfSymbolName: "return", isPressed: isPressed)
        case kVK_Tab:
            return KeyToken(id: "key-tab", category: .tab, label: "tab", sfSymbolName: "arrow.right.to.line", isPressed: isPressed)
        case kVK_Space:
            return KeyToken(id: "key-space", category: .space, label: "space", sfSymbolName: nil, isPressed: isPressed)
        case kVK_Delete:
            return KeyToken(id: "key-backspace", category: .delete, label: "delete", sfSymbolName: "delete.left", isPressed: isPressed)
        case kVK_ForwardDelete:
            return KeyToken(id: "key-fwd-delete", category: .utility, label: "delete", sfSymbolName: "delete.right", isPressed: isPressed)
        case kVK_ANSI_KeypadClear:
            return KeyToken(id: "key-clear", category: .utility, label: "clear", sfSymbolName: "xmark.rectangle", isPressed: isPressed)
        case kVK_LeftArrow:
            return KeyToken(id: "key-left", category: .horizontalArrow, label: "", sfSymbolName: "arrow.left", isPressed: isPressed)
        case kVK_RightArrow:
            return KeyToken(id: "key-right", category: .horizontalArrow, label: "", sfSymbolName: "arrow.right", isPressed: isPressed)
        case kVK_DownArrow:
            return KeyToken(id: "key-down", category: .verticalArrow, label: "", sfSymbolName: "arrow.down", isPressed: isPressed)
        case kVK_UpArrow:
            return KeyToken(id: "key-up", category: .verticalArrow, label: "", sfSymbolName: "arrow.up", isPressed: isPressed)
        case kVK_Home:
            return KeyToken(id: "key-home", category: .navigation, label: "home", sfSymbolName: "arrow.up.to.line", isPressed: isPressed)
        case kVK_End:
            return KeyToken(id: "key-end", category: .navigation, label: "end", sfSymbolName: "arrow.down.to.line", isPressed: isPressed)
        case kVK_PageUp:
            return KeyToken(id: "key-pageup", category: .navigation, label: "page up", sfSymbolName: "arrow.up", isPressed: isPressed)
        case kVK_PageDown:
            return KeyToken(id: "key-pagedown", category: .navigation, label: "page down", sfSymbolName: "arrow.down", isPressed: isPressed)
        case kVK_Help:
            return KeyToken(id: "key-help", category: .navigation, label: "help", sfSymbolName: "questionmark.circle", isPressed: isPressed)
        case kVK_F1: return function("F1")
        case kVK_F2: return function("F2")
        case kVK_F3, 160:
            return KeyToken(id: "key-mission-control", category: .function, label: "mission control", sfSymbolName: "rectangle.on.rectangle", isPressed: isPressed)
        case kVK_F4, 131:
            return KeyToken(id: "key-launchpad", category: .function, label: "launch pad", sfSymbolName: "square.grid.3x3", isPressed: isPressed)
        case kVK_F5: return function("F5")
        case kVK_F6: return function("F6")
        case kVK_F7: return function("F7")
        case kVK_F8: return function("F8")
        case kVK_F9: return function("F9")
        case kVK_F10: return function("F10")
        case kVK_F11: return function("F11")
        case kVK_F12: return function("F12")
        case kVK_F13: return function("F13")
        case kVK_F14: return function("F14")
        case kVK_F15: return function("F15")
        case kVK_F16: return function("F16")
        case kVK_F17: return function("F17")
        case kVK_F18: return function("F18")
        case kVK_F19: return function("F19")
        case kVK_F20: return function("F20")
        case 144:
            return KeyToken(id: "key-bright-up", category: .function, label: "brightness", sfSymbolName: "sun.max", isPressed: isPressed)
        case 145:
            return KeyToken(id: "key-bright-down", category: .function, label: "brightness", sfSymbolName: "sun.min", isPressed: isPressed)
        case 176:
            return KeyToken(id: "key-dictation", category: .function, label: "dictation", sfSymbolName: "mic", isPressed: isPressed)
        case 177:
            return KeyToken(id: "key-spotlight", category: .function, label: "spotlight", sfSymbolName: "magnifyingglass", isPressed: isPressed)
        case 178:
            return KeyToken(id: "key-focus", category: .function, label: "focus", sfSymbolName: "moon", isPressed: isPressed)
        case kVK_VolumeUp:
            return KeyToken(id: "key-vol-up", category: .function, label: "volume up", sfSymbolName: "speaker.wave.3", isPressed: isPressed)
        case kVK_VolumeDown:
            return KeyToken(id: "key-vol-down", category: .function, label: "volume down", sfSymbolName: "speaker.wave.1", isPressed: isPressed)
        case kVK_Mute:
            return KeyToken(id: "key-mute", category: .function, label: "mute", sfSymbolName: "speaker.slash", isPressed: isPressed)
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
            return KeyToken(id: "sys-vol-up", category: .function, label: "volume up", sfSymbolName: "speaker.wave.3", isPressed: isPressed)
        case 1: // NX_KEYTYPE_SOUND_DOWN
            return KeyToken(id: "sys-vol-down", category: .function, label: "volume down", sfSymbolName: "speaker.wave.1", isPressed: isPressed)
        case 2: // NX_KEYTYPE_BRIGHTNESS_UP
            return KeyToken(id: "sys-bright-up", category: .function, label: "brightness", sfSymbolName: "sun.max", isPressed: isPressed)
        case 3: // NX_KEYTYPE_BRIGHTNESS_DOWN
            return KeyToken(id: "sys-bright-down", category: .function, label: "brightness", sfSymbolName: "sun.min", isPressed: isPressed)
        case 7: // NX_KEYTYPE_MUTE
            return KeyToken(id: "sys-mute", category: .function, label: "mute", sfSymbolName: "speaker.slash", isPressed: isPressed)
        case 16: // NX_KEYTYPE_PLAY
            return KeyToken(id: "sys-play", category: .function, label: "play", sfSymbolName: "playpause", isPressed: isPressed)
        case 17: // NX_KEYTYPE_NEXT
            return KeyToken(id: "sys-next", category: .function, label: "next", sfSymbolName: "forward", isPressed: isPressed)
        case 18: // NX_KEYTYPE_PREVIOUS
            return KeyToken(id: "sys-prev", category: .function, label: "previous", sfSymbolName: "backward", isPressed: isPressed)
        case 21: // NX_KEYTYPE_ILLUMINATION_UP
            return KeyToken(id: "sys-kbd-up", category: .function, label: "keyboard", sfSymbolName: "light.max", isPressed: isPressed)
        case 22: // NX_KEYTYPE_ILLUMINATION_DOWN
            return KeyToken(id: "sys-kbd-down", category: .function, label: "keyboard", sfSymbolName: "light.min", isPressed: isPressed)
        default:
            return nil
        }
    }
}
