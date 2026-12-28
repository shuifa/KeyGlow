import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var settingsWindow: NSWindow?

    private let settings = SettingsStore.shared
    private let monitor = KeyboardMonitorService.shared
    private let permissions = PermissionManager.shared
    private let overlayManager = OverlayWindowManager.shared

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        setupStatusItem()
        observeSettingsState()

        overlayManager.syncPanels()
        monitor.startIfPossible()

        // Show Settings window immediately if permission hasn't been granted yet, or on first launch
        if !permissions.hasInputMonitoringAccess {
            openSettingsWindow()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        openSettingsWindow()
        return true
    }

    private func setupStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            button.image = makeMenuBarIconImage()
            button.target = self
            button.action = #selector(handleStatusItemClick(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.toolTip = "KeyGlow (Option-click to enable/disable)"
        }
        statusItem = item
        updateStatusIconAppearance()
    }

    private func makeMenuBarIconImage() -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size, flipped: false) { rect in
            let badgeRect = rect.insetBy(dx: 1.5, dy: 1.5)
            let circlePath = NSBezierPath(ovalIn: badgeRect)
            NSColor.black.setFill()
            circlePath.fill()

            // Draw crisp white Command glyph punched out via destinationOut
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 10.5, weight: .semibold),
                .foregroundColor: NSColor.white
            ]
            let glyph = NSAttributedString(string: "⌘", attributes: attrs)
            let glyphSize = glyph.size()
            let glyphOrigin = NSPoint(
                x: (rect.width - glyphSize.width) / 2,
                y: (rect.height - glyphSize.height) / 2 - 0.3
            )

            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current?.compositingOperation = .destinationOut
            glyph.draw(at: glyphOrigin)
            NSGraphicsContext.restoreGraphicsState()
            return true
        }
        image.isTemplate = true
        return image
    }

    @objc private func handleStatusItemClick(_ sender: NSStatusBarButton) {
        if let event = NSApp.currentEvent, event.modifierFlags.contains(.option) {
            toggleEnabled()
            return
        }

        let menu = buildStatusMenu()
        statusItem?.menu = menu
        statusItem?.button?.performClick(nil)
        statusItem?.menu = nil
    }

    private func buildStatusMenu() -> NSMenu {
        let menu = NSMenu()

        let enableItem = NSMenuItem(
            title: "Enable KeyGlow",
            action: #selector(toggleEnabledAction),
            keyEquivalent: ""
        )
        enableItem.target = self
        enableItem.state = settings.isEnabled ? .on : .off
        menu.addItem(enableItem)

        menu.addItem(.separator())

        let settingsItem = NSMenuItem(
            title: "Settings...",
            action: #selector(openSettingsAction),
            keyEquivalent: ","
        )
        settingsItem.target = self
        menu.addItem(settingsItem)

        let aboutItem = NSMenuItem(
            title: "About KeyGlow",
            action: #selector(openAboutAction),
            keyEquivalent: ""
        )
        aboutItem.target = self
        menu.addItem(aboutItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: "Quit KeyGlow",
            action: #selector(quitAction),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        return menu
    }

    @objc private func toggleEnabledAction() {
        toggleEnabled()
    }

    private func toggleEnabled() {
        settings.isEnabled.toggle()
        if !settings.isEnabled {
            monitor.clearOverlay()
        }
        updateStatusIconAppearance()
    }

    @objc private func openSettingsAction() {
        openSettingsWindow()
    }

    @objc private func openAboutAction() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(options: [
            .applicationName: "KeyGlow",
            .credits: NSAttributedString(string: "Visualize your keypresses with skeuomorphic elegance. All input remains 100% offline.")
        ])
    }

    @objc private func quitAction() {
        NSApp.terminate(nil)
    }

    func openSettingsWindow() {
        if let window = settingsWindow {
            NSApp.activate(ignoringOtherApps: true)
            window.makeKeyAndOrderFront(nil)
            return
        }

        let rootView = SettingsView(
            settings: settings,
            monitor: monitor,
            permissions: permissions
        )

        let hosting = NSHostingController(rootView: rootView)
        let window = NSWindow(contentViewController: hosting)
        window.title = "KeyGlow Settings"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.titlebarSeparatorStyle = .none
        window.titlebarAppearsTransparent = true
        window.backgroundColor = NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return isDark
                ? NSColor(srgbRed: 54.0 / 255.0, green: 54.0 / 255.0, blue: 54.0 / 255.0, alpha: 1.0)
                : NSColor(srgbRed: 251.0 / 255.0, green: 251.0 / 255.0, blue: 251.0 / 255.0, alpha: 1.0)
        }
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        window.center()

        settingsWindow = window
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    private func updateStatusIconAppearance() {
        statusItem?.button?.alphaValue = settings.isEnabled ? 1.0 : 0.42
    }

    private func observeSettingsState() {
        withObservationTracking {
            _ = settings.isEnabled
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.updateStatusIconAppearance()
                self?.observeSettingsState()
            }
        }
    }
}
