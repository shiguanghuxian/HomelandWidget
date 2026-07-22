import CoreGraphics
import Foundation

enum WallpaperAnchor: String, CaseIterable, Identifiable, Hashable, Sendable {
    case topLeading
    case top
    case topTrailing
    case leading
    case center
    case trailing
    case bottomLeading
    case bottom
    case bottomTrailing

    var id: String { rawValue }

    var title: String {
        switch self {
        case .topLeading: "左上"
        case .top: "上"
        case .topTrailing: "右上"
        case .leading: "左"
        case .center: "中"
        case .trailing: "右"
        case .bottomLeading: "左下"
        case .bottom: "下"
        case .bottomTrailing: "右下"
        }
    }

    var normalizedPoint: CGPoint {
        switch self {
        case .topLeading:
            CGPoint(x: 0.18, y: 0.24)
        case .top:
            CGPoint(x: 0.50, y: 0.24)
        case .topTrailing:
            CGPoint(x: 0.82, y: 0.24)
        case .leading:
            CGPoint(x: 0.18, y: 0.50)
        case .center:
            CGPoint(x: 0.50, y: 0.50)
        case .trailing:
            CGPoint(x: 0.82, y: 0.50)
        case .bottomLeading:
            CGPoint(x: 0.18, y: 0.76)
        case .bottom:
            CGPoint(x: 0.50, y: 0.76)
        case .bottomTrailing:
            CGPoint(x: 0.82, y: 0.76)
        }
    }

    static func nearest(to placement: WallpaperPlacement, tolerance: CGFloat = 0.035) -> WallpaperAnchor? {
        allCases.min { first, second in
            first.normalizedPoint.distance(to: CGPoint(x: placement.centerX, y: placement.centerY))
                < second.normalizedPoint.distance(to: CGPoint(x: placement.centerX, y: placement.centerY))
        }.flatMap { anchor in
            anchor.normalizedPoint.distance(to: CGPoint(x: placement.centerX, y: placement.centerY)) <= tolerance ? anchor : nil
        }
    }
}

struct WallpaperPlacement: Hashable, Sendable {
    var centerX: CGFloat
    var centerY: CGFloat
    var subjectScale: CGFloat

    init(
        centerX: CGFloat = 0.5,
        centerY: CGFloat = 0.5,
        subjectScale: CGFloat = 0.96
    ) {
        self.centerX = Self.clampedNormalizedCenter(centerX)
        self.centerY = Self.clampedNormalizedCenter(centerY)
        self.subjectScale = Self.clampedSubjectScale(subjectScale)
    }

    static let `default` = WallpaperPlacement()

    static func clampedNormalizedCenter(_ value: CGFloat) -> CGFloat {
        min(1, max(0, value))
    }

    static func clampedSubjectScale(_ value: CGFloat) -> CGFloat {
        min(1, max(0.10, value))
    }

    static func preset(anchor: WallpaperAnchor, subjectScale: CGFloat) -> WallpaperPlacement {
        let point = anchor.normalizedPoint
        return WallpaperPlacement(
            centerX: point.x,
            centerY: point.y,
            subjectScale: subjectScale
        )
    }
}

struct WallpaperOutputSize: Hashable, Sendable {
    var size: CGSize

    init(size: CGSize, orientation: WallpaperOutputOrientation = .portrait) {
        let normalizedWidth = max(1, size.width)
        let normalizedHeight = max(1, size.height)
        let shortSide = min(normalizedWidth, normalizedHeight)
        let longSide = max(normalizedWidth, normalizedHeight)

        switch orientation {
        case .portrait:
            self.size = CGSize(width: shortSide, height: longSide)
        case .landscape:
            self.size = CGSize(width: longSide, height: shortSide)
        case .automatic:
            self.size = CGSize(width: normalizedWidth, height: normalizedHeight)
        }
    }

    static let fallbackPortrait = WallpaperOutputSize(size: CGSize(width: 1290, height: 2796))
    static let fallbackLandscape = WallpaperOutputSize(
        size: CGSize(width: 3840, height: 2160),
        orientation: .landscape
    )
}

enum WallpaperOutputOrientation: Sendable {
    case portrait
    case landscape
    case automatic
}

extension CGPoint {
    func distance(to other: CGPoint) -> CGFloat {
        hypot(x - other.x, y - other.y)
    }
}
