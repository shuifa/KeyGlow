import AppKit
import Carbon.HIToolbox
import CoreGraphics
import Foundation

@MainActor
@Observable
final class PermissionManager {
    static let shared = PermissionManager()

    var hasInputMonitoringAccess: Bool = CGPreflightListenEventAccess()
    private var pollTimer: Timer?

    init() {
        refreshStatus()
        startPolling()
    }

    func refreshStatus() {
        let granted = CGPreflightListenEventAccess()
        if granted != hasInputMonitoringAccess {
            hasInputMonitoringAccess = granted
        }
    }

    func requestAccessAndOpenSettings() {
        let granted = CGRequestListenEventAccess()
        hasInputMonitoringAccess = granted
        if !granted {
            openInputMonitoringSettings()
        }
    }

    func openInputMonitoringSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
            NSWorkspace.shared.open(url)
        }
    }

    private func startPolling() {
        pollTimer?.invalidate()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 1.2, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshStatus()
            }
        }
    }
}

enum SecureInputDetector {
    static var isSecureInputActive: Bool {
        IsSecureEventInputEnabled()
    }
}
