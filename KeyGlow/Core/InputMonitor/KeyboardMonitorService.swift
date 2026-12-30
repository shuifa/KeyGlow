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

    private var display = KeystrokeDisplayState()
    var currentSequence: KeystrokeSequence? { display.sequence }
    var isTapActive: Bool = false

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var dismissTask: Task<Void, Never>?
    private var secureCheckTimer: Timer?

    private var activeModifierOrder: [ModifierType] = []
    private var isCapsLockOn: Bool = false
    private var isFnDown: Bool = false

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
        clearOverlay()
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
        dismissTask?.cancel()
        dismissTask = nil
        display = KeystrokeDisplayState()
    }

    fileprivate func handleRawEvent(_ raw: RawKeyEvent) {
        if raw.kind == .tapDisabled {
            // A lost key-up must not leave a held key on screen indefinitely.
            clearOverlay()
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

        let previousDismissal = display.dismissalID
        switch raw.kind {
        case .flagsChanged:
            isCapsLockOn = flags.contains(.maskAlphaShift)
            updateFnState(keyCode: raw.keyCode, flags: flags)
            syncModifierOrder(with: flags)
            display.updateModifiers(buildModifierTokens(), mode: settings.displayMode)
        case .keyDown, .systemKeyDown:
            handlePress(raw, flags: flags)
        case .keyUp:
            display.release(.keyboard(raw.keyCode))
        case .systemKeyUp:
            display.release(.system(raw.keyCode))
        case .tapDisabled:
            break
        }
        if previousDismissal != display.dismissalID {
            updateDismissal()
        }
    }

    private func handlePress(_ raw: RawKeyEvent, flags: CGEventFlags) {
        isCapsLockOn = flags.contains(.maskAlphaShift)
        if raw.kind == .keyDown, !flags.contains(.maskSecondaryFn) {
            isFnDown = false
        }
        syncModifierOrder(with: flags)
        guard settings.displayMode == .allKeystrokes || !activeModifierOrder.isEmpty else { return }

        let primary: KeystrokeDisplayState.Primary
        let token: KeyToken
        if raw.kind == .systemKeyDown {
            guard let systemKey = KeyCodeMapper.token(forSystemKeyType: Int(raw.keyCode)) else { return }
            primary = .system(raw.keyCode)
            token = systemKey
        } else {
            primary = .keyboard(raw.keyCode)
            token = KeyCodeMapper.token(for: raw.keyCode)
        }
        display.press(primary, token: token, modifiers: buildModifierTokens(), isRepeat: raw.isAutoRepeat)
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

    private func updateDismissal() {
        dismissTask?.cancel()
        dismissTask = nil
        guard let id = display.dismissalID else { return }
        let delay = settings.displayDuration
        dismissTask = Task { @MainActor [weak self] in
            do {
                try await Task.sleep(for: .seconds(delay))
            } catch { return }
            self?.display.dismiss(ifCurrent: id)
        }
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
