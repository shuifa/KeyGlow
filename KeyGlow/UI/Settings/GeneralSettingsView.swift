import SwiftUI

struct GeneralSettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var settings: SettingsStore
    @Bindable var permissions: PermissionManager

    @State private var showPrivacyPopover = false

    private let labelWidth: CGFloat = 138
    private let controlWidth: CGFloat = 248

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Section 1: Input Monitoring
            HStack(alignment: .top, spacing: 16) {
                Text("Input Monitoring")
                    .font(.system(size: 13))
                    .foregroundStyle(.primary)
                    .frame(width: labelWidth, alignment: .trailing)
                    .padding(.top, 2)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 7) {
                        Image(systemName: permissions.hasInputMonitoringAccess ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .font(.system(size: 15))
                            .foregroundStyle(
                                permissions.hasInputMonitoringAccess
                                    ? KeyThemePalette.accent(for: colorScheme)
                                    : Color.orange
                            )
                        Text(permissions.hasInputMonitoringAccess ? "Access granted" : "Permission required")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.primary)
                    }

                    Text("This app needs permission to monitor your keyboard input to display keystrokes.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 8) {
                        Button("System Settings...") {
                            if permissions.hasInputMonitoringAccess {
                                permissions.openInputMonitoringSettings()
                            } else {
                                permissions.requestAccessAndOpenSettings()
                            }
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.regular)

                        Button {
                            showPrivacyPopover.toggle()
                        } label: {
                            Image(systemName: "info.circle")
                                .font(.system(size: 14))
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                        .popover(isPresented: $showPrivacyPopover, arrowEdge: .trailing) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Privacy & Security")
                                    .font(.headline)
                                Text("• All keypress events remain 100% offline on your Mac and are never logged or stored.")
                                    .font(.caption)
                                Text("• KeyGlow automatically pauses key capture whenever a password or secure input field is active.")
                                    .font(.caption)
                            }
                            .padding(14)
                            .frame(width: 260)
                        }
                    }
                    .padding(.top, 2)
                }
                .frame(width: controlWidth, alignment: .leading)
            }

            Divider()
                .overlay(KeyThemePalette.dividerColor(for: colorScheme))

            // Section 2: Display Mode & Autostart
            VStack(spacing: 14) {
                HStack(spacing: 16) {
                    Text("Display Mode")
                        .font(.system(size: 13))
                        .foregroundStyle(.primary)
                        .frame(width: labelWidth, alignment: .trailing)

                    KeystrokePickerPill(
                        selection: settings.displayMode,
                        options: DisplayMode.allCases,
                        titleProvider: { $0.rawValue },
                        onSelect: { settings.displayMode = $0 }
                    )
                    .frame(width: controlWidth)
                }

                HStack(spacing: 16) {
                    Text("Autostart")
                        .font(.system(size: 13))
                        .foregroundStyle(.primary)
                        .frame(width: labelWidth, alignment: .trailing)

                    AccentCheckbox(isOn: $settings.launchAtLogin, label: "Launch app on login")
                        .frame(width: controlWidth, alignment: .leading)
                }
            }

            Divider()
                .overlay(KeyThemePalette.dividerColor(for: colorScheme))

            // Section 3: Visual Hot Key Selector
            HStack(alignment: .top, spacing: 16) {
                Text("Hot Key")
                    .font(.system(size: 13))
                    .foregroundStyle(.primary)
                    .frame(width: labelWidth, alignment: .trailing)
                    .padding(.top, 16)

                VStack(alignment: .leading, spacing: 8) {
                    HotKeyStripEditor(hotKey: $settings.hotKey)

                    Text(
                        settings.hotKey.hasAnyModifier
                            ? "\(settings.hotKey.formattedShortcut) will turn the app on or off."
                            : "Set a hot key to enable and disable the app."
                    )
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity, alignment: .center)
    }
}

private struct HotKeyStripEditor: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var hotKey: HotKeyConfig

    var body: some View {
        let isConfigured = hotKey.hasAnyModifier
        HStack(spacing: 5) {
            HotKeyModifierCap(label: "shift", glyph: "⇧", isActive: $hotKey.useShift)
            HotKeyModifierCap(label: "control", glyph: "⌃", isActive: $hotKey.useControl)
            HotKeyModifierCap(label: "option", glyph: "⌥", isActive: $hotKey.useOption)
            HotKeyModifierCap(label: "cmd", glyph: "⌘", isActive: $hotKey.useCommand)

            Menu {
                ForEach(HotKeyOption.allOptions) { option in
                    Button {
                        hotKey.keyCode = option.keyCode
                    } label: {
                        if option.keyCode == hotKey.keyCode {
                            Label(option.label, systemImage: "checkmark")
                        } else {
                            Text(option.label)
                        }
                    }
                }
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(isConfigured ? Color(hex: 0xB1B1B1) : Color(hex: 0x999999))

                    HStack(spacing: 4) {
                        Text(hotKey.keyLabel)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(isConfigured ? Color(hex: 0x1D1D1D) : Color(hex: 0x1D1D1D).opacity(0.45))
                        ZStack {
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(isConfigured ? KeyThemePalette.accent(for: colorScheme) : Color(hex: 0xC8C8C8))
                                .frame(width: 17, height: 27)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                    .padding(.leading, 8)
                    .padding(.trailing, 4)
                    .frame(height: 37)
                    .background(
                        RoundedRectangle(cornerRadius: 5.5, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: isConfigured
                                        ? [Color(hex: 0xF5F5F5), Color(hex: 0xCFCFCF)]
                                        : [Color(hex: 0xD8D8D8), Color(hex: 0xBEBEBE)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 5.5, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.55), lineWidth: 0.75)
                    )
                    .padding(.bottom, 3)
                }
                .frame(height: 40)
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .buttonStyle(.plain)
        }
        .padding(5)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(isConfigured ? Color(hex: 0x1D1D1D) : Color(hex: 0x737373))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
        )
        .animation(.easeInOut(duration: 0.16), value: isConfigured)
    }
}

private struct HotKeyModifierCap: View {
    let label: String
    let glyph: String
    @Binding var isActive: Bool

    var body: some View {
        Button {
            isActive.toggle()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(isActive ? Color(hex: 0xB1B1B1) : Color(hex: 0x565656))

                VStack(spacing: 2) {
                    HStack {
                        Spacer()
                        Text(glyph)
                            .font(.system(size: 10, weight: .medium))
                    }
                    Spacer(minLength: 0)
                    HStack {
                        Spacer()
                        Text(label)
                            .font(.system(size: 10, weight: .medium))
                    }
                }
                .foregroundStyle(isActive ? Color(hex: 0x1D1D1D) : Color(hex: 0x1D1D1D).opacity(0.75))
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .frame(width: 48, height: 37)
                .background(
                    RoundedRectangle(cornerRadius: 5.5, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: isActive
                                    ? [Color(hex: 0xF5F5F5), Color(hex: 0xCFCFCF)]
                                    : [Color(hex: 0x8C8C8C), Color(hex: 0x727272)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 5.5, style: .continuous)
                        .strokeBorder(Color.white.opacity(isActive ? 0.65 : 0.22), lineWidth: 0.75)
                )
                .padding(.bottom, 3)
            }
            .frame(width: 48, height: 40)
        }
        .buttonStyle(.plain)
    }
}
