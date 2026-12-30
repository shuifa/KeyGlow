import AppKit
import SwiftUI

struct KeystrokeContainerView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let sequence: KeystrokeSequence
    let settings: SettingsStore
    var showShadow: Bool = true

    private var borderSwatch: BorderSwatch {
        KeyThemePalette.borderSwatch(for: settings.borderColor)
    }

    private var keySpacing: CGFloat {
        max(6, settings.keySize.baseHeight * 0.155)
    }

    private var trayPadding: CGFloat {
        max(7, settings.keySize.baseHeight * 0.145)
    }

    private var trayCornerRadius: CGFloat {
        max(12, settings.keySize.baseHeight * 0.25)
    }

    var body: some View {
        let trayShape = RoundedRectangle(cornerRadius: trayCornerRadius, style: .continuous)

        HStack(spacing: keySpacing) {
            ForEach(sequence.keys) { token in
                SkeuomorphKeycapView(
                    token: token,
                    swatch: settings.colorPalette(for: token),
                    style: settings.keyStyle,
                    keySize: settings.keySize
                )
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: reduceMotion ? 0.07 : 0.09), value: sequence.keys.map(\.id))
        .padding(trayPadding)
        .modifier(
            TraySurfaceModifier(
                swatch: borderSwatch,
                shape: trayShape,
                showShadow: showShadow
            )
        )
    }
}

private struct TraySurfaceModifier: ViewModifier {
    let swatch: BorderSwatch
    let shape: RoundedRectangle
    let showShadow: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        switch swatch.surfaceStyle {
        case .transparent:
            content

        case .liquidGlass:
            if #available(macOS 26.0, *) {
                content
                    .glassEffect(.regular, in: shape)
                    .shadow(
                        color: showShadow ? .black.opacity(0.20) : .clear,
                        radius: 16,
                        x: 0,
                        y: 8
                    )
            } else {
                content
                    .background(
                        ZStack {
                            LiquidGlassFallbackView()
                            shape.fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.22),
                                        Color.white.opacity(0.06)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        }
                        .clipShape(shape)
                    )
                    .overlay(
                        shape.strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.68),
                                    Color.white.opacity(0.16),
                                    Color.white.opacity(0.38)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                    )
                    .shadow(
                        color: showShadow ? .black.opacity(0.26) : .clear,
                        radius: 16,
                        x: 0,
                        y: 8
                    )
            }

        case .solid:
            content
                .background(shape.fill(swatch.background))
                .overlay(shape.strokeBorder(swatch.edgeHighlight, lineWidth: 1))
                .shadow(
                    color: showShadow ? .black.opacity(0.34) : .clear,
                    radius: 16,
                    x: 0,
                    y: 8
                )
        }
    }
}

private struct LiquidGlassFallbackView: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .hudWindow
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = .hudWindow
        nsView.blendingMode = .behindWindow
        nsView.state = .active
    }
}

struct AnimatedKeystrokeStage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let sequence: KeystrokeSequence?
    let settings: SettingsStore
    var alignment: Alignment = .center
    var showShadow: Bool = true

    var body: some View {
        ZStack(alignment: alignment) {
            if let sequence {
                KeystrokeContainerView(
                    sequence: sequence,
                    settings: settings,
                    showShadow: showShadow
                )
                .transition(reduceMotion ? .opacity : settings.transition.anyTransition)
            }
        }
        .animation(reduceMotion ? .easeOut(duration: 0.09) : settings.transition.animation, value: sequence != nil)
    }
}
