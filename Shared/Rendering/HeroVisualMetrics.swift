import CoreGraphics
import SwiftUI

struct HeroVisualMetrics {
    let subjectRect: CGRect

    init(
        size: CGSize,
        sizeClass: WidgetCardSizeClass,
        symbol: HomelandSymbol,
        hasTextOverlay: Bool
    ) {
        let aspectRatio = symbol.officialAspectRatio
        let safeRect = Self.visibleSafeRect(size: size, sizeClass: sizeClass, symbol: symbol)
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
    }

    static func subjectSafeInsets(size: CGSize, sizeClass: WidgetCardSizeClass, symbol: HomelandSymbol) -> EdgeInsets {
        let cornerRadius = visibleCornerRadius(size: size, sizeClass: sizeClass)
        let inset: CGFloat

        if sizeClass == .small {
            inset = ceil(cornerRadius * 0.58) + 7
        } else if isExtraLargeSize(size) {
            inset = ceil(cornerRadius * 0.40) + 5
        } else if sizeClass == .large {
            inset = ceil(cornerRadius * 0.52) + 7
        } else {
            inset = ceil(cornerRadius * 0.36) + 3
        }

        let symbolInset = symbol.isWideMark ? inset : inset + emblemInsetAdjustment(size: size, sizeClass: sizeClass)

        return EdgeInsets(top: symbolInset, leading: symbolInset, bottom: symbolInset, trailing: symbolInset)
    }

    static func visibleSafeRect(size: CGSize, sizeClass: WidgetCardSizeClass, symbol: HomelandSymbol) -> CGRect {
        CGRect(origin: .zero, size: size).inset(by: subjectSafeInsets(size: size, sizeClass: sizeClass, symbol: symbol))
    }

    static func subjectSafeInsets(sizeClass: WidgetCardSizeClass, symbol: HomelandSymbol) -> EdgeInsets {
        subjectSafeInsets(size: representativeSize(for: sizeClass), sizeClass: sizeClass, symbol: symbol)
    }

    static func subjectScale(sizeClass: WidgetCardSizeClass, symbol: HomelandSymbol) -> CGFloat {
        1.0
    }

    private static func visibleCornerRadius(size: CGSize, sizeClass: WidgetCardSizeClass) -> CGFloat {
        if isExtraLargeSize(size) {
            return 32
        }

        switch sizeClass {
        case .small:
            return 24
        case .medium:
            return 26
        case .large:
            return 30
        }
    }

    private static func representativeSize(for sizeClass: WidgetCardSizeClass) -> CGSize {
        switch sizeClass {
        case .small:
            return CGSize(width: 170, height: 170)
        case .medium:
            return CGSize(width: 360, height: 170)
        case .large:
            return CGSize(width: 360, height: 376)
        }
    }

    private static func isExtraLargeSize(_ size: CGSize) -> Bool {
        size.width >= 700 && size.height >= 300
    }

    private static func emblemInsetAdjustment(size: CGSize, sizeClass: WidgetCardSizeClass) -> CGFloat {
        if sizeClass == .small || (sizeClass == .large && !isExtraLargeSize(size)) {
            return 3
        }

        return 0
    }
}

extension HomelandSymbol {
    var officialAspectRatio: CGFloat {
        switch self {
        case .nationalFlag, .partyFlag:
            1024.0 / 683.0
        case .youngPioneersFlag:
            1024.0 / 768.0
        case .nationalEmblem, .partyEmblem:
            1.0
        case .youngPioneersEmblem:
            835.0 / 1024.0
        }
    }

    var isWideMark: Bool {
        switch self {
        case .nationalFlag, .partyFlag, .youngPioneersFlag:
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
