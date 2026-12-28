import AppKit
import SwiftUI

final class KeystrokeOverlayPanel: NSPanel {
    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .screenSaver
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        ignoresMouseEvents = true
        animationBehavior = .none
        isReleasedWhenClosed = false
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

private struct OverlayPanelRootView: View {
    let screenID: String
    let settings: SettingsStore
    let monitor: KeyboardMonitorService

    private var config: DisplayConfig {
        settings.displayConfigs[screenID] ?? .default(id: screenID, name: "Display")
    }

    var body: some View {
        ZStack(alignment: config.position.alignment) {
            Color.clear
            if settings.isEnabled && config.isEnabled {
                AnimatedKeystrokeStage(
                    sequence: monitor.currentSequence,
                    settings: settings,
                    alignment: config.position.alignment,
                    showShadow: true
                )
                .padding(config.spacing.insetPoints)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

@MainActor
final class OverlayWindowManager {
    static let shared = OverlayWindowManager()

    private var panels: [String: KeystrokeOverlayPanel] = [:]
    private let settings: SettingsStore
    private let monitor: KeyboardMonitorService
    private var screenObserver: NSObjectProtocol?

    init(settings: SettingsStore? = nil, monitor: KeyboardMonitorService? = nil) {
        self.settings = settings ?? .shared
        self.monitor = monitor ?? .shared
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.settings.refreshScreens()
                self?.syncPanels()
            }
        }
    }

    func syncPanels() {
        let screens = NSScreen.screens
        var activeIDs = Set<String>()

        for screen in screens {
            let id = SettingsStore.screenIdentifier(for: screen)
            activeIDs.insert(id)

            let targetFrame = screen.visibleFrame
            if let existing = panels[id] {
                if existing.frame != targetFrame {
                    existing.setFrame(targetFrame, display: true)
                }
                existing.orderFrontRegardless()
            } else {
                let panel = KeystrokeOverlayPanel(contentRect: targetFrame)
                let rootView = OverlayPanelRootView(
                    screenID: id,
                    settings: settings,
                    monitor: monitor
                )
                let hosting = NSHostingView(rootView: rootView)
                hosting.frame = NSRect(origin: .zero, size: targetFrame.size)
                hosting.autoresizingMask = [.width, .height]
                panel.contentView = hosting
                panel.orderFrontRegardless()
                panels[id] = panel
            }
        }

        for (id, panel) in panels where !activeIDs.contains(id) {
            panel.close()
            panels.removeValue(forKey: id)
        }
    }
}
