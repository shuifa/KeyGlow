import AppKit
import Carbon.HIToolbox
import CoreGraphics
import Foundation

private struct RawKeyEvent: Sendable {
    enum Kind: Sendable {
        case keyDown
        case keyUp
        case flagsChanged
        case systemKeyDown
        case systemKeyUp
        case tapDisabled
    }

    let kind: Kind
    let keyCode: UInt16
    let flagsRaw: UInt64
    let isAutoRepeat: Bool
}

@MainActor
@Observable
final class KeyboardMonitorService {
    static let shared = KeyboardMonitorService()

    var currentSequence: KeystrokeSequence?
    var isTapActive: Bool = false

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var dismissWorkItem: DispatchWorkItem?
    private var secureCheckTimer: Timer?

    private var activeModifierOrder: [ModifierType] = []
    private var isCapsLockOn: Bool = false
    private var isFnDown: Bool = false
    private var pressedNonModifierKeyCode: UInt16?
    private var lastSequenceHadPrimaryKey: Bool = false

    private let settings: SettingsStore
    private let permissions: PermissionManager

    init(settings: SettingsStore? = nil, permissions: PermissionManager? = nil) {
        self.settings = settings ?? .shared
        self.permissions = permissions ?? .shared
        self.isCapsLockOn = NSEvent.modifierFlags.contains(.capsLock)
        startSecureInputWatcher()
    }

    func startIfPossible() {
        permissions.refreshStatus()
        guard permissions.hasInputMonitoringAccess else {
            stopTap()
            return
        }
        guard eventTap == nil else { return }

        let systemDefinedMask: CGEventMask = 1 << 14 // NSEvent.EventType.systemDefined
        let eventMask: CGEventMask =
            (1 << CGEventType.keyDown.rawValue) |
            (1 << CGEventType.keyUp.rawValue) |
            (1 << CGEventType.flagsChanged.rawValue) |
            systemDefinedMask

        let unmanagedSelf = Unmanaged.passUnretained(self).toOpaque()
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: eventMask,
            callback: keyGlowEventTapCallback,
            userInfo: unmanagedSelf
        ) else {
            isTapActive = false
            return
        }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        eventTap = tap
        runLoopSource = source
        isTapActive = true
    }

    func stopTap() {
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
            runLoopSource = nil
        }
        if let tap = eventTap {
            CFMachPortInvalidate(tap)
            eventTap = nil
        }
        isTapActive = false
    }

    func clearOverlay() {
        dismissWorkItem?.cancel()
        dismissWorkItem = nil
        currentSequence = nil
        pressedNonModifierKeyCode = nil
        lastSequenceHadPrimaryKey = false
    }

    fileprivate func handleRawEvent(_ raw: RawKeyEvent) {
        if raw.kind == .tapDisabled {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return
        }

        // Privacy Gate: Immediately suppress capture inside Secure Input (password fields)
        if SecureInputDetector.isSecureInputActive {
            clearOverlay()
            return
        }

        let flags = CGEventFlags(rawValue: raw.flagsRaw)

        // HotKey toggle works even when KeyGlow visualization is disabled
        if raw.kind == .keyDown, !raw.isAutoRepeat, matchesHotKey(keyCode: raw.keyCode, flags: flags) {
            settings.isEnabled.toggle()
            if !settings.isEnabled {
                clearOverlay()
            }
            return
        }

        guard settings.isEnabled else {
            if currentSequence != nil { clearOverlay() }
            return
        }

        switch raw.kind {
        case .flagsChanged:
            handleFlagsChanged(keyCode: raw.keyCode, flags: flags)
        case .keyDown:
            handleKeyDown(keyCode: raw.keyCode, flags: flags, isAutoRepeat: raw.isAutoRepeat)
        case .keyUp:
            handleKeyUp(keyCode: raw.keyCode)
        case .systemKeyDown:
            handleSystemKeyDown(keyType: Int(raw.keyCode), flags: flags, isAutoRepeat: raw.isAutoRepeat)
        case .systemKeyUp:
            handleSystemKeyUp(keyType: Int(raw.keyCode))
        case .tapDisabled:
            break
        }
    }

    private func handleFlagsChanged(keyCode: UInt16, flags: CGEventFlags) {
        isCapsLockOn = flags.contains(.maskAlphaShift)
        updateFnState(keyCode: keyCode, flags: flags)
        syncModifierOrder(with: flags)

        if activeModifierOrder.isEmpty && !isCapsLockOn {
            // Release animation on displayed modifiers, then start dismiss timer
            if var seq = currentSequence {
                for idx in seq.keys.indices where seq.keys[idx].isModifierStyle {
                    seq.keys[idx].isPressed = false
                }
                currentSequence = seq
                scheduleDismiss()
            }
            return
        }

        if activeModifierOrder.isEmpty && isCapsLockOn {
            // Caps Lock toggled ON by itself
            if settings.displayMode == .allKeystrokes {
                let capsToken = KeyToken.modifier(.capsLock, isPressed: false, isCapsLockActive: true)
                publishNewSequence(keys: [capsToken], hasPrimaryKey: false)
            } else {
                scheduleDismiss()
            }
            return
        }

        // At least one active modifier is pressed
        let tokens = buildModifierTokens()
        if let existing = currentSequence, !lastSequenceHadPrimaryKey {
            // Update modifier strip in-place if user is building a chord
            var updated = existing
            updated.keys = tokens
            updated.updatedAt = Date()
            currentSequence = updated
            cancelDismiss()
        } else {
            publishNewSequence(keys: tokens, hasPrimaryKey: false)
        }
    }

    private func handleKeyDown(keyCode: UInt16, flags: CGEventFlags, isAutoRepeat: Bool) {
        isCapsLockOn = flags.contains(.maskAlphaShift)
        if !flags.contains(.maskSecondaryFn) {
            isFnDown = false
        }
        syncModifierOrder(with: flags)

        let hasChordModifier = activeModifierOrder.contains { $0 != .capsLock }
        if settings.displayMode == .modifiersOnly && !hasChordModifier {
            return
        }

        let primaryToken = KeyCodeMapper.token(for: keyCode, isPressed: true)
        pressedNonModifierKeyCode = keyCode

        var tokens = buildModifierTokens()
        tokens.append(primaryToken)

        if isAutoRepeat, var existing = currentSequence, lastSequenceHadPrimaryKey {
            existing.keys = tokens
            existing.updatedAt = Date()
            currentSequence = existing
            scheduleDismiss()
            return
        }

        // If user keeps holding a modifier and rapidly taps another primary key, update primary key cleanly
        if hasChordModifier, var existing = currentSequence, lastSequenceHadPrimaryKey {
            existing.keys = tokens
            existing.updatedAt = Date()
            currentSequence = existing
            cancelDismiss()
            return
        }

        publishNewSequence(keys: tokens, hasPrimaryKey: true)
    }

    private func handleKeyUp(keyCode: UInt16) {
        if pressedNonModifierKeyCode == keyCode {
            pressedNonModifierKeyCode = nil
        }

        if var seq = currentSequence {
            for idx in seq.keys.indices {
                if case .character = seq.keys[idx].category, seq.keys[idx].id.hasPrefix("char-\(keyCode)-") {
                    seq.keys[idx].isPressed = false
                } else if !seq.keys[idx].isModifierStyle {
                    seq.keys[idx].isPressed = false
                }
            }
            currentSequence = seq
            let hasChordModifier = activeModifierOrder.contains { $0 != .capsLock }
            if hasChordModifier {
                cancelDismiss()
            } else {
                scheduleDismiss()
            }
        }
    }

    private func handleSystemKeyDown(keyType: Int, flags: CGEventFlags, isAutoRepeat: Bool) {
        isCapsLockOn = flags.contains(.maskAlphaShift)
        syncModifierOrder(with: flags)

        let hasChordModifier = activeModifierOrder.contains { $0 != .capsLock }
        if settings.displayMode == .modifiersOnly && !hasChordModifier {
            return
        }
        guard let sysToken = KeyCodeMapper.token(forSystemKeyType: keyType, isPressed: true) else {
            return
        }

        var tokens = buildModifierTokens()
        tokens.append(sysToken)

        if isAutoRepeat, var existing = currentSequence, lastSequenceHadPrimaryKey {
            existing.keys = tokens
            existing.updatedAt = Date()
            currentSequence = existing
            scheduleDismiss()
            return
        }

        publishNewSequence(keys: tokens, hasPrimaryKey: true)
    }

    private func handleSystemKeyUp(keyType: Int) {
        guard let sysToken = KeyCodeMapper.token(forSystemKeyType: keyType, isPressed: false),
              var seq = currentSequence else {
            return
        }
        for idx in seq.keys.indices where seq.keys[idx].id == sysToken.id {
            seq.keys[idx].isPressed = false
        }
        currentSequence = seq
        let hasChordModifier = activeModifierOrder.contains { $0 != .capsLock }
        if hasChordModifier {
            cancelDismiss()
        } else {
            scheduleDismiss()
        }
    }

    private func publishNewSequence(keys: [KeyToken], hasPrimaryKey: Bool) {
        lastSequenceHadPrimaryKey = hasPrimaryKey
        let sequence = KeystrokeSequence(keys: keys)
        currentSequence = sequence
        if hasPrimaryKey {
            scheduleDismiss()
        } else {
            cancelDismiss()
        }
    }

    private func updateFnState(keyCode: UInt16, flags: CGEventFlags) {
        let isFnPhysicalKey = Int(keyCode) == kVK_Function || keyCode == 179
        if isFnPhysicalKey {
            isFnDown = flags.contains(.maskSecondaryFn)
        } else if !flags.contains(.maskSecondaryFn) {
            isFnDown = false
        }
    }

    private func buildModifierTokens() -> [KeyToken] {
        var result: [KeyToken] = []
        if isCapsLockOn {
            result.append(.modifier(.capsLock, isPressed: activeModifierOrder.contains(.capsLock), isCapsLockActive: true))
        }
        for mod in activeModifierOrder where mod != .capsLock {
            result.append(.modifier(mod, isPressed: true, isCapsLockActive: false))
        }
        return result
    }

    private func syncModifierOrder(with flags: CGEventFlags) {
        let pressedNow = currentPressedModifiers(from: flags)
        activeModifierOrder.removeAll { !pressedNow.contains($0) }
        for mod in pressedNow where !activeModifierOrder.contains(mod) {
            activeModifierOrder.append(mod)
        }
    }

    private func currentPressedModifiers(from flags: CGEventFlags) -> [ModifierType] {
        var list: [ModifierType] = []
        if isFnDown && flags.contains(.maskSecondaryFn) { list.append(.fn) }
        if flags.contains(.maskCommand) { list.append(.command) }
        if flags.contains(.maskAlternate) { list.append(.option) }
        if flags.contains(.maskControl) { list.append(.control) }
        if flags.contains(.maskShift) { list.append(.shift) }
        return list
    }

    private func matchesHotKey(keyCode: UInt16, flags: CGEventFlags) -> Bool {
        let hotKey = settings.hotKey
        guard hotKey.hasAnyModifier else { return false }
        guard keyCode == hotKey.keyCode else { return false }
        return flags.contains(.maskShift) == hotKey.useShift
            && flags.contains(.maskControl) == hotKey.useControl
            && flags.contains(.maskAlternate) == hotKey.useOption
            && flags.contains(.maskCommand) == hotKey.useCommand
    }

    private func cancelDismiss() {
        dismissWorkItem?.cancel()
        dismissWorkItem = nil
    }

    private func scheduleDismiss() {
        cancelDismiss()
        let item = DispatchWorkItem { [weak self] in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.currentSequence = nil
                self.lastSequenceHadPrimaryKey = false
            }
        }
        dismissWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + settings.displayDuration, execute: item)
    }

    private func startSecureInputWatcher() {
        secureCheckTimer?.invalidate()
        secureCheckTimer = Timer.scheduledTimer(withTimeInterval: 0.35, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                if SecureInputDetector.isSecureInputActive {
                    self.clearOverlay()
                } else if self.permissions.hasInputMonitoringAccess && self.eventTap == nil {
                    self.startIfPossible()
                }
            }
        }
    }
}

private nonisolated func keyGlowEventTapCallback(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    guard let userInfo else { return Unmanaged.passUnretained(event) }
    let service = Unmanaged<KeyboardMonitorService>.fromOpaque(userInfo).takeUnretainedValue()

    if type.rawValue == 14 {
        if let nsEvent = NSEvent(cgEvent: event), nsEvent.subtype.rawValue == 8 {
            let data1 = nsEvent.data1
            let sysKeyCode = (data1 & 0xFFFF0000) >> 16
            let sysFlags = data1 & 0x0000FFFF
            let keyState = (sysFlags & 0xFF00) >> 8
            if keyState == 0x0A || keyState == 0x0B {
                let rawEvent = RawKeyEvent(
                    kind: keyState == 0x0A ? .systemKeyDown : .systemKeyUp,
                    keyCode: UInt16(sysKeyCode),
                    flagsRaw: event.flags.rawValue,
                    isAutoRepeat: (sysFlags & 0x1) != 0
                )
                Task { @MainActor in
                    service.handleRawEvent(rawEvent)
                }
            }
        }
        return Unmanaged.passUnretained(event)
    }

    let kind: RawKeyEvent.Kind
    switch type {
    case .keyDown:
        kind = .keyDown
    case .keyUp:
        kind = .keyUp
    case .flagsChanged:
        kind = .flagsChanged
    case .tapDisabledByTimeout, .tapDisabledByUserInput:
        kind = .tapDisabled
    default:
        return Unmanaged.passUnretained(event)
    }

    let keyCode = UInt16(event.getIntegerValueField(.keyboardEventKeycode))
    let flagsRaw = event.flags.rawValue
    let isRepeat = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
    let rawEvent = RawKeyEvent(kind: kind, keyCode: keyCode, flagsRaw: flagsRaw, isAutoRepeat: isRepeat)

    Task { @MainActor in
        service.handleRawEvent(rawEvent)
    }

    return Unmanaged.passUnretained(event)
}
