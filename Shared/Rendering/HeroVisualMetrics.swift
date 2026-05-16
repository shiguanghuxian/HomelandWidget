import CoreGraphics
import SwiftUI

struct HeroVisualMetrics {
    let subjectRect: CGRect
    let topShadeOpacity: Double
    let bottomShadeOpacity: Double

    init(
        size: CGSize,
        sizeClass: WidgetCardSizeClass,
        symbol: HomelandSymbol,
        hasTextOverlay: Bool
    ) {
        let aspectRatio = symbol.officialAspectRatio
        let safeInsets = Self.subjectSafeInsets(sizeClass: sizeClass, symbol: symbol)
        let safeRect = CGRect(origin: .zero, size: size).inset(by: safeInsets)
        let base = max(0, min(safeRect.width / aspectRatio, safeRect.height) * Self.subjectScale(
            sizeClass: sizeClass,
            symbol: symbol
        ))
        let subjectSize = CGSize(width: base * aspectRatio, height: base)

        subjectRect = CGRect(
            x: safeRect.midX - subjectSize.width / 2,
            y: safeRect.midY - subjectSize.height / 2,
            width: subjectSize.width,
            height: subjectSize.height
        )

        topShadeOpacity = hasTextOverlay ? 0.14 : 0.06
        bottomShadeOpacity = hasTextOverlay ? 0.46 : 0.20
    }

    static func subjectSafeInsets(sizeClass: WidgetCardSizeClass, symbol: HomelandSymbol) -> EdgeInsets {
        switch sizeClass {
        case .small:
            return EdgeInsets(top: 22, leading: 22, bottom: 22, trailing: 22)
        case .medium:
            return symbol.isWideMark
                ? EdgeInsets(top: 24, leading: 30, bottom: 24, trailing: 30)
                : EdgeInsets(top: 26, leading: 30, bottom: 26, trailing: 30)
        case .large:
            return symbol.isWideMark
                ? EdgeInsets(top: 32, leading: 38, bottom: 32, trailing: 38)
                : EdgeInsets(top: 36, leading: 38, bottom: 36, trailing: 38)
        }
    }

    static func subjectScale(sizeClass: WidgetCardSizeClass, symbol: HomelandSymbol) -> CGFloat {
        switch sizeClass {
        case .small:
            return symbol.isWideMark ? 0.86 : 0.84
        case .medium:
            return symbol.isWideMark ? 0.90 : 0.88
        case .large:
            return symbol.isWideMark ? 0.90 : 0.88
        }
    }
}

extension HomelandSymbol {
    var officialAspectRatio: CGFloat {
        switch self {
        case .nationalFlag, .partyFlag:
            1024.0 / 683.0
        case .youngPioneersFlag:
            1024.0 / 768.0
        case .redScarf:
            579.0 / 448.0
        case .nationalEmblem, .partyEmblem:
            1.0
        case .youngPioneersEmblem:
            835.0 / 1024.0
        }
    }

    var isWideMark: Bool {
        switch self {
        case .nationalFlag, .partyFlag, .youngPioneersFlag, .redScarf:
            true
        case .nationalEmblem, .partyEmblem, .youngPioneersEmblem:
            false
        }
    }
}

extension CGRect {
    func inset(by insets: EdgeInsets) -> CGRect {
        CGRect(
            x: minX + insets.leading,
            y: minY + insets.top,
            width: max(0, width - insets.leading - insets.trailing),
            height: max(0, height - insets.top - insets.bottom)
        )
    }
}
