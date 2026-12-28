import SwiftUI

struct KeystrokePickerPill<SelectionValue: Hashable, LabelContent: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let selection: SelectionValue
    let options: [SelectionValue]
    let titleProvider: (SelectionValue) -> String
    let onSelect: (SelectionValue) -> Void
    @ViewBuilder let leadingIcon: (SelectionValue) -> LabelContent

    init(
        selection: SelectionValue,
        options: [SelectionValue],
        titleProvider: @escaping (SelectionValue) -> String,
        onSelect: @escaping (SelectionValue) -> Void,
        @ViewBuilder leadingIcon: @escaping (SelectionValue) -> LabelContent
    ) {
        self.selection = selection
        self.options = options
        self.titleProvider = titleProvider
        self.onSelect = onSelect
        self.leadingIcon = leadingIcon
    }

    var body: some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button {
                    onSelect(option)
                } label: {
                    if option == selection {
                        Label(titleProvider(option), systemImage: "checkmark")
                    } else {
                        Text(titleProvider(option))
                    }
                }
            }
        } label: {
            HStack(spacing: 6) {
                leadingIcon(selection)
                Text(titleProvider(selection))
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color.primary)
                    .lineLimit(1)
                Spacer(minLength: 4)
                ZStack {
                    RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                        .fill(KeyThemePalette.accent(for: colorScheme))
                        .frame(width: 20, height: 20)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .padding(.leading, 10)
            .padding(.trailing, 3)
            .frame(height: 26)
            .background(
                RoundedRectangle(cornerRadius: 6.5, style: .continuous)
                    .fill(KeyThemePalette.controlBackground(for: colorScheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6.5, style: .continuous)
                    .strokeBorder(KeyThemePalette.controlBorder(for: colorScheme), lineWidth: 1)
            )
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.25 : 0.05), radius: 1.5, x: 0, y: 1)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .buttonStyle(.plain)
    }
}

extension KeystrokePickerPill where LabelContent == EmptyView {
    init(
        selection: SelectionValue,
        options: [SelectionValue],
        titleProvider: @escaping (SelectionValue) -> String,
        onSelect: @escaping (SelectionValue) -> Void
    ) {
        self.init(
            selection: selection,
            options: options,
            titleProvider: titleProvider,
            onSelect: onSelect,
            leadingIcon: { _ in EmptyView() }
        )
    }
}

struct AccentCheckbox: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var isOn: Bool
    var label: String? = nil

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(isOn ? KeyThemePalette.accent(for: colorScheme) : KeyThemePalette.controlBackground(for: colorScheme))
                        .frame(width: 15, height: 15)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .strokeBorder(
                                    isOn ? Color.clear : KeyThemePalette.controlBorder(for: colorScheme),
                                    lineWidth: 1
                                )
                        )
                    if isOn {
                        Image(systemName: "checkmark")
                            .font(.system(size: 9.5, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                if let label {
                    Text(label)
                        .font(.system(size: 13))
                        .foregroundStyle(.primary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct DiscreteDurationSlider: View {
    @Binding var index: Int
    let stopsCount: Int
    let caption: String

    var body: some View {
        VStack(spacing: 5) {
            HStack(spacing: 10) {
                Image(systemName: "tortoise.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(.primary.opacity(0.85))
                    .frame(width: 18)

                GeometryReader { geo in
                    let width = max(geo.size.width, 1)
                    let usableWidth = max(width - 10, 1)
                    let stepWidth = stopsCount > 1 ? usableWidth / CGFloat(stopsCount - 1) : usableWidth
                    let thumbX = 5 + CGFloat(index) * stepWidth

                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.primary.opacity(0.14))
                            .frame(height: 3)
                            .padding(.horizontal, 5)

                        ForEach(0..<stopsCount, id: \.self) { i in
                            let tickX = 5 + CGFloat(i) * stepWidth
                            Rectangle()
                                .fill(Color.primary.opacity(0.22))
                                .frame(width: 1.5, height: 8)
                                .position(x: tickX, y: geo.size.height / 2)
                        }

                        Capsule()
                            .fill(Color.white)
                            .frame(width: 8, height: 18)
                            .overlay(
                                Capsule()
                                    .strokeBorder(Color.black.opacity(0.18), lineWidth: 0.5)
                            )
                            .shadow(color: .black.opacity(0.18), radius: 2, x: 0, y: 1)
                            .position(x: thumbX, y: geo.size.height / 2)
                    }
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                let clampedX = min(max(value.location.x - 5, 0), usableWidth)
                                let nearest = Int(round(clampedX / stepWidth))
                                let newIndex = min(max(nearest, 0), stopsCount - 1)
                                if newIndex != index {
                                    index = newIndex
                                }
                            }
                    )
                }
                .frame(height: 22)

                Image(systemName: "hare.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(.primary.opacity(0.85))
                    .frame(width: 18)
            }

            Text(caption)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }
}

struct PreviewGridBackground: View {
    var body: some View {
        ZStack {
            KeyThemePalette.previewCanvasBg

            Canvas { context, size in
                let spacing: CGFloat = 10
                let dotSize: CGFloat = 1
                var x: CGFloat = 5
                while x < size.width {
                    var y: CGFloat = 5
                    while y < size.height {
                        let rect = CGRect(x: x, y: y, width: dotSize, height: dotSize)
                        context.fill(Path(rect), with: .color(.white.opacity(0.045)))
                        y += spacing
                    }
                    x += spacing
                }
            }

            RadialGradient(
                colors: [.clear, .black.opacity(0.28)],
                center: .center,
                startRadius: 60,
                endRadius: 340
            )
        }
    }
}

struct MiniKeycapSwatchIcon: View {
    enum Kind {
        case key(KeyThemeColor)
        case modifier(KeyThemeColor)
        case escape(KeyThemeColor)
        case action(KeyThemeColor)
        case space(KeyThemeColor)
        case navigation(KeyThemeColor)
        case function(KeyThemeColor)
        case border(BorderThemeColor)
    }

    let kind: Kind

    var body: some View {
        ZStack {
            switch kind {
            case .key(let color):
                miniTextCap(color: color, text: "A", size: 11, weight: .semibold)
            case .modifier(let color):
                miniTextCap(color: color, text: "⌘", size: 11, weight: .medium)
            case .escape(let color):
                miniSymbolCap(color: color, symbol: "escape", size: 10)
            case .action(let color):
                miniSymbolCap(color: color, symbol: "return", size: 10)
            case .space(let color):
                let swatch = KeyThemePalette.swatch(for: color)
                miniCap(swatch: swatch) {
                    RoundedRectangle(cornerRadius: 1, style: .continuous)
                        .fill(swatch.foreground.opacity(0.9))
                        .frame(width: 11, height: 2.2)
                }
            case .navigation(let color):
                miniSymbolCap(color: color, symbol: "arrow.up", size: 10)
            case .function(let color):
                miniSymbolCap(color: color, symbol: "sun.max", size: 10)
            case .border(let borderColor):
                let border = KeyThemePalette.borderSwatch(for: borderColor)
                switch border.surfaceStyle {
                case .liquidGlass:
                    liquidGlassBorderIcon
                case .transparent:
                    transparentBorderIcon
                case .solid:
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(border.background)
                        .frame(width: 24, height: 24)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(Color.white)
                                .frame(width: 14, height: 14)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .strokeBorder(Color.black.opacity(0.15), lineWidth: 0.5)
                        )
                }
            }
        }
        .frame(width: 24, height: 24)
    }

    @ViewBuilder
    private var liquidGlassBorderIcon: some View {
        let outerShape = RoundedRectangle(cornerRadius: 6, style: .continuous)
        let baseIcon = outerShape
            .fill(
                LinearGradient(
                    colors: [
                        Color(hex: 0xDDF4FF).opacity(0.82),
                        Color(hex: 0xB8C6D6).opacity(0.65),
                        Color(hex: 0xE6F7F4).opacity(0.82)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 24, height: 24)
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color.white.opacity(0.92))
                    .frame(width: 14, height: 14)
                    .shadow(color: .black.opacity(0.10), radius: 1, x: 0, y: 0.5)
            )
            .overlay(
                outerShape.strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.95),
                            Color.white.opacity(0.25),
                            Color.black.opacity(0.14)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.85
                )
            )

        if #available(macOS 26.0, *) {
            baseIcon.glassEffect(.regular, in: outerShape)
        } else {
            baseIcon
        }
    }

    private var transparentBorderIcon: some View {
        let outerShape = RoundedRectangle(cornerRadius: 6, style: .continuous)
        return Canvas { context, size in
            let cell: CGFloat = 4
            let cols = Int(ceil(size.width / cell))
            let rows = Int(ceil(size.height / cell))
            for row in 0..<rows {
                for col in 0..<cols where (row + col).isMultiple(of: 2) {
                    let rect = CGRect(x: CGFloat(col) * cell, y: CGFloat(row) * cell, width: cell, height: cell)
                    context.fill(Path(rect), with: .color(Color.primary.opacity(0.14)))
                }
            }
        }
        .frame(width: 24, height: 24)
        .clipShape(outerShape)
        .overlay(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color.white)
                .frame(width: 14, height: 14)
                .shadow(color: .black.opacity(0.16), radius: 1, x: 0, y: 0.5)
        )
        .overlay(
            outerShape.strokeBorder(
                Color.primary.opacity(0.24),
                style: StrokeStyle(lineWidth: 0.75, dash: [2.5, 2])
            )
        )
    }

    private func miniTextCap(color: KeyThemeColor, text: String, size: CGFloat, weight: Font.Weight) -> some View {
        let swatch = KeyThemePalette.swatch(for: color)
        return miniCap(swatch: swatch) {
            Text(text)
                .font(.system(size: size, weight: weight))
                .foregroundStyle(swatch.foreground)
        }
    }

    private func miniSymbolCap(color: KeyThemeColor, symbol: String, size: CGFloat) -> some View {
        let swatch = KeyThemePalette.swatch(for: color)
        return miniCap(swatch: swatch) {
            Image(systemName: symbol)
                .font(.system(size: size, weight: .semibold))
                .foregroundStyle(swatch.foreground)
        }
    }

    private func miniCap<Content: View>(swatch: KeycapSwatch, @ViewBuilder content: () -> Content) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5.5, style: .continuous)
                .fill(swatch.lip)
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [swatch.top, swatch.bottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .padding(.bottom, 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .strokeBorder(Color.black.opacity(0.12), lineWidth: 0.5)
                        .padding(.bottom, 2)
                )
            content()
                .offset(y: -0.8)
        }
        .frame(width: 24, height: 24)
    }
}
