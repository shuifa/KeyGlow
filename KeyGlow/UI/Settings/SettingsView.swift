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
    @Bindable var settings: SettingsStore
    @Bindable var monitor: KeyboardMonitorService
    @Bindable var permissions: PermissionManager

    @State private var selectedTab: SettingsTab = .appearance
    @State private var previewSequence: KeystrokeSequence = .sampleCommandOptionA
    @State private var demoIndex: Int = 0

    private let demoSamples: [KeystrokeSequence] = [
        .sampleCommandOptionA,
        .sampleCapsShiftX,
        KeystrokeSequence(keys: [
            .escape(isPressed: false)
        ]),
        KeystrokeSequence(keys: [
            .special(id: "demo-return", label: "return", sfSymbol: "return", widthMultiplier: 1.60, colorGroup: .action, isPressed: false),
            .special(id: "demo-backspace", label: "backspace", sfSymbol: "delete.left", widthMultiplier: 1.73, colorGroup: .action, isPressed: false)
        ]),
        KeystrokeSequence(keys: [
            .special(id: "demo-space", label: "space", widthMultiplier: 3.42, colorGroup: .space, isPressed: false)
        ]),
        KeystrokeSequence(keys: [
            .special(id: "demo-pageup", label: "page up", sfSymbol: "arrow.up", widthMultiplier: 1.36, colorGroup: .navigation, isPressed: false),
            .special(id: "demo-home", label: "home", sfSymbol: "arrow.up.to.line", widthMultiplier: 1.05, colorGroup: .navigation, isPressed: false),
            .special(id: "demo-right", label: "", sfSymbol: "arrow.right", widthMultiplier: 1.0, colorGroup: .navigation, isPressed: false)
        ]),
        KeystrokeSequence(keys: [
            .special(id: "demo-mission", label: "mission control", sfSymbol: "macwindow.on.rectangle", widthMultiplier: 2.38, colorGroup: .function, isPressed: false),
            .special(id: "demo-bright", label: "brightness", sfSymbol: "sun.max", widthMultiplier: 1.80, colorGroup: .function, isPressed: false)
        ])
    ]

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
                    .contentShape(Rectangle())
                    .onTapGesture {
                        replayPreviewSample()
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

    private func replayPreviewTransition() {
        // Trigger a fresh sequence ID so the selected Transition animates immediately in the stage
        let currentKeys = previewSequence.keys
        previewSequence = KeystrokeSequence(keys: currentKeys)
    }

    private func replayPreviewSample() {
        demoIndex = (demoIndex + 1) % demoSamples.count
        previewSequence = KeystrokeSequence(keys: demoSamples[demoIndex].keys)
    }
}
