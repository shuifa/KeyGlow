import SwiftUI

struct SkeuomorphKeycapView: View {
    let token: KeyToken
    let swatch: KeycapSwatch
    let style: KeyStyle
    let keySize: KeySize

    private var baseHeight: CGFloat { keySize.baseHeight }
    private var keyWidth: CGFloat {
        let base = baseHeight * token.widthMultiplier
        if case .character = token.category, token.label.count > 1 {
            return max(base, baseHeight + CGFloat(token.label.count - 1) * (baseHeight * 0.28))
        }
        return base
    }

    private var cornerRadius: CGFloat { max(5, baseHeight * 0.145) }
    private var lipDepth: CGFloat {
        guard style == .skeuomorph else { return 0 }
        let fullLip = max(3.5, baseHeight * 0.098)
        return token.isPressed ? fullLip * 0.42 : fullLip
    }
    private var pressOffset: CGFloat {
        guard style == .skeuomorph, token.isPressed else { return 0 }
        return max(1.8, baseHeight * 0.045)
    }

    var body: some View {
        ZStack {
            if style == .skeuomorph {
                // Layer 1: 3D Skirt / Lip base with subtle vertical shading + contact shadow
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [swatch.lip, swatch.lip.opacity(0.88)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(Color.black.opacity(0.22), lineWidth: 0.75)
                    )
                    .shadow(color: .black.opacity(0.32), radius: 2.5, x: 0, y: 1.5)

                // Layer 2: Key Face (offset upward by lipDepth, slides down on press)
                keyFace
                    .padding(.bottom, lipDepth)
                    .offset(y: pressOffset)
            } else {
                // Flat style
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(swatch.bottom)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(Color.white.opacity(swatch.innerHighlightOpacity * 0.5), lineWidth: 0.75)
                    )
                keyLabelContent
                    .scaleEffect(token.isPressed ? 0.96 : 1.0)
            }
        }
        .frame(width: keyWidth, height: baseHeight)
        .animation(.spring(response: 0.16, dampingFraction: 0.72), value: token.isPressed)
    }

    private var keyFace: some View {
        let faceCorner = max(4.5, cornerRadius - 0.5)
        return ZStack {
            RoundedRectangle(cornerRadius: faceCorner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [swatch.top, swatch.bottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // Layer 3: Specular Top Bevel & Subtle Edge Definition
            RoundedRectangle(cornerRadius: faceCorner, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(swatch.innerHighlightOpacity),
                            Color.clear,
                            Color.black.opacity(0.14)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )

            // Layer 4: Legend / Glyph Content
            keyLabelContent
        }
    }

    @ViewBuilder
    private var keyLabelContent: some View {
        switch token.category {
        case .modifier(let modType):
            ZStack {
                if modType == .capsLock {
                    capsLockLED
                }
                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        modifierGlyphView(modType)
                    }
                    Spacer(minLength: 2)
                    HStack {
                        Spacer()
                        Text(token.label)
                            .font(.system(size: baseHeight * 0.215, weight: .medium))
                            .foregroundStyle(swatch.foreground.opacity(0.95))
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, baseHeight * 0.145)
                .padding(.vertical, baseHeight * 0.12)
            }

        case .escape:
            VStack(spacing: 0) {
                HStack {
                    Image(systemName: token.sfSymbolName ?? "escape")
                        .font(.system(size: baseHeight * 0.22, weight: .medium))
                        .foregroundStyle(swatch.foreground.opacity(0.95))
                    Spacer()
                }
                Spacer(minLength: 2)
                HStack {
                    Text(token.label)
                        .font(.system(size: baseHeight * 0.21, weight: .medium))
                        .foregroundStyle(swatch.foreground.opacity(0.95))
                        .lineLimit(1)
                    Spacer()
                }
            }
            .padding(.horizontal, baseHeight * 0.14)
            .padding(.vertical, baseHeight * 0.12)

        case .special(let sfSymbol, let glyph, _):
            if token.label == "space" {
                Text("space")
                    .font(.system(size: baseHeight * 0.23, weight: .medium))
                    .foregroundStyle(swatch.foreground.opacity(0.95))
            } else if token.label.isEmpty, let sfSymbol {
                Image(systemName: sfSymbol)
                    .font(.system(size: baseHeight * 0.34, weight: .semibold))
                    .foregroundStyle(swatch.foreground)
            } else if token.label.isEmpty, let glyph {
                Text(glyph)
                    .font(.system(size: baseHeight * 0.40, weight: .medium))
                    .foregroundStyle(swatch.foreground)
            } else {
                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        if let sfSymbol {
                            Image(systemName: sfSymbol)
                                .font(.system(size: baseHeight * 0.21, weight: .medium))
                                .foregroundStyle(swatch.foreground.opacity(0.95))
                        } else if let glyph {
                            Text(glyph)
                                .font(.system(size: baseHeight * 0.23, weight: .medium))
                                .foregroundStyle(swatch.foreground.opacity(0.95))
                        }
                    }
                    Spacer(minLength: 2)
                    HStack {
                        Spacer()
                        Text(token.label)
                            .font(.system(size: baseHeight * 0.21, weight: .medium))
                            .foregroundStyle(swatch.foreground.opacity(0.95))
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, baseHeight * 0.14)
                .padding(.vertical, baseHeight * 0.12)
            }

        case .character:
            Text(token.label)
                .font(.system(size: baseHeight * 0.43, weight: .medium))
                .foregroundStyle(swatch.foreground)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .padding(.horizontal, 4)
        }
    }

    @ViewBuilder
    private func modifierGlyphView(_ type: ModifierType) -> some View {
        if let sfName = type.sfSymbolName, type == .capsLock || type == .fn {
            Image(systemName: sfName)
                .font(.system(size: baseHeight * 0.215, weight: .medium))
                .foregroundStyle(swatch.foreground.opacity(0.95))
        } else {
            Text(type.glyph)
                .font(.system(size: baseHeight * 0.23, weight: .regular))
                .foregroundStyle(swatch.foreground.opacity(0.95))
        }
    }

    private var capsLockLED: some View {
        let dotSize = max(5.5, baseHeight * 0.13)
        return VStack {
            HStack {
                Circle()
                    .fill(token.isCapsLockActive ? KeyThemePalette.capsLockLED : Color.black.opacity(0.35))
                    .frame(width: dotSize, height: dotSize)
                    .shadow(
                        color: token.isCapsLockActive ? KeyThemePalette.capsLockLED.opacity(0.85) : .clear,
                        radius: dotSize * 0.65,
                        x: 0,
                        y: 0
                    )
                Spacer()
            }
            Spacer()
        }
        .padding(.top, baseHeight * 0.145)
        .padding(.leading, baseHeight * 0.145)
    }
}
