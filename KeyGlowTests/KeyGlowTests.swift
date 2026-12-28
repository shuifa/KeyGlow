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

    @Test func keycapWidthProportionsMatchSpec() {
        #expect(ModifierType.capsLock.widthMultiplier > 2.0)
        #expect(ModifierType.command.widthMultiplier == ModifierType.option.widthMultiplier)
        #expect(ModifierType.option.widthMultiplier == ModifierType.control.widthMultiplier)
        #expect(ModifierType.control.widthMultiplier == ModifierType.shift.widthMultiplier)

        let space = KeyCodeMapper.token(for: UInt16(kVK_Space))
        #expect(space.widthMultiplier >= 3.4)

        let missionControl = KeyCodeMapper.token(for: UInt16(kVK_F3))
        let launchPad = KeyCodeMapper.token(for: UInt16(kVK_F4))
        #expect(missionControl.widthMultiplier > launchPad.widthMultiplier)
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
        #expect(space.widthMultiplier > 2.0)

        let ret = KeyCodeMapper.token(for: UInt16(kVK_Return))
        #expect(ret.label == "return")
        #expect(ret.sfSymbolName == "return")

        let backspace = KeyCodeMapper.token(for: UInt16(kVK_Delete))
        #expect(backspace.label == "backspace")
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
