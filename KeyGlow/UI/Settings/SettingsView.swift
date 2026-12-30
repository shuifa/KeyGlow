import Carbon.HIToolbox
import SwiftUI

enum SettingsTab: String, CaseIterable, Identifiable {
    case general = "General"
    case appearance = "Appearance"
    case displays = "Displays"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .general: return "gearshape"
        case .appearance: return "keyboard"
        case .displays: return "display.2"
        }
    }
}

struct SettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Bindable var settings: SettingsStore
    @Bindable var monitor: KeyboardMonitorService
    @Bindable var permissions: PermissionManager

    @State private var selectedTab: SettingsTab = .appearance
    @State private var previewSequence: KeystrokeSequence? = .sampleCommandOptionA
    @State private var replayID = 0
    @State private var demoIndex: Int = 0

    private static let copySample = KeystrokeSequence(keys: [
        .modifier(.command, isPressed: false), .character("C", keyCode: UInt16(kVK_ANSI_C), isPressed: false)
    ])

    private static let demoSamples: [KeystrokeSequence] = {
        func sample(_ codes: Int...) -> KeystrokeSequence {
            KeystrokeSequence(keys: codes.map { KeyCodeMapper.token(for: UInt16($0), isPressed: false) })
        }
        return [
            .sampleCommandOptionA, copySample, .sampleCapsShiftX,
            sample(kVK_Escape, kVK_Tab),
            sample(kVK_Return, kVK_Delete),
            sample(kVK_Space),
            sample(kVK_LeftArrow, kVK_UpArrow, kVK_DownArrow, kVK_RightArrow),
            sample(kVK_F10, kVK_F3, kVK_VolumeUp, 144)
        ]
    }()

    var body: some View {
        VStack(spacing: 0) {
            // Unified Tab Bar Header
            headerTabBar

            // Live Interactive Stage
            ZStack {
                PreviewGridBackground()

                if selectedTab == .displays {
                    DisplaysTopologyCanvas(settings: settings)
                } else {
                    AnimatedKeystrokeStage(
                        sequence: monitor.currentSequence ?? previewSequence,
                        settings: settings,
                        showShadow: true
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .help("Click to preview the next set of keys")
                    .onTapGesture {
                        demoIndex = (demoIndex + 1) % Self.demoSamples.count
                        replayID += 1
                    }
                    .task(id: replayID) {
                        guard replayID > 0 else { return }
                        do { try await playSample(Self.demoSamples[demoIndex]) }
                        catch { return } // Superseded by another preview.
                    }
                }
            }
            .frame(height: 244)

            // Tab Controls Body
            ZStack {
                KeyThemePalette.bodyBackground(for: colorScheme)

                switch selectedTab {
                case .general:
                    GeneralSettingsView(settings: settings, permissions: permissions)
                case .appearance:
                    AppearanceSettingsView(settings: settings, onReplayPreview: replayPreviewTransition)
                case .displays:
                    DisplaysSettingsView(settings: settings)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .frame(width: 500, height: 704)
        .onAppear {
            settings.refreshScreens()
            permissions.refreshStatus()
        }
    }

    private var headerTabBar: some View {
        HStack(spacing: 6) {
            ForEach(SettingsTab.allCases) { tab in
                let isSelected = selectedTab == tab
                Button {
                    selectedTab = tab
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.symbolName)
                            .font(.system(size: 19, weight: .regular))
                        Text(tab.rawValue)
                            .font(.system(size: 11, weight: isSelected ? .medium : .regular))
                    }
                    .foregroundStyle(isSelected ? KeyThemePalette.accent(for: colorScheme) : Color.secondary)
                    .frame(width: 76, height: 48)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(isSelected ? KeyThemePalette.tabActivePill(for: colorScheme) : Color.clear)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 4)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .background(KeyThemePalette.headerBackground(for: colorScheme))
    }

    private func replayPreviewTransition(for group: KeyColorGroup?) {
        if let group, let index = Self.demoSamples.firstIndex(where: { sample in
            sample.keys.contains { $0.colorGroup == group }
        }) {
            demoIndex = index
        }
        replayID += 1
    }

    private func playSample(_ sample: KeystrokeSequence) async throws {
        previewSequence = nil
        try await Task.sleep(for: .milliseconds(reduceMotion || settings.transition == .tick ? 130 : 360))
        var demo = sample
        for index in demo.keys.indices where !demo.keys[index].isCapsLockActive {
            demo.keys[index].isPressed = true
        }
        previewSequence = demo
        try await Task.sleep(for: .milliseconds(230))
        if sample.id == Self.copySample.id {
            demo.keys[1].isPressed = false
            previewSequence = demo
            try await Task.sleep(for: .milliseconds(210))
            demo.keys[1] = .character("V", keyCode: UInt16(kVK_ANSI_V))
            previewSequence = demo
            try await Task.sleep(for: .milliseconds(230))
        }
        for index in demo.keys.indices { demo.keys[index].isPressed = false }
        previewSequence = demo
    }
}
