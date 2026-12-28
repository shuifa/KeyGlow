import SwiftUI

struct AppearanceSettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var settings: SettingsStore
    let onReplayPreview: () -> Void

    private let labelWidth: CGFloat = 138
    private let controlWidth: CGFloat = 248

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Group 1: Style, Size, Transition, Duration
                VStack(spacing: 11) {
                    pickerRow(title: "Style") {
                        KeystrokePickerPill(
                            selection: settings.keyStyle,
                            options: KeyStyle.allCases,
                            titleProvider: { $0.rawValue },
                            onSelect: {
                                settings.keyStyle = $0
                                onReplayPreview()
                            }
                        )
                    }

                    pickerRow(title: "Size") {
                        KeystrokePickerPill(
                            selection: settings.keySize,
                            options: KeySize.allCases,
                            titleProvider: { $0.rawValue },
                            onSelect: {
                                settings.keySize = $0
                                onReplayPreview()
                            }
                        )
                    }

                    pickerRow(title: "Transition") {
                        KeystrokePickerPill(
                            selection: settings.transition,
                            options: KeyTransition.allCases,
                            titleProvider: { $0.rawValue },
                            onSelect: {
                                settings.transition = $0
                                onReplayPreview()
                            }
                        )
                    }

                    HStack(alignment: .top, spacing: 16) {
                        Text("Display Duration")
                            .font(.system(size: 13))
                            .foregroundStyle(.primary)
                            .frame(width: labelWidth, alignment: .trailing)
                            .padding(.top, 3)

                        DiscreteDurationSlider(
                            index: $settings.durationIndex,
                            stopsCount: SettingsStore.durationStops.count,
                            caption: settings.displayDurationLabel
                        )
                        .frame(width: controlWidth)
                    }
                    .padding(.top, 2)
                }

                Divider()
                    .overlay(KeyThemePalette.dividerColor(for: colorScheme))

                // Group 2: Per-Key-Type & Border Color Customization
                VStack(spacing: 10) {
                    themeColorRow(title: "Key Color", icon: .key(settings.keyColor), selection: $settings.keyColor)
                    themeColorRow(title: "Modifier Color", icon: .modifier(settings.modifierColor), selection: $settings.modifierColor)
                    themeColorRow(title: "Escape Color", icon: .escape(settings.escapeColor), selection: $settings.escapeColor)
                    themeColorRow(title: "Action Color", icon: .action(settings.actionColor), selection: $settings.actionColor)
                    themeColorRow(title: "Space Color", icon: .space(settings.spaceColor), selection: $settings.spaceColor)
                    themeColorRow(title: "Navigation Color", icon: .navigation(settings.navigationColor), selection: $settings.navigationColor)
                    themeColorRow(title: "Function Color", icon: .function(settings.functionColor), selection: $settings.functionColor)

                    colorRow(title: "Border Color", icon: .border(settings.borderColor)) {
                        KeystrokePickerPill(
                            selection: settings.borderColor,
                            options: BorderThemeColor.allCases,
                            titleProvider: { $0.rawValue },
                            onSelect: {
                                settings.borderColor = $0
                                onReplayPreview()
                            }
                        )
                    }
                }
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    private func themeColorRow(
        title: String,
        icon: MiniKeycapSwatchIcon.Kind,
        selection: Binding<KeyThemeColor>
    ) -> some View {
        colorRow(title: title, icon: icon) {
            KeystrokePickerPill(
                selection: selection.wrappedValue,
                options: KeyThemeColor.allCases,
                titleProvider: { $0.rawValue },
                onSelect: {
                    selection.wrappedValue = $0
                    onReplayPreview()
                }
            )
        }
    }

    private func pickerRow<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 16) {
            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(.primary)
                .frame(width: labelWidth, alignment: .trailing)

            content()
                .frame(width: controlWidth)
        }
    }

    private func colorRow<Content: View>(
        title: String,
        icon: MiniKeycapSwatchIcon.Kind,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(.primary)
                .frame(width: labelWidth, alignment: .trailing)

            MiniKeycapSwatchIcon(kind: icon)

            content()
                .frame(width: controlWidth - 36)
        }
    }
}
