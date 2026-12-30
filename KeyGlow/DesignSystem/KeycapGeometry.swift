import Foundation

struct KeycapGeometry: Equatable {
    enum Legend: Equatable {
        case centered, symbolOrShortText, stacked(leading: Bool)
    }

    let size: CGSize
    let legend: Legend
    let fontSize: CGFloat
    let cornerRadius: CGFloat
    private let sideInset: CGFloat
    private let depth: CGFloat

    init(category: KeyTokenCategory, unit: CGFloat) {
        let metrics = Self.metrics(for: category)
        size = CGSize(width: unit * metrics.width, height: unit * metrics.height)
        fontSize = unit * metrics.font
        legend = metrics.legend
        cornerRadius = min(unit * 0.16, size.height * 0.22)
        sideInset = unit * 0.043
        depth = min(unit * 0.145, size.height * 0.19)
    }

    private static func metrics(for category: KeyTokenCategory) -> (
        width: CGFloat, height: CGFloat, font: CGFloat, legend: Legend
    ) {
        switch category {
        case .character:
            return (1, 1, 0.43, .centered)
        case .space:
            return (3.42, 1, 0.23, .centered)
        case .verticalArrow:
            return (1, 0.5, 0.26, .symbolOrShortText)
        case .horizontalArrow:
            return (1, 1, 0.34, .symbolOrShortText)
        case .function:
            return (1, 0.68, 0.29, .symbolOrShortText)
        case .modifier(.shift):
            return (2.25, 1, 0.215, .stacked(leading: true))
        case .modifier(.capsLock):
            return (1.85, 1, 0.215, .stacked(leading: false))
        case .modifier:
            return (1.35, 1, 0.215, .stacked(leading: false))
        case .tab:
            return (1.5, 1, 0.215, .stacked(leading: true))
        case .returnKey:
            return (2.15, 1, 0.215, .stacked(leading: false))
        case .delete:
            return (1.65, 1, 0.215, .stacked(leading: false))
        case .escape:
            return (1.3, 1, 0.215, .stacked(leading: true))
        case .navigation, .utility:
            return (1.35, 1, 0.215, .stacked(leading: false))
        }
    }

    func face(pressed: Bool) -> CGRect {
        CGRect(x: sideInset, y: pressed ? depth * 0.61 : 0,
               width: size.width - 2 * sideInset, height: size.height - depth)
    }
}

extension KeyToken {
    func geometry(for keySize: KeySize) -> KeycapGeometry {
        KeycapGeometry(category: category, unit: keySize.baseHeight)
    }
}
