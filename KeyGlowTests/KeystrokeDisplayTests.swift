import Foundation
import Testing
@testable import KeyGlow

@MainActor
struct KeystrokeDisplayTests {
    @Test func tapHoldRepeatAndTimeout() throws {
        var display = KeystrokeDisplayState()
        let a = KeyToken.character("A")
        display.press(.keyboard(0), token: a, modifiers: [])
        let held = try #require(display.sequence)
        #expect(display.dismissalID == nil)
        display.press(.keyboard(0), token: a, modifiers: [], isRepeat: true)
        #expect(display.sequence == held)
        #expect(display.dismissalID == nil)
        display.release(.keyboard(0))
        #expect(display.sequence?.keys.last?.isPressed == false)
        let timeout = try #require(display.dismissalID)
        display.dismiss(ifCurrent: timeout)
        #expect(display.sequence == nil)
        display.press(.keyboard(0), token: a, modifiers: [])
        #expect(display.sequence?.id != held.id)
    }

    @Test func rapidReplacementIgnoresOldReleasesAndTimeouts() throws {
        var display = KeystrokeDisplayState()
        display.press(.keyboard(0), token: .character("A"), modifiers: [])
        let tray = try #require(display.sequence?.id)
        display.release(.keyboard(0))
        let old = try #require(display.dismissalID)
        display.press(.keyboard(11), token: .character("B", keyCode: 11), modifiers: [])
        let c = KeyToken.character("C", keyCode: 8)
        display.press(.keyboard(8), token: c, modifiers: [])
        display.press(.keyboard(11), token: .character("B", keyCode: 11), modifiers: [], isRepeat: true)
        display.release(.keyboard(11))
        display.release(.system(8))
        display.dismiss(ifCurrent: old)
        #expect(display.sequence?.id == tray)
        #expect(display.sequence?.keys == [c])
        #expect(display.dismissalID == nil)
        display.release(.keyboard(8))
        let latest = try #require(display.dismissalID)
        display.dismiss(ifCurrent: old)
        #expect(display.dismissalID == latest)
        display.dismiss(ifCurrent: latest)
        #expect(display.sequence == nil)
    }

    @Test func heldCommandSurvivesCopyPasteAndEitherReleaseOrder() throws {
        var display = KeystrokeDisplayState()
        let command = KeyToken.modifier(.command)
        display.updateModifiers([command])
        let tray = try #require(display.sequence?.id)
        display.press(.keyboard(8), token: .character("C", keyCode: 8), modifiers: [command])
        display.release(.keyboard(8))
        #expect(display.dismissalID == nil)
        let v = KeyToken.character("V", keyCode: 9)
        display.press(.keyboard(9), token: v, modifiers: [command])
        #expect(display.sequence?.id == tray)
        #expect(display.sequence?.keys == [command, v])
        display.updateModifiers([])
        #expect(display.sequence?.keys.first?.isPressed == false)
        #expect(display.sequence?.keys.last == v)
        #expect(display.dismissalID == nil)
        display.release(.keyboard(9))
        #expect(display.dismissalID != nil)
    }

    @Test func modifierOnlyChordAndRepressCancelOldTimeout() throws {
        var display = KeystrokeDisplayState()
        let command = KeyToken.modifier(.command)
        let shift = KeyToken.modifier(.shift)
        let caps = KeyToken.modifier(.capsLock, isPressed: false, isCapsLockActive: true)
        display.updateModifiers([caps], mode: .modifiersOnly)
        #expect(display.sequence == nil)
        display.updateModifiers([command])
        display.updateModifiers([command, shift])
        #expect(display.dismissalID == nil)
        display.updateModifiers([])
        let timeout = try #require(display.dismissalID)
        display.updateModifiers([command])
        display.dismiss(ifCurrent: timeout)
        #expect(display.sequence?.keys == [command])
        #expect(display.dismissalID == nil)
    }

    @Test func systemKeysAndCapsLockDoNotPinTheTray() throws {
        var display = KeystrokeDisplayState()
        let caps = KeyToken.modifier(.capsLock, isPressed: false, isCapsLockActive: true)
        display.updateModifiers([caps])
        let timeout = try #require(display.dismissalID)
        let volume = try #require(KeyCodeMapper.token(forSystemKeyType: 0))
        display.press(.system(0), token: volume, modifiers: [caps])
        display.release(.keyboard(0))
        display.press(.system(0), token: volume, modifiers: [caps], isRepeat: true)
        display.dismiss(ifCurrent: timeout)
        #expect(display.sequence?.keys == [caps, volume])
        #expect(display.dismissalID == nil)
        display.release(.system(0))
        #expect(display.dismissalID != nil)
        display.updateModifiers([])
        #expect(display.sequence?.keys.first?.isCapsLockActive == false)
    }
}
