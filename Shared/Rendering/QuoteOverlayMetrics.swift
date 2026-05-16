import CoreGraphics
import SwiftUI

struct QuoteOverlayMetrics {
    let placement: QuoteOverlayPlacement
    let overlayRect: CGRect
    let innerInsets: EdgeInsets
    let contentSize: CGSize
    let textHorizontalAlignment: HorizontalAlignment
    let textAlignment: TextAlignment
    let contentAlignment: Alignment
    let cornerRadius: CGFloat
    let backgroundOpacity: Double

    init(size: CGSize, sizeClass: WidgetCardSizeClass, preferredAvoidRect: CGRect? = nil) {
        let candidate = Self.bestCandidate(
            from: Self.candidates(size: size, sizeClass: sizeClass),
            preferredAvoidRect: preferredAvoidRect
        )

        placement = candidate.placement
        overlayRect = candidate.overlayRect

        switch sizeClass {
        case .small:
            innerInsets = EdgeInsets(top: 5, leading: 6, bottom: 5, trailing: 6)
            textHorizontalAlignment = .center
            textAlignment = .center
            contentAlignment = .center
            cornerRadius = 8
            backgroundOpacity = 0.52
        case .medium:
            innerInsets = EdgeInsets(top: 8, leading: 10, bottom: 8, trailing: 10)
            textHorizontalAlignment = .leading
            textAlignment = .leading
            contentAlignment = .leading
            cornerRadius = 9
            backgroundOpacity = 0.56
        case .large:
            innerInsets = EdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12)
            textHorizontalAlignment = .leading
            textAlignment = .leading
            contentAlignment = .leading
            cornerRadius = 10
            backgroundOpacity = 0.54
        }

        contentSize = CGSize(
            width: max(0, overlayRect.width - innerInsets.leading - innerInsets.trailing),
            height: max(0, overlayRect.height - innerInsets.top - innerInsets.bottom)
        )
    }

    static func candidates(size: CGSize, sizeClass: WidgetCardSizeClass) -> [QuoteOverlayCandidate] {
        switch sizeClass {
        case .small:
            let horizontalInset: CGFloat = 10
            let verticalInset: CGFloat = 10
            let height = min(max(size.height * 0.29, 46), 54)
            let width = max(0, size.width - horizontalInset * 2)
            return [
                QuoteOverlayCandidate(
                    placement: .bottom,
                    overlayRect: CGRect(x: horizontalInset, y: max(0, size.height - verticalInset - height), width: width, height: height),
                    priority: 0
                ),
                QuoteOverlayCandidate(
                    placement: .top,
                    overlayRect: CGRect(x: horizontalInset, y: verticalInset, width: width, height: height),
                    priority: 1
                )
            ]
        case .medium:
            let edgeInset: CGFloat = 10
            let fullWidth = max(0, size.width - edgeInset * 2)
            let fullHeight = min(max(size.height * 0.48, 74), 86)
            let sideWidth = min(max(size.width * 0.54, 188), 216)
            let sideHeight = min(max(size.height * 0.64, 102), 118)
            return [
                QuoteOverlayCandidate(
                    placement: .bottom,
                    overlayRect: CGRect(x: edgeInset, y: max(0, size.height - edgeInset - fullHeight), width: fullWidth, height: fullHeight),
                    priority: 0
                ),
                QuoteOverlayCandidate(
                    placement: .top,
                    overlayRect: CGRect(x: edgeInset, y: edgeInset, width: fullWidth, height: fullHeight),
                    priority: 1
                ),
                QuoteOverlayCandidate(
                    placement: .trailing,
                    overlayRect: CGRect(x: max(0, size.width - edgeInset - sideWidth), y: max(0, (size.height - sideHeight) / 2), width: sideWidth, height: sideHeight),
                    priority: 2
                ),
                QuoteOverlayCandidate(
                    placement: .leading,
                    overlayRect: CGRect(x: edgeInset, y: max(0, (size.height - sideHeight) / 2), width: sideWidth, height: sideHeight),
                    priority: 3
                )
            ]
        case .large:
            let horizontalInset: CGFloat = 14
            let verticalInset: CGFloat = 14
            let sideInset: CGFloat = size.width > size.height * 1.25 ? 18 : 14
            let fullWidth = max(0, size.width - horizontalInset * 2)
            let fullHeight = min(max(size.height * 0.24, 88), 116)
            let sideWidth = size.width > size.height * 1.25
                ? min(max(size.width * 0.42, 260), 360)
                : min(max(size.width * 0.38, 172), 240)
            let sideHeight = size.width > size.height * 1.25
                ? min(max(size.height * 0.27, 100), 126)
                : min(max(size.height * 0.26, 96), 126)
            return [
                QuoteOverlayCandidate(
                    placement: .bottom,
                    overlayRect: CGRect(x: horizontalInset, y: max(0, size.height - verticalInset - fullHeight), width: fullWidth, height: fullHeight),
                    priority: 0
                ),
                QuoteOverlayCandidate(
                    placement: .top,
                    overlayRect: CGRect(x: horizontalInset, y: verticalInset, width: fullWidth, height: fullHeight),
                    priority: 1
                ),
                QuoteOverlayCandidate(
                    placement: .trailing,
                    overlayRect: CGRect(x: max(0, size.width - sideInset - sideWidth), y: max(0, (size.height - sideHeight) / 2), width: sideWidth, height: sideHeight),
                    priority: 2
                ),
                QuoteOverlayCandidate(
                    placement: .leading,
                    overlayRect: CGRect(x: sideInset, y: max(0, (size.height - sideHeight) / 2), width: sideWidth, height: sideHeight),
                    priority: 3
                )
            ]
        }
    }

    static func bestCandidate(from candidates: [QuoteOverlayCandidate], preferredAvoidRect: CGRect?) -> QuoteOverlayCandidate {
        guard let avoidRect = preferredAvoidRect, var best = candidates.first else {
            return candidates[0]
        }

        for candidate in candidates.dropFirst() where candidate.isBetter(than: best, avoiding: avoidRect) {
            best = candidate
        }

        return best
    }

    static func overlapTolerance(for avoidRect: CGRect) -> CGFloat {
        max(120, avoidRect.positiveArea * 0.03)
    }
}

enum QuoteOverlayPlacement {
    case top
    case bottom
    case leading
    case trailing
}

struct QuoteOverlayCandidate {
    let placement: QuoteOverlayPlacement
    let overlayRect: CGRect
    let priority: Int

    func overlapArea(with rect: CGRect) -> CGFloat {
        overlayRect.intersectionArea(with: rect)
    }

    fileprivate func isBetter(than other: QuoteOverlayCandidate, avoiding avoidRect: CGRect) -> Bool {
        let tolerance = QuoteOverlayMetrics.overlapTolerance(for: avoidRect)
        let overlap = overlapArea(with: avoidRect)
        let otherOverlap = other.overlapArea(with: avoidRect)

        if overlap + tolerance < otherOverlap {
            return true
        }

        if abs(overlap - otherOverlap) <= tolerance {
            if overlayRect.width > other.overlayRect.width + 1 {
                return true
            }

            if abs(overlayRect.width - other.overlayRect.width) <= 1 {
                return priority < other.priority
            }
        }

        return false
    }
}

struct InfoOverlayMetrics {
    let overlayRect: CGRect
    let innerInsets: EdgeInsets
    let cornerRadius: CGFloat
    let backgroundOpacity: Double

    init(size: CGSize, sizeClass: WidgetCardSizeClass) {
        switch sizeClass {
        case .small:
            innerInsets = EdgeInsets(top: 5, leading: 7, bottom: 5, trailing: 7)
            cornerRadius = 7
            backgroundOpacity = 0.42
            overlayRect = Self.bottomLeadingRect(size: size, widthRatio: 0.66, minWidth: 96, maxWidth: 126, height: 28, inset: 10)
        case .medium:
            innerInsets = EdgeInsets(top: 6, leading: 10, bottom: 6, trailing: 10)
            cornerRadius = 8
            backgroundOpacity = 0.42
            overlayRect = Self.bottomLeadingRect(size: size, widthRatio: 0.42, minWidth: 132, maxWidth: 168, height: 32, inset: 12)
        case .large:
            innerInsets = EdgeInsets(top: 7, leading: 10, bottom: 7, trailing: 10)
            cornerRadius = 8
            backgroundOpacity = 0.42
            overlayRect = Self.bottomLeadingRect(size: size, widthRatio: 0.36, minWidth: 150, maxWidth: 220, height: 34, inset: 16)
        }
    }

    private static func bottomLeadingRect(
        size: CGSize,
        widthRatio: CGFloat,
        minWidth: CGFloat,
        maxWidth: CGFloat,
        height: CGFloat,
        inset: CGFloat
    ) -> CGRect {
        let width = min(max(size.width * widthRatio, minWidth), min(maxWidth, max(0, size.width - inset * 2)))
        return CGRect(
            x: inset,
            y: max(0, size.height - inset - height),
            width: width,
            height: height
        )
    }
}

extension CGRect {
    var positiveArea: CGFloat {
        max(0, width) * max(0, height)
    }

    func intersectionArea(with rect: CGRect) -> CGFloat {
        let intersection = intersection(rect)
        guard !intersection.isNull, !intersection.isEmpty else {
            return 0
        }

        return intersection.positiveArea
    }
}
