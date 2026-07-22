import CoreGraphics
import Foundation

struct WallpaperTextPlacement: Hashable, Sendable {
    var centerX: CGFloat
    var centerY: CGFloat

    init(centerX: CGFloat = 0.5, centerY: CGFloat = 0.82) {
        self.centerX = Self.clampedNormalizedCenter(centerX)
        self.centerY = Self.clampedNormalizedCenter(centerY)
    }

    static let `default` = WallpaperTextPlacement()

    static func clampedNormalizedCenter(_ value: CGFloat) -> CGFloat {
        min(1, max(0, value))
    }

    static func preset(anchor: WallpaperAnchor) -> WallpaperTextPlacement {
        let point = anchor.textNormalizedPoint
        return WallpaperTextPlacement(centerX: point.x, centerY: point.y)
    }
}

extension WallpaperAnchor {
    static func nearest(to placement: WallpaperTextPlacement, tolerance: CGFloat = 0.045) -> WallpaperAnchor? {
        allCases.min { first, second in
            first.textNormalizedPoint.distance(to: CGPoint(x: placement.centerX, y: placement.centerY))
                < second.textNormalizedPoint.distance(to: CGPoint(x: placement.centerX, y: placement.centerY))
        }.flatMap { anchor in
            anchor.textNormalizedPoint.distance(to: CGPoint(x: placement.centerX, y: placement.centerY)) <= tolerance ? anchor : nil
        }
    }

    fileprivate var textNormalizedPoint: CGPoint {
        switch self {
        case .topLeading:
            CGPoint(x: 0, y: 0)
        case .top:
            CGPoint(x: 0.5, y: 0)
        case .topTrailing:
            CGPoint(x: 1, y: 0)
        case .leading:
            CGPoint(x: 0, y: 0.5)
        case .center:
            CGPoint(x: 0.5, y: 0.5)
        case .trailing:
            CGPoint(x: 1, y: 0.5)
        case .bottomLeading:
            CGPoint(x: 0, y: 1)
        case .bottom:
            CGPoint(x: 0.5, y: 1)
        case .bottomTrailing:
            CGPoint(x: 1, y: 1)
        }
    }
}
