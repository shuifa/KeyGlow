import AppKit
import Carbon.HIToolbox
import Foundation
import SwiftUI
import Testing
@testable import KeyGlow

@MainActor
struct KeyGlowTests {
    @Test func paletteCoversAllThemesAndBorders() {
        for color in KeyThemeColor.allCases {
            let swatch = KeyThemePalette.swatch(for: color)
            #expect(swatch.innerHighlightOpacity > 0)
        }
        for border in BorderThemeColor.allCases {
            let swatch = KeyThemePalette.borderSwatch(for: border)
            switch border {
            case .liquidGlass:
                #expect(swatch.surfaceStyle == .liquidGlass)
            case .transparent:
                #expect(swatch.surfaceStyle == .transparent)
                #expect(swatch.background == .clear)
                #expect(swatch.edgeHighlight == .clear)
            case .black, .space, .agateGray, .white:
                #expect(swatch.surfaceStyle == .solid)
            }
        }
    }

    @Test func settingsStoreDefaultsAndPersistence() throws {
        let suiteName = "com.shuifa.keyglow.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = SettingsStore(defaults: defaults)
        #expect(store.isEnabled == true)
        #expect(store.keyStyle == .skeuomorph)
        #expect(store.keySize == .medium)
        #expect(store.transition == .tick)
        #expect(store.displayDuration == 1.0)
        #expect(store.displayDurationLabel == "1 second")
        #expect(store.keyColor == .aluminium)
        #expect(store.modifierColor == .space)
        #expect(store.escapeColor == .accentColor)
        #expect(store.actionColor == .aluminium)
        #expect(store.spaceColor == .aluminium)
        #expect(store.navigationColor == .aluminium)
        #expect(store.functionColor == .aluminium)
        #expect(store.borderColor == .agateGray)

        store.borderColor = .liquidGlass
        #expect(SettingsStore(defaults: defaults).borderColor == .liquidGlass)

        store.transition = .glue
        store.borderColor = .transparent
        store.actionColor = .yellow
        store.spaceColor = .red
        store.navigationColor = .magenta
        store.functionColor = .blue
        store.durationIndex = 99 // clamps to max index
        #expect(store.durationIndex == SettingsStore.durationStops.count - 1)
        #expect(store.displayDuration == 2.5)

        let reloaded = SettingsStore(defaults: defaults)
        #expect(reloaded.transition == .glue)
        #expect(reloaded.borderColor == .transparent)
        #expect(reloaded.actionColor == .yellow)
        #expect(reloaded.spaceColor == .red)
        #expect(reloaded.navigationColor == .magenta)
        #expect(reloaded.functionColor == .blue)
        #expect(reloaded.durationIndex == SettingsStore.durationStops.count - 1)

        #expect(reloaded.colorPalette(for: KeyCodeMapper.token(for: UInt16(kVK_Space))) == KeyThemePalette.swatch(for: .red))
        #expect(reloaded.colorPalette(for: KeyCodeMapper.token(for: UInt16(kVK_Return))) == KeyThemePalette.swatch(for: .yellow))
        #expect(reloaded.colorPalette(for: KeyCodeMapper.token(for: UInt16(kVK_PageUp))) == KeyThemePalette.swatch(for: .magenta))
        #expect(reloaded.colorPalette(for: KeyCodeMapper.token(for: UInt16(kVK_F3))) == KeyThemePalette.swatch(for: .blue))
    }

    @Test func allSevenTransitionsPresent() {
        let names = KeyTransition.allCases.map(\.rawValue)
        #expect(names == ["Tick", "Jump", "Flip", "Snap", "Warp", "Boop", "Glue"])
    }

    @Test func ansiGeometryAndRigidTravel() {
        #expect(KeySize.allCases.map(\.baseHeight) == [44, 56, 64, 76])
        for size in KeySize.allCases {
            let unit = size.baseHeight
            func geometry(_ code: Int) -> KeycapGeometry {
                KeyCodeMapper.token(for: UInt16(code)).geometry(for: size)
            }
            let letter = KeyToken.character("A").geometry(for: size)
            #expect(letter.size == CGSize(width: unit, height: unit))
            #expect(KeyToken.character("SS").geometry(for: size) == letter)
            #expect(KeyToken.character("9").geometry(for: size) == letter)
            let shift = KeyToken.modifier(.shift).geometry(for: size)
            let caps = KeyToken.modifier(.capsLock).geometry(for: size)
            for modifier in [ModifierType.command, .option, .control, .fn] {
                #expect(shift.size.width > KeyToken.modifier(modifier).geometry(for: size).size.width * 1.4)
            }
            let tab = geometry(kVK_Tab), enter = geometry(kVK_Return), delete = geometry(kVK_Delete)
            #expect(tab.size.width < caps.size.width)
            #expect(delete.size.width > tab.size.width)
            #expect(enter.size.width > caps.size.width)
            #expect(enter.size.height == unit)
            #expect(geometry(kVK_Space).size.width == unit * 3.42)
            for code in [kVK_UpArrow, kVK_DownArrow] {
                #expect(geometry(code).size == CGSize(width: unit, height: unit / 2))
            }
            for code in [kVK_LeftArrow, kVK_RightArrow] {
                #expect(geometry(code).size == letter.size)
            }
            for key in [letter, caps, shift, tab, enter, delete, geometry(kVK_Space),
                        geometry(kVK_UpArrow), geometry(kVK_LeftArrow), geometry(kVK_F10)] {
                let up = key.face(pressed: false), down = key.face(pressed: true)
                #expect(up.size == down.size)
                #expect(up.width < key.size.width)
                #expect(up.minX == down.minX)
                #expect(up.minY < down.minY)
                #expect(down.maxY < key.size.height)
            }
        }
    }

    @Test func functionRowIgnoresLegendLength() throws {
        let codes = [kVK_F1, kVK_F2, kVK_F3, kVK_F4, kVK_F5, kVK_F6, kVK_F7, kVK_F8, kVK_F9, kVK_F10,
                     kVK_F11, kVK_F12, kVK_F13, kVK_F14, kVK_F15, kVK_F16, kVK_F17, kVK_F18, kVK_F19, kVK_F20,
                     kVK_VolumeUp, kVK_VolumeDown, kVK_Mute, 131, 144, 145, 160, 176, 177, 178]
        var tokens = codes.map { KeyCodeMapper.token(for: UInt16($0)) }
        for type in [0, 1, 2, 3, 7, 16, 17, 18, 21, 22] {
            tokens.append(try #require(KeyCodeMapper.token(forSystemKeyType: type)))
        }
        for token in tokens {
            if let symbol = token.sfSymbolName {
                #expect(NSImage(systemSymbolName: symbol, accessibilityDescription: nil) != nil)
            } else {
                #expect(token.label.hasPrefix("F") && token.label.count <= 3)
            }
        }
        for size in KeySize.allCases {
            let reference = tokens[0].geometry(for: size)
            #expect(reference.size.width == size.baseHeight)
            #expect(reference.size.height < size.baseHeight)
            #expect(reference.legend == .symbolOrShortText)
            for token in tokens {
                #expect(token.colorGroup == .function)
                #expect(token.geometry(for: size) == reference)
            }
        }
    }

    @Test func existingAppearancePreferencesLoadWithoutMigration() throws {
        let suite = "com.shuifa.keyglow.tests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("Flat", forKey: "keyglow.keyStyle")
        defaults.set("Large", forKey: "keyglow.keySize")
        defaults.set("Agate Gray", forKey: "keyglow.modifierColor")
        defaults.set("Accent Color", forKey: "keyglow.functionColor")
        defaults.set("Liquid Glass", forKey: "keyglow.borderColor")
        for transition in KeyTransition.allCases {
            defaults.set(transition.rawValue, forKey: "keyglow.transition")
            let store = SettingsStore(defaults: defaults)
            #expect(store.transition == transition)
            #expect(store.keyStyle == .flat)
            #expect(store.keySize == .large)
            #expect(store.modifierColor == .agateGray)
            #expect(store.functionColor == .accentColor)
            #expect(store.borderColor == .liquidGlass)
        }
    }

    @Test func hotKeyFormatting() {
        var hotKey = HotKeyConfig()
        #expect(hotKey.formattedShortcut == "⌥⌘K")

        hotKey.useShift = true
        hotKey.useControl = true
        hotKey.keyCode = 46 // M
        #expect(hotKey.formattedShortcut == "⇧⌃⌥⌘M")
    }

    @Test func keyCodeMappingForSpecialAndPrimaryKeys() {
        let esc = KeyCodeMapper.token(for: UInt16(kVK_Escape))
        #expect(esc.isEscapeStyle)
        #expect(esc.label == "escape")

        let space = KeyCodeMapper.token(for: UInt16(kVK_Space))
        #expect(space.label == "space")
        #expect(space.category == .space)

        let ret = KeyCodeMapper.token(for: UInt16(kVK_Return))
        #expect(ret.label == "return")
        #expect(ret.sfSymbolName == "return")

        let backspace = KeyCodeMapper.token(for: UInt16(kVK_Delete))
        #expect(backspace.label == "delete")
        #expect(backspace.sfSymbolName == "delete.left")

        let fwdDelete = KeyCodeMapper.token(for: UInt16(kVK_ForwardDelete))
        #expect(fwdDelete.label == "delete")
        #expect(fwdDelete.sfSymbolName == "delete.right")

        let brightness = KeyCodeMapper.token(forSystemKeyType: 2)
        #expect(brightness?.label == "brightness")
        #expect(brightness?.sfSymbolName == "sun.max")
        #expect(brightness?.colorGroup == .function)

        let hwMissionControl = KeyCodeMapper.token(for: 160)
        #expect(hwMissionControl.label == "mission control")
        #expect(hwMissionControl.colorGroup == .function)

        let hwLaunchpad = KeyCodeMapper.token(for: 131)
        #expect(hwLaunchpad.label == "launch pad")
        #expect(hwLaunchpad.colorGroup == .function)

        let spotlight = KeyCodeMapper.token(for: 177)
        #expect(spotlight.label == "spotlight")
        #expect(spotlight.colorGroup == .function)

        let f1 = KeyCodeMapper.token(for: UInt16(kVK_F1))
        #expect(f1.colorGroup == .function)

        let spaceToken = KeyCodeMapper.token(for: UInt16(kVK_Space))
        #expect(spaceToken.colorGroup == .space)

        let left = KeyCodeMapper.token(for: UInt16(kVK_LeftArrow))
        #expect(left.sfSymbolName == "arrow.left")
        #expect(left.colorGroup == .navigation)

        let letterA = KeyCodeMapper.token(for: UInt16(kVK_ANSI_A))
        #expect(letterA.label == "A")
        #expect(letterA.colorGroup == .character)
    }

    @Test func displayPositionsCoverAllEightAnchors() {
        #expect(DisplayPosition.allCases.count == 8)
        #expect(DisplayPosition.topCenter.menuTitle == "↑ Top Center")
        #expect(DisplayPosition.topTrailing.menuTitle == "↗ Top Right")
        #expect(DisplayPosition.bottomLeading.menuTitle == "↙ Bottom Left")
        #expect(DisplayPosition.bottomTrailing.menuTitle == "↘ Bottom Right")
        #expect(DisplayPosition.bottomLeading.alignment == .bottomLeading)
        #expect(DisplayPosition.bottomTrailing.alignment == .bottomTrailing)
    }
}
