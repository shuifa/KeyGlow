import AppKit
import Foundation
import ServiceManagement
import SwiftUI

@MainActor
@Observable
final class SettingsStore {
    static let shared = SettingsStore()

    static let durationStops: [TimeInterval] = [0.5, 0.75, 1.0, 1.5, 2.5]

    private enum Keys {
        static let isEnabled = "keyglow.isEnabled"
        static let displayMode = "keyglow.displayMode"
        static let launchAtLogin = "keyglow.launchAtLogin"
        static let hotKey = "keyglow.hotKey"
        static let keyStyle = "keyglow.keyStyle"
        static let keySize = "keyglow.keySize"
        static let transition = "keyglow.transition"
        static let durationIndex = "keyglow.durationIndex"
        static let keyColor = "keyglow.keyColor"
        static let modifierColor = "keyglow.modifierColor"
        static let escapeColor = "keyglow.escapeColor"
        static let actionColor = "keyglow.actionColor"
        static let spaceColor = "keyglow.spaceColor"
        static let navigationColor = "keyglow.navigationColor"
        static let functionColor = "keyglow.functionColor"
        static let borderColor = "keyglow.borderColor"
        static let displayConfigs = "keyglow.displayConfigs"
    }

    private let defaults: UserDefaults

    var isEnabled: Bool {
        didSet { defaults.set(isEnabled, forKey: Keys.isEnabled) }
    }

    var displayMode: DisplayMode {
        didSet { defaults.set(displayMode.rawValue, forKey: Keys.displayMode) }
    }

    var launchAtLogin: Bool {
        didSet {
            defaults.set(launchAtLogin, forKey: Keys.launchAtLogin)
            syncLoginItem(enabled: launchAtLogin)
        }
    }

    var hotKey: HotKeyConfig {
        didSet {
            if let data = try? JSONEncoder().encode(hotKey) {
                defaults.set(data, forKey: Keys.hotKey)
            }
        }
    }

    var keyStyle: KeyStyle {
        didSet { defaults.set(keyStyle.rawValue, forKey: Keys.keyStyle) }
    }

    var keySize: KeySize {
        didSet { defaults.set(keySize.rawValue, forKey: Keys.keySize) }
    }

    var transition: KeyTransition {
        didSet { defaults.set(transition.rawValue, forKey: Keys.transition) }
    }

    var durationIndex: Int {
        didSet {
            let clamped = min(max(durationIndex, 0), Self.durationStops.count - 1)
            if clamped != durationIndex {
                durationIndex = clamped
                return
            }
            defaults.set(durationIndex, forKey: Keys.durationIndex)
        }
    }

    var displayDuration: TimeInterval {
        Self.durationStops[min(max(durationIndex, 0), Self.durationStops.count - 1)]
    }

    var displayDurationLabel: String {
        let sec = displayDuration
        if sec == 1.0 { return "1 second" }
        if sec.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(sec)) seconds"
        }
        return String(format: "%.2g seconds", sec)
    }

    var keyColor: KeyThemeColor {
        didSet { defaults.set(keyColor.rawValue, forKey: Keys.keyColor) }
    }

    var modifierColor: KeyThemeColor {
        didSet { defaults.set(modifierColor.rawValue, forKey: Keys.modifierColor) }
    }

    var escapeColor: KeyThemeColor {
        didSet { defaults.set(escapeColor.rawValue, forKey: Keys.escapeColor) }
    }

    var actionColor: KeyThemeColor {
        didSet { defaults.set(actionColor.rawValue, forKey: Keys.actionColor) }
    }

    var spaceColor: KeyThemeColor {
        didSet { defaults.set(spaceColor.rawValue, forKey: Keys.spaceColor) }
    }

    var navigationColor: KeyThemeColor {
        didSet { defaults.set(navigationColor.rawValue, forKey: Keys.navigationColor) }
    }

    var functionColor: KeyThemeColor {
        didSet { defaults.set(functionColor.rawValue, forKey: Keys.functionColor) }
    }

    var borderColor: BorderThemeColor {
        didSet { defaults.set(borderColor.rawValue, forKey: Keys.borderColor) }
    }

    var displayConfigs: [String: DisplayConfig] {
        didSet {
            if let data = try? JSONEncoder().encode(displayConfigs) {
                defaults.set(data, forKey: Keys.displayConfigs)
            }
        }
    }

    var connectedScreens: [NSScreen] = NSScreen.screens

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if defaults.object(forKey: Keys.isEnabled) == nil {
            self.isEnabled = true
        } else {
            self.isEnabled = defaults.bool(forKey: Keys.isEnabled)
        }

        self.displayMode = DisplayMode(rawValue: defaults.string(forKey: Keys.displayMode) ?? "") ?? .allKeystrokes
        self.launchAtLogin = defaults.bool(forKey: Keys.launchAtLogin)

        if let data = defaults.data(forKey: Keys.hotKey),
           let decoded = try? JSONDecoder().decode(HotKeyConfig.self, from: data) {
            self.hotKey = decoded
        } else {
            self.hotKey = HotKeyConfig()
        }

        self.keyStyle = KeyStyle(rawValue: defaults.string(forKey: Keys.keyStyle) ?? "") ?? .skeuomorph
        self.keySize = KeySize(rawValue: defaults.string(forKey: Keys.keySize) ?? "") ?? .medium
        self.transition = KeyTransition(rawValue: defaults.string(forKey: Keys.transition) ?? "") ?? .tick

        if defaults.object(forKey: Keys.durationIndex) == nil {
            self.durationIndex = 2 // 1.0 second
        } else {
            let stored = defaults.integer(forKey: Keys.durationIndex)
            self.durationIndex = min(max(stored, 0), Self.durationStops.count - 1)
        }

        self.keyColor = KeyThemeColor(rawValue: defaults.string(forKey: Keys.keyColor) ?? "") ?? .aluminium
        self.modifierColor = KeyThemeColor(rawValue: defaults.string(forKey: Keys.modifierColor) ?? "") ?? .space
        self.escapeColor = KeyThemeColor(rawValue: defaults.string(forKey: Keys.escapeColor) ?? "") ?? .accentColor
        self.actionColor = KeyThemeColor(rawValue: defaults.string(forKey: Keys.actionColor) ?? "") ?? .aluminium
        self.spaceColor = KeyThemeColor(rawValue: defaults.string(forKey: Keys.spaceColor) ?? "") ?? .aluminium
        self.navigationColor = KeyThemeColor(rawValue: defaults.string(forKey: Keys.navigationColor) ?? "") ?? .aluminium
        self.functionColor = KeyThemeColor(rawValue: defaults.string(forKey: Keys.functionColor) ?? "") ?? .aluminium
        self.borderColor = BorderThemeColor(rawValue: defaults.string(forKey: Keys.borderColor) ?? "") ?? .agateGray

        if let data = defaults.data(forKey: Keys.displayConfigs),
           let decoded = try? JSONDecoder().decode([String: DisplayConfig].self, from: data) {
            self.displayConfigs = decoded
        } else {
            self.displayConfigs = [:]
        }

        refreshScreens()
    }

    func refreshScreens() {
        let screens = NSScreen.screens
        connectedScreens = screens
        var updated = displayConfigs
        var changed = false
        for screen in screens {
            let id = Self.screenIdentifier(for: screen)
            if updated[id] == nil {
                updated[id] = .default(id: id, name: screen.localizedName)
                changed = true
            } else if updated[id]?.name != screen.localizedName {
                updated[id]?.name = screen.localizedName
                changed = true
            }
        }
        if changed {
            displayConfigs = updated
        }
    }

    func config(for screen: NSScreen) -> DisplayConfig {
        let id = Self.screenIdentifier(for: screen)
        return displayConfigs[id] ?? .default(id: id, name: screen.localizedName)
    }

    func updateConfig(for screen: NSScreen, _ mutate: (inout DisplayConfig) -> Void) {
        let id = Self.screenIdentifier(for: screen)
        var current = displayConfigs[id] ?? .default(id: id, name: screen.localizedName)
        mutate(&current)
        displayConfigs[id] = current
    }

    static func screenIdentifier(for screen: NSScreen) -> String {
        if let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber {
            return "display-\(number.uint32Value)"
        }
        return screen.localizedName
    }

    func colorPalette(for token: KeyToken) -> KeycapSwatch {
        switch token.colorGroup {
        case .character:
            return KeyThemePalette.swatch(for: keyColor)
        case .modifier:
            return KeyThemePalette.swatch(for: modifierColor)
        case .escape:
            return KeyThemePalette.swatch(for: escapeColor)
        case .action:
            return KeyThemePalette.swatch(for: actionColor)
        case .space:
            return KeyThemePalette.swatch(for: spaceColor)
        case .navigation:
            return KeyThemePalette.swatch(for: navigationColor)
        case .function:
            return KeyThemePalette.swatch(for: functionColor)
        }
    }

    private func syncLoginItem(enabled: Bool) {
        do {
            if enabled {
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else {
                if SMAppService.mainApp.status == .enabled {
                    try SMAppService.mainApp.unregister()
                }
            }
        } catch {
            // Silently ignore in non-bundled test runs
        }
    }
}
