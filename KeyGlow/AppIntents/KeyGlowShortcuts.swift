import AppIntents
import Foundation

struct ToggleKeyGlowIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle KeyGlow"
    static var description = IntentDescription("Enable or disable KeyGlow keystroke visualization.")

    @MainActor
    func perform() async throws -> some IntentResult {
        SettingsStore.shared.isEnabled.toggle()
        if !SettingsStore.shared.isEnabled {
            KeyboardMonitorService.shared.clearOverlay()
        }
        return .result()
    }
}

struct SetKeyGlowEnabledIntent: AppIntent {
    static var title: LocalizedStringResource = "Set KeyGlow Enabled"
    static var description = IntentDescription("Turn KeyGlow keystroke visualization on or off.")

    @Parameter(title: "Enabled")
    var enabled: Bool

    @MainActor
    func perform() async throws -> some IntentResult {
        SettingsStore.shared.isEnabled = enabled
        if !enabled {
            KeyboardMonitorService.shared.clearOverlay()
        }
        return .result()
    }
}

struct KeyGlowShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ToggleKeyGlowIntent(),
            phrases: ["Toggle \(.applicationName)", "Switch \(.applicationName)"],
            shortTitle: "Toggle KeyGlow",
            systemImageName: "command"
        )
    }
}
