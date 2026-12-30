import Foundation

struct KeystrokeDisplayState {
    enum Primary: Equatable {
        case keyboard(UInt16)
        case system(UInt16)
    }

    private(set) var sequence: KeystrokeSequence?
    private(set) var dismissalID: UUID?
    private var heldPrimary: Primary?

    mutating func press(_ primary: Primary, token: KeyToken, modifiers: [KeyToken], isRepeat: Bool = false) {
        // A repeat is not a fresh press and must not take over a newer key.
        guard !isRepeat else { return }
        heldPrimary = primary
        show(modifiers + [token])
    }

    mutating func release(_ primary: Primary) {
        guard heldPrimary == primary, var keys = sequence?.keys, !keys.isEmpty else { return }
        heldPrimary = nil
        keys[keys.count - 1].isPressed = false
        show(keys)
    }

    mutating func updateModifiers(_ modifiers: [KeyToken], mode: DisplayMode = .allKeystrokes) {
        if modifiers.contains(where: \.isPressed) {
            if heldPrimary != nil, let primary = sequence?.keys.last {
                show(modifiers + [primary])
            } else {
                show(modifiers)
            }
            return
        }

        let capsOn = modifiers.contains(where: \.isCapsLockActive)
        if capsOn, mode == .allKeystrokes, heldPrimary == nil,
           sequence?.keys.contains(where: \.isCapsLockActive) != true {
            show(modifiers)
            return
        }

        // Keep the last chord readable through release, including when Command lifts first.
        guard var keys = sequence?.keys else { return }
        for index in keys.indices where keys[index].isModifierStyle {
            keys[index].isPressed = false
            keys[index].isCapsLockActive = capsOn && keys[index].category == .modifier(.capsLock)
        }
        show(keys)
    }

    private mutating func show(_ keys: [KeyToken]) {
        guard keys != sequence?.keys else { return }
        sequence = KeystrokeSequence(id: sequence?.id ?? UUID(), keys: keys)
        dismissalID = keys.contains(where: \.isPressed) ? nil : UUID()
    }

    mutating func dismiss(ifCurrent id: UUID) {
        guard dismissalID == id else { return }
        self = Self()
    }
}
