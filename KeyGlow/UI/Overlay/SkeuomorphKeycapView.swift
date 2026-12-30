import SwiftUI

struct SkeuomorphKeycapView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var faceDown = false
    let token: KeyToken
    let swatch: KeycapSwatch
    let style: KeyStyle
    let keySize: KeySize

    private var geometry: KeycapGeometry { token.geometry(for: keySize) }
    private var unit: CGFloat { keySize.baseHeight }
    private var pressed: Bool { !reduceMotion && faceDown }

    var body: some View {
        let base = RoundedRectangle(cornerRadius: geometry.cornerRadius, style: .continuous)
        let face = geometry.face(pressed: pressed)
        ZStack(alignment: .top) {
            if style == .skeuomorph {
                base.fill(swatch.lip)
                    .overlay {
                        base.fill(LinearGradient(
                            colors: [.white.opacity(0.23), .clear, .black.opacity(0.24)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                    }
                    .overlay { base.strokeBorder(.black.opacity(0.26), lineWidth: 0.8) }
                    .shadow(color: .black.opacity(0.4), radius: pressed ? 0.8 : 2.3, y: pressed ? 0.6 : 2)
                    .padding(.top, face.minY)

                keyFace
                    .frame(width: face.width, height: face.height)
                    .offset(y: face.minY)
            } else {
                base.fill(swatch.bottom)
                    .overlay { base.strokeBorder(.white.opacity(swatch.innerHighlightOpacity * 0.5), lineWidth: 0.75) }
                    .overlay { legend }
            }
        }
        .frame(width: geometry.size.width, height: geometry.size.height)
        .brightness((style == .flat || reduceMotion) && token.isPressed ? -0.09 : 0)
        .task(id: token.isPressed) {
            // Insert at rest immediately. Only the mechanical travel needs a second transaction.
            if token.isPressed { await Task.yield() }
            guard !Task.isCancelled else { return }
            let motion: Animation = token.isPressed
                ? .easeIn(duration: 0.075)
                : .spring(response: 0.15, dampingFraction: 0.78)
            withAnimation(reduceMotion ? nil : motion) {
                faceDown = token.isPressed
            }
        }
    }

    private var keyFace: some View {
        let shape = RoundedRectangle(cornerRadius: geometry.cornerRadius * 0.86, style: .continuous)
        return shape
            .fill(LinearGradient(colors: [swatch.top, swatch.bottom], startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                shape.strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(swatch.innerHighlightOpacity), .white.opacity(0.04), .black.opacity(0.15)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ), lineWidth: 1
                )
            }
            .shadow(color: .black.opacity(0.18), radius: pressed ? 0.4 : 1, y: pressed ? 0.3 : 1)
            .overlay { legend }
    }

    private var legend: some View {
        Group {
            switch geometry.legend {
            case .centered:
                Text(token.label).padding(.horizontal, unit * 0.06)
            case .symbolOrShortText:
                if let symbol = token.sfSymbolName {
                    Image(systemName: symbol)
                } else {
                    Text(token.label).padding(.horizontal, unit * 0.05)
                }
            case .stacked(let leading):
                VStack(alignment: leading ? .leading : .trailing, spacing: 0) {
                    if let symbol = token.sfSymbolName {
                        Image(systemName: symbol)
                    }
                    Spacer(minLength: 0)
                    Text(token.label)
                }
                .frame(maxWidth: .infinity, alignment: leading ? .leading : .trailing)
                .overlay(alignment: .topLeading) {
                    if token.category == .modifier(.capsLock) { capsLockLED }
                }
                .padding(.horizontal, unit * 0.11)
                .padding(.vertical, unit * 0.105)
            }
        }
        .font(.system(size: geometry.fontSize, weight: .medium))
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .foregroundStyle(swatch.foreground)
    }

    private var capsLockLED: some View {
        let dotSize = unit * 0.13
        return Circle()
            .fill(token.isCapsLockActive ? KeyThemePalette.capsLockLED : Color.black.opacity(0.35))
            .frame(width: dotSize, height: dotSize)
            .shadow(color: token.isCapsLockActive ? KeyThemePalette.capsLockLED.opacity(0.85) : .clear,
                    radius: dotSize * 0.65)
    }
}
