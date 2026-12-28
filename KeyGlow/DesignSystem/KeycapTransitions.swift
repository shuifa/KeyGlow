import SwiftUI

extension KeyTransition {
    var animation: Animation {
        switch self {
        case .tick:
            return .spring(response: 0.20, dampingFraction: 0.88)
        case .jump:
            return .spring(response: 0.34, dampingFraction: 0.54)
        case .flip:
            return .spring(response: 0.36, dampingFraction: 0.72)
        case .snap:
            return .spring(response: 0.28, dampingFraction: 0.74)
        case .warp:
            return .spring(response: 0.30, dampingFraction: 0.68)
        case .boop:
            return .spring(response: 0.32, dampingFraction: 0.48)
        case .glue:
            return .spring(response: 0.38, dampingFraction: 0.50)
        }
    }

    var anyTransition: AnyTransition {
        switch self {
        case .tick:
            return .asymmetric(
                insertion: .modifier(
                    active: KeycapTransformModifier(offsetX: 0, offsetY: 22, scaleX: 0.96, scaleY: 0.96, rotationZ: 0, anchor: .center, opacity: 0),
                    identity: KeycapTransformModifier(offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .center, opacity: 1)
                ),
                removal: .modifier(
                    active: KeycapTransformModifier(offsetX: 0, offsetY: -12, scaleX: 0.97, scaleY: 0.97, rotationZ: 0, anchor: .center, opacity: 0),
                    identity: KeycapTransformModifier(offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .center, opacity: 1)
                )
            )

        case .jump:
            return .asymmetric(
                insertion: .modifier(
                    active: KeycapTransformModifier(offsetX: 0, offsetY: 26, scaleX: 0.94, scaleY: 0.86, rotationZ: 0, anchor: .bottom, opacity: 0),
                    identity: KeycapTransformModifier(offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .bottom, opacity: 1)
                ),
                removal: .modifier(
                    active: KeycapTransformModifier(offsetX: 0, offsetY: -10, scaleX: 0.90, scaleY: 0.90, rotationZ: 0, anchor: .center, opacity: 0),
                    identity: KeycapTransformModifier(offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .center, opacity: 1)
                )
            )

        case .flip:
            // X-axis hinge flip matching Keystroke Pro's horizontal card flip
            return .asymmetric(
                insertion: .modifier(
                    active: Keycap3DModifier(angle: 58, axisX: 1.0, axisY: 0, axisZ: 0, perspective: 0.45, offsetX: 0, offsetY: 0, scaleX: 0.94, scaleY: 0.94, rotationZ: 0, anchor: .center, opacity: 0),
                    identity: Keycap3DModifier(angle: 0, axisX: 1.0, axisY: 0, axisZ: 0, perspective: 0.45, offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .center, opacity: 1)
                ),
                removal: .modifier(
                    active: Keycap3DModifier(angle: -42, axisX: 1.0, axisY: 0, axisZ: 0, perspective: 0.45, offsetX: 0, offsetY: 0, scaleX: 0.94, scaleY: 0.94, rotationZ: 0, anchor: .center, opacity: 0),
                    identity: Keycap3DModifier(angle: 0, axisX: 1.0, axisY: 0, axisZ: 0, perspective: 0.45, offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .center, opacity: 1)
                )
            )

        case .snap:
            // Dramatic 3D angled snap from upper-right perspective
            return .asymmetric(
                insertion: .modifier(
                    active: Keycap3DModifier(angle: 38, axisX: 0.25, axisY: -0.9, axisZ: 0.35, perspective: 0.5, offsetX: 24, offsetY: -8, scaleX: 0.88, scaleY: 0.88, rotationZ: -4, anchor: .center, opacity: 0),
                    identity: Keycap3DModifier(angle: 0, axisX: 0.25, axisY: -0.9, axisZ: 0.35, perspective: 0.5, offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .center, opacity: 1)
                ),
                removal: .modifier(
                    active: Keycap3DModifier(angle: -24, axisX: 0.2, axisY: 0.9, axisZ: 0, perspective: 0.5, offsetX: -16, offsetY: 6, scaleX: 0.90, scaleY: 0.90, rotationZ: 0, anchor: .center, opacity: 0),
                    identity: Keycap3DModifier(angle: 0, axisX: 0.2, axisY: 0.9, axisZ: 0, perspective: 0.5, offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .center, opacity: 1)
                )
            )

        case .warp:
            return .asymmetric(
                insertion: .modifier(
                    active: Keycap3DModifier(angle: -24, axisX: 1.0, axisY: 0, axisZ: 0, perspective: 0.5, offsetX: 0, offsetY: 0, scaleX: 1.16, scaleY: 0.72, rotationZ: 0, anchor: .center, opacity: 0),
                    identity: Keycap3DModifier(angle: 0, axisX: 1.0, axisY: 0, axisZ: 0, perspective: 0.5, offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .center, opacity: 1)
                ),
                removal: .modifier(
                    active: Keycap3DModifier(angle: 18, axisX: 1.0, axisY: 0, axisZ: 0, perspective: 0.5, offsetX: 0, offsetY: 0, scaleX: 0.90, scaleY: 0.75, rotationZ: 0, anchor: .center, opacity: 0),
                    identity: Keycap3DModifier(angle: 0, axisX: 1.0, axisY: 0, axisZ: 0, perspective: 0.5, offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .center, opacity: 1)
                )
            )

        case .boop:
            // Center elastic pop with low-damping overshoot
            return .asymmetric(
                insertion: .modifier(
                    active: KeycapTransformModifier(offsetX: 0, offsetY: 0, scaleX: 0.76, scaleY: 0.76, rotationZ: 0, anchor: .center, opacity: 0),
                    identity: KeycapTransformModifier(offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .center, opacity: 1)
                ),
                removal: .modifier(
                    active: KeycapTransformModifier(offsetX: 0, offsetY: 0, scaleX: 0.84, scaleY: 0.84, rotationZ: 0, anchor: .center, opacity: 0),
                    identity: KeycapTransformModifier(offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .center, opacity: 1)
                )
            )

        case .glue:
            // Sticky rubber Z-tilt + bottom-anchored vertical stretch
            return .asymmetric(
                insertion: .modifier(
                    active: Keycap3DModifier(angle: 18, axisX: 1.0, axisY: 0, axisZ: 0, perspective: 0.4, offsetX: 0, offsetY: 8, scaleX: 0.95, scaleY: 1.08, rotationZ: -7, anchor: .bottomLeading, opacity: 0),
                    identity: Keycap3DModifier(angle: 0, axisX: 1.0, axisY: 0, axisZ: 0, perspective: 0.4, offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .bottomLeading, opacity: 1)
                ),
                removal: .modifier(
                    active: Keycap3DModifier(angle: -14, axisX: 1.0, axisY: 0, axisZ: 0, perspective: 0.4, offsetX: 0, offsetY: -4, scaleX: 0.92, scaleY: 0.88, rotationZ: 4, anchor: .bottom, opacity: 0),
                    identity: Keycap3DModifier(angle: 0, axisX: 1.0, axisY: 0, axisZ: 0, perspective: 0.4, offsetX: 0, offsetY: 0, scaleX: 1, scaleY: 1, rotationZ: 0, anchor: .bottom, opacity: 1)
                )
            )
        }
    }
}

private struct KeycapTransformModifier: ViewModifier {
    let offsetX: CGFloat
    let offsetY: CGFloat
    let scaleX: CGFloat
    let scaleY: CGFloat
    let rotationZ: Double
    let anchor: UnitPoint
    let opacity: Double

    func body(content: Content) -> some View {
        content
            .scaleEffect(x: scaleX, y: scaleY, anchor: anchor)
            .rotationEffect(.degrees(rotationZ), anchor: anchor)
            .offset(x: offsetX, y: offsetY)
            .opacity(opacity)
    }
}

private struct Keycap3DModifier: ViewModifier {
    let angle: Double
    let axisX: CGFloat
    let axisY: CGFloat
    let axisZ: CGFloat
    let perspective: CGFloat
    let offsetX: CGFloat
    let offsetY: CGFloat
    let scaleX: CGFloat
    let scaleY: CGFloat
    let rotationZ: Double
    let anchor: UnitPoint
    let opacity: Double

    func body(content: Content) -> some View {
        content
            .scaleEffect(x: scaleX, y: scaleY, anchor: anchor)
            .rotationEffect(.degrees(rotationZ), anchor: anchor)
            .rotation3DEffect(
                .degrees(angle),
                axis: (x: axisX, y: axisY, z: axisZ),
                anchor: anchor,
                perspective: perspective
            )
            .offset(x: offsetX, y: offsetY)
            .opacity(opacity)
    }
}
