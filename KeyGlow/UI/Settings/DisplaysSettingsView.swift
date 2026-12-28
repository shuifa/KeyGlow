import AppKit
import SwiftUI

struct DisplaysTopologyCanvas: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var settings: SettingsStore
    @State private var hoveredScreenID: String?

    var body: some View {
        GeometryReader { geo in
            let screens = settings.connectedScreens.isEmpty ? NSScreen.screens : settings.connectedScreens
            let frames = screens.map { $0.frame }
            let union = frames.reduce(frames.first ?? CGRect(x: 0, y: 0, width: 1920, height: 1080)) { $0.union($1) }
            let padding: CGFloat = 26
            let availW = max(geo.size.width - padding * 2, 1)
            let availH = max(geo.size.height - padding * 2, 1)
            let scale = min(availW / max(union.width, 1), availH / max(union.height, 1))
            let totalW = union.width * scale
            let totalH = union.height * scale
            let originX = (geo.size.width - totalW) / 2
            let originY = (geo.size.height - totalH) / 2

            ZStack(alignment: .topLeading) {
                ForEach(Array(screens.enumerated()), id: \.offset) { index, screen in
                    let screenID = SettingsStore.screenIdentifier(for: screen)
                    let config = settings.config(for: screen)
                    let f = screen.frame
                    // Convert AppKit bottom-up coordinates to SwiftUI top-down coordinates
                    let x = originX + (f.minX - union.minX) * scale
                    let y = originY + (union.maxY - f.maxY) * scale
                    let w = max(f.width * scale, 60)
                    let h = max(f.height * scale, 40)

                    DisplayTopologyNode(
                        screenName: screen.localizedName,
                        isPrimary: index == 0,
                        isHovered: hoveredScreenID == screenID,
                        config: config,
                        size: CGSize(width: w, height: h),
                        accent: KeyThemePalette.accent(for: colorScheme),
                        onSelectPosition: { pos in
                            settings.updateConfig(for: screen) { $0.position = pos }
                        }
                    )
                    .offset(x: x, y: y)
                    .onHover { hovering in
                        hoveredScreenID = hovering ? screenID : (hoveredScreenID == screenID ? nil : hoveredScreenID)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct DisplayTopologyNode: View {
    let screenName: String
    let isPrimary: Bool
    let isHovered: Bool
    let config: DisplayConfig
    let size: CGSize
    let accent: Color
    let onSelectPosition: (DisplayPosition) -> Void

    private let positions: [DisplayPosition] = DisplayPosition.allCases

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(KeyThemePalette.displayRectFill.opacity(config.isEnabled ? 1.0 : 0.45))
                .overlay(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .strokeBorder(Color.white.opacity(isHovered ? 0.45 : 0.18), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.35), radius: 6, x: 0, y: 3)

            // Subtle Dock strip indicator on the primary monitor
            if isPrimary {
                VStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(Color.white.opacity(0.18))
                        .frame(width: size.width * 0.62, height: 5)
                        .padding(.bottom, 4)
                }
            }

            if isHovered || isPrimary {
                Text(screenName)
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(.white.opacity(config.isEnabled ? 0.9 : 0.4))
                    .lineLimit(1)
                    .padding(.horizontal, 12)
            }

            // 8 Smart Position Pills
            if config.isEnabled {
                ForEach(positions) { pos in
                    let isSelected = config.position == pos
                    Button {
                        onSelectPosition(pos)
                    } label: {
                        RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                            .fill(isSelected ? accent : KeyThemePalette.displayPositionUnselected)
                            .frame(width: pillWidth, height: pillHeight)
                            .contentShape(Rectangle().inset(by: -4))
                    }
                    .buttonStyle(.plain)
                    .help(pos.displayName)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: pos.alignment)
                    .padding(.horizontal, 8)
                    .padding(.vertical, isPrimary ? 11 : 8)
                }
            }
        }
        .frame(width: size.width, height: size.height)
    }

    private var pillWidth: CGFloat {
        min(24, max(14, size.width * 0.13))
    }

    private var pillHeight: CGFloat {
        min(9, max(6, size.height * 0.08))
    }
}

struct DisplaysSettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var settings: SettingsStore

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                let screens = settings.connectedScreens.isEmpty ? NSScreen.screens : settings.connectedScreens
                ForEach(Array(screens.enumerated()), id: \.offset) { _, screen in
                    let config = settings.config(for: screen)
                    DisplayConfigCard(
                        config: config,
                        onToggleEnabled: { enabled in
                            settings.updateConfig(for: screen) { $0.isEnabled = enabled }
                            OverlayWindowManager.shared.syncPanels()
                        },
                        onChangePosition: { pos in
                            settings.updateConfig(for: screen) { $0.position = pos }
                        },
                        onChangeSpacing: { spacing in
                            settings.updateConfig(for: screen) { $0.spacing = spacing }
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
        }
    }
}

private struct DisplayConfigCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let config: DisplayConfig
    let onToggleEnabled: (Bool) -> Void
    let onChangePosition: (DisplayPosition) -> Void
    let onChangeSpacing: (DisplaySpacing) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AccentCheckbox(
                isOn: Binding(
                    get: { config.isEnabled },
                    set: { onToggleEnabled($0) }
                )
            )
            .padding(.top, 5)

            Text(config.name)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 3)

            VStack(spacing: 4) {
                KeystrokePickerPill(
                    selection: config.position,
                    options: DisplayPosition.allCases,
                    titleProvider: { $0.menuTitle },
                    onSelect: onChangePosition
                )
                .frame(width: 148)
                .disabled(!config.isEnabled)
                .opacity(config.isEnabled ? 1 : 0.5)

                Text("Position")
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 4) {
                KeystrokePickerPill(
                    selection: config.spacing,
                    options: DisplaySpacing.allCases,
                    titleProvider: { $0.rawValue },
                    onSelect: onChangeSpacing
                )
                .frame(width: 112)
                .disabled(!config.isEnabled)
                .opacity(config.isEnabled ? 1 : 0.5)

                Text("Spacing")
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(KeyThemePalette.cardBackground(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(KeyThemePalette.controlBorder(for: colorScheme), lineWidth: 1)
        )
    }
}
