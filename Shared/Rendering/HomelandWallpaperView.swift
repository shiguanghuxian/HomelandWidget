import SwiftUI

#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

struct HomelandWallpaperView: View {
    let config: WallpaperRenderConfig

    var body: some View {
        WallpaperCanvasContent(config: config, canvasSize: config.outputSize)
        .frame(width: config.outputSize.width, height: config.outputSize.height)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: String {
        [
            config.asset.accessibilityLabel,
            config.maoQuote?.text,
            config.encouragementText
        ].compactMap { $0 }.joined(separator: "，")
    }
}

struct WallpaperThumbnailCanvas: View {
    let config: WallpaperRenderConfig

    var body: some View {
        GeometryReader { proxy in
            let canvasSize = WallpaperDisplayCanvas.canvasSize(
                for: config.outputSize,
                in: proxy.size
            )

            WallpaperCanvasContent(config: config, canvasSize: canvasSize)
                .frame(width: canvasSize.width, height: canvasSize.height)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .aspectRatio(config.outputSize.width / config.outputSize.height, contentMode: .fit)
    }
}

struct WallpaperDisplayCanvas: View {
    let config: WallpaperRenderConfig

    var body: some View {
        GeometryReader { proxy in
            let canvasSize = Self.canvasSize(for: config.outputSize, in: proxy.size)

            WallpaperCanvasContent(config: config, canvasSize: canvasSize)
                .frame(width: canvasSize.width, height: canvasSize.height)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .aspectRatio(config.outputSize.width / config.outputSize.height, contentMode: .fit)
    }

    static func canvasSize(for outputSize: CGSize, in containerSize: CGSize) -> CGSize {
        guard outputSize.width > 0, outputSize.height > 0, containerSize.width > 0, containerSize.height > 0 else {
            return .zero
        }

        let outputAspectRatio = outputSize.width / outputSize.height
        let containerAspectRatio = containerSize.width / max(containerSize.height, 1)

        if containerAspectRatio > outputAspectRatio {
            return CGSize(width: containerSize.height * outputAspectRatio, height: containerSize.height)
        }

        return CGSize(width: containerSize.width, height: containerSize.width / outputAspectRatio)
    }
}

private struct WallpaperCanvasContent: View {
    let config: WallpaperRenderConfig
    let canvasSize: CGSize

    var body: some View {
        let metrics = WallpaperLayoutMetrics(
            size: canvasSize,
            symbol: config.asset.symbol,
            placement: config.placement,
            textPlacement: config.textPlacement,
            textScale: config.textScale
        )

        ZStack {
            WallpaperBackgroundVisual(config: config)
                .zIndex(0)

            WallpaperSymbolLayer(symbol: config.asset.symbol, contentMode: .fit)
                .frame(width: metrics.subjectRect.width, height: metrics.subjectRect.height)
                .position(x: metrics.subjectRect.midX, y: metrics.subjectRect.midY)
                .shadow(color: .black.opacity(0.30), radius: metrics.shadowRadius, y: metrics.shadowOffset)
                .accessibilityHidden(true)
                .zIndex(10)

            if config.showsText {
                WallpaperTextOverlay(config: config, canvasSize: canvasSize)
                    .frame(width: metrics.textRect.width, height: metrics.textRect.height)
                    .position(x: metrics.textRect.midX, y: metrics.textRect.midY)
                    .zIndex(20)
            }
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
        .clipped()
    }
}

private struct WallpaperBackgroundVisual: View {
    let config: WallpaperRenderConfig

    var body: some View {
        ZStack {
            backgroundLayer
                .scaleEffect(backgroundScale)
                .blur(radius: config.backgroundBlurRadius)
                .zIndex(0)

            if config.showsSymbolBackdrop {
                WallpaperSymbolBackdropLayer(symbol: config.asset.symbol)
                    .zIndex(1)
            }
        }
        .clipped()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var backgroundLayer: some View {
        switch config.backgroundSource {
        case .builtInAsset:
            WallpaperBuiltInBackgroundImage(asset: config.asset)
        case .customImageFile(let url):
            WallpaperCustomBackgroundImage(url: url)
        }
    }

    private var backgroundScale: CGFloat {
        config.backgroundBlurRadius > 0 ? 1 + min(config.backgroundBlurRadius / 700, 0.045) : 1
    }
}

private struct WallpaperBuiltInBackgroundImage: View {
    let asset: HomelandAsset

    var body: some View {
        GeometryReader { proxy in
            Image(asset.backgroundImageName)
                .resizable()
                .scaledToFill()
                .frame(width: proxy.size.width, height: proxy.size.height)
                .clipped()
        }
    }
}

private struct WallpaperCustomBackgroundImage: View {
    let url: URL

    var body: some View {
        GeometryReader { proxy in
            platformImage
                .resizable()
                .scaledToFill()
                .frame(width: proxy.size.width, height: proxy.size.height)
                .clipped()
        }
    }

    private var platformImage: Image {
#if os(iOS)
        if let image = UIImage(contentsOfFile: url.path) {
            Image(uiImage: image)
        } else {
            Image(systemName: "photo")
        }
#elseif os(macOS)
        if let image = NSImage(contentsOf: url) {
            Image(nsImage: image)
        } else {
            Image(systemName: "photo")
        }
#else
        Image(systemName: "photo")
#endif
    }
}

struct WallpaperLayoutMetrics {
    let subjectRect: CGRect
    let textRect: CGRect
    let shadowRadius: CGFloat
    let shadowOffset: CGFloat

    init(
        size: CGSize,
        symbol: HomelandSymbol,
        placement: WallpaperPlacement,
        textPlacement: WallpaperTextPlacement = .default,
        textScale: CGFloat = WallpaperRenderConfig.defaultTextScale
    ) {
        let canvas = CGRect(origin: .zero, size: size)
        let safeRect = Self.subjectSafeRect(in: canvas)
        let subjectSize = Self.subjectSize(in: safeRect, symbol: symbol, placement: placement)
        let center = Self.subjectCenter(in: safeRect, subjectSize: subjectSize, placement: placement)

        subjectRect = CGRect(
            x: center.x - subjectSize.width / 2,
            y: center.y - subjectSize.height / 2,
            width: subjectSize.width,
            height: subjectSize.height
        )

        let textSize = Self.textSize(in: canvas, textScale: textScale)
        let textSafeRect = Self.textSafeRect(in: canvas)
        let textCenter = Self.textCenter(in: textSafeRect, textSize: textSize, placement: textPlacement)
        textRect = CGRect(
            x: textCenter.x - textSize.width / 2,
            y: textCenter.y - textSize.height / 2,
            width: textSize.width,
            height: textSize.height
        )

        shadowRadius = max(18, min(size.width * 0.035, 48))
        shadowOffset = max(8, min(size.height * 0.010, 24))
    }

    static func subjectSafeRect(in canvas: CGRect) -> CGRect {
        let horizontalInset = min(max(canvas.width * 0.012, 8), 28)
        let topInset = min(max(canvas.height * 0.012, 12), 36)
        let bottomInset = min(max(canvas.height * 0.014, 12), 42)
        return canvas.insetBy(dx: horizontalInset, dy: 0)
            .insetBy(top: topInset, left: 0, bottom: bottomInset, right: 0)
    }

    static func textSafeRect(in canvas: CGRect) -> CGRect {
        let horizontalInset = min(max(canvas.width * 0.024, 14), 64)
        let topInset = min(max(canvas.height * 0.030, 16), 72)
        let bottomInset = min(max(canvas.height * 0.030, 16), 88)
        return canvas.insetBy(dx: horizontalInset, dy: 0)
            .insetBy(top: topInset, left: 0, bottom: bottomInset, right: 0)
    }

    static func placementByDraggingSubject(
        from placement: WallpaperPlacement,
        canvasSize: CGSize,
        symbol: HomelandSymbol,
        translation: CGSize
    ) -> WallpaperPlacement {
        let currentMetrics = WallpaperLayoutMetrics(size: canvasSize, symbol: symbol, placement: placement)
        let proposedCenter = CGPoint(
            x: currentMetrics.subjectRect.midX + translation.width,
            y: currentMetrics.subjectRect.midY + translation.height
        )

        return placementForSubjectCenter(
            proposedCenter,
            subjectScale: placement.subjectScale,
            canvasSize: canvasSize,
            symbol: symbol
        )
    }

    static func placementForSubjectCenter(
        _ center: CGPoint,
        subjectScale: CGFloat,
        canvasSize: CGSize,
        symbol: HomelandSymbol
    ) -> WallpaperPlacement {
        let canvas = CGRect(origin: .zero, size: canvasSize)
        let safeRect = subjectSafeRect(in: canvas)
        let clampedScale = WallpaperPlacement.clampedSubjectScale(subjectScale)
        let measuringPlacement = WallpaperPlacement(subjectScale: clampedScale)
        let subjectSize = subjectSize(in: safeRect, symbol: symbol, placement: measuringPlacement)
        let halfWidth = subjectSize.width / 2
        let halfHeight = subjectSize.height / 2
        let clampedCenter = CGPoint(
            x: min(max(center.x, safeRect.minX + halfWidth), safeRect.maxX - halfWidth),
            y: min(max(center.y, safeRect.minY + halfHeight), safeRect.maxY - halfHeight)
        )

        return placementForClampedCenter(
            clampedCenter,
            subjectScale: clampedScale,
            safeRect: safeRect
        )
    }

    static func placementByDraggingText(
        from placement: WallpaperTextPlacement,
        canvasSize: CGSize,
        translation: CGSize,
        textScale: CGFloat = WallpaperRenderConfig.defaultTextScale
    ) -> WallpaperTextPlacement {
        let currentMetrics = WallpaperLayoutMetrics(
            size: canvasSize,
            symbol: .nationalEmblem,
            placement: .default,
            textPlacement: placement,
            textScale: textScale
        )
        let proposedCenter = CGPoint(
            x: currentMetrics.textRect.midX + translation.width,
            y: currentMetrics.textRect.midY + translation.height
        )

        return placementForTextCenter(
            proposedCenter,
            canvasSize: canvasSize,
            textPlacement: placement,
            textScale: textScale
        )
    }

    private static func subjectSize(
        in safeRect: CGRect,
        symbol: HomelandSymbol,
        placement: WallpaperPlacement
    ) -> CGSize {
        let aspectRatio = symbol.officialAspectRatio
        let subjectHeight = min(safeRect.width / aspectRatio, safeRect.height) * placement.subjectScale
        return CGSize(width: subjectHeight * aspectRatio, height: subjectHeight)
    }

    private static func subjectCenter(
        in safeRect: CGRect,
        subjectSize: CGSize,
        placement: WallpaperPlacement
    ) -> CGPoint {
        let proposed = CGPoint(
            x: safeRect.minX + safeRect.width * placement.centerX,
            y: safeRect.minY + safeRect.height * placement.centerY
        )
        let halfWidth = subjectSize.width / 2
        let halfHeight = subjectSize.height / 2

        return CGPoint(
            x: min(max(proposed.x, safeRect.minX + halfWidth), safeRect.maxX - halfWidth),
            y: min(max(proposed.y, safeRect.minY + halfHeight), safeRect.maxY - halfHeight)
        )
    }

    private static func textSize(in canvas: CGRect, textScale: CGFloat) -> CGSize {
        let clampedScale = WallpaperRenderConfig.clampedTextScale(textScale)
        let safeRect = textSafeRect(in: canvas)
        let textWidth = min(canvas.width * 0.34 * clampedScale, 760, safeRect.width * 0.42)
        let textHeight = min(max(canvas.height * 0.105 * clampedScale, 96), 280)
        return CGSize(width: textWidth, height: textHeight)
    }

    private static func textCenter(
        in safeRect: CGRect,
        textSize: CGSize,
        placement: WallpaperTextPlacement
    ) -> CGPoint {
        let proposed = CGPoint(
            x: safeRect.minX + safeRect.width * placement.centerX,
            y: safeRect.minY + safeRect.height * placement.centerY
        )
        let halfWidth = textSize.width / 2
        let halfHeight = textSize.height / 2

        return CGPoint(
            x: min(max(proposed.x, safeRect.minX + halfWidth), safeRect.maxX - halfWidth),
            y: min(max(proposed.y, safeRect.minY + halfHeight), safeRect.maxY - halfHeight)
        )
    }

    static func placementForTextCenter(
        _ center: CGPoint,
        canvasSize: CGSize,
        textPlacement: WallpaperTextPlacement,
        textScale: CGFloat = WallpaperRenderConfig.defaultTextScale
    ) -> WallpaperTextPlacement {
        let canvas = CGRect(origin: .zero, size: canvasSize)
        let safeRect = textSafeRect(in: canvas)
        let textSize = textSize(in: canvas, textScale: textScale)
        let halfWidth = textSize.width / 2
        let halfHeight = textSize.height / 2
        let clampedCenter = CGPoint(
            x: min(max(center.x, safeRect.minX + halfWidth), safeRect.maxX - halfWidth),
            y: min(max(center.y, safeRect.minY + halfHeight), safeRect.maxY - halfHeight)
        )
        let normalizedX = safeRect.width > 0 ? (clampedCenter.x - safeRect.minX) / safeRect.width : textPlacement.centerX
        let normalizedY = safeRect.height > 0 ? (clampedCenter.y - safeRect.minY) / safeRect.height : textPlacement.centerY

        return WallpaperTextPlacement(centerX: normalizedX, centerY: normalizedY)
    }

    private static func placementForClampedCenter(
        _ center: CGPoint,
        subjectScale: CGFloat,
        safeRect: CGRect
    ) -> WallpaperPlacement {
        let normalizedX = safeRect.width > 0 ? (center.x - safeRect.minX) / safeRect.width : 0.5
        let normalizedY = safeRect.height > 0 ? (center.y - safeRect.minY) / safeRect.height : 0.5

        return WallpaperPlacement(
            centerX: normalizedX,
            centerY: normalizedY,
            subjectScale: subjectScale
        )
    }
}

private struct WallpaperSymbolLayer: View {
    let symbol: HomelandSymbol
    let contentMode: SymbolMarkContentMode

    @ViewBuilder
    var body: some View {
        if let imageName = symbol.officialImageName {
            platformSymbolImage(named: imageName)
        } else {
            HomelandSymbolMark(symbol: symbol, contentMode: contentMode, renderStyle: .fullColor)
        }
    }

    @ViewBuilder
    private func platformSymbolImage(named imageName: String) -> some View {
#if os(iOS)
        if let image = UIImage(named: imageName, in: .main, compatibleWith: nil) ?? UIImage(named: imageName) {
            Image(uiImage: image)
                .renderingMode(.original)
                .resizable()
                .aspectRatio(symbol.officialAspectRatio, contentMode: imageContentMode)
        } else {
            HomelandSymbolMark(symbol: symbol, contentMode: contentMode, renderStyle: .fullColor)
        }
#elseif os(macOS)
        if let image = NSImage(named: imageName) {
            Image(nsImage: image)
                .renderingMode(.original)
                .resizable()
                .aspectRatio(symbol.officialAspectRatio, contentMode: imageContentMode)
        } else {
            HomelandSymbolMark(symbol: symbol, contentMode: contentMode, renderStyle: .fullColor)
        }
#else
        HomelandSymbolMark(symbol: symbol, contentMode: contentMode, renderStyle: .fullColor)
#endif
    }

    private var imageContentMode: ContentMode {
        contentMode == .fit ? .fit : .fill
    }
}

private struct WallpaperSymbolBackdropLayer: View {
    let symbol: HomelandSymbol

    var body: some View {
        GeometryReader { proxy in
            WallpaperSymbolLayer(symbol: symbol, contentMode: .fill)
                .frame(width: proxy.size.width, height: proxy.size.height)
                .scaleEffect(backdropScale)
                .blur(radius: blurRadius)
                .opacity(opacity)
                .clipped()
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var backdropScale: CGFloat {
        symbol.backgroundKind == .emblemLandmark ? 1.18 : 1.10
    }

    private var blurRadius: CGFloat {
        symbol.backgroundKind == .emblemLandmark ? 28 : 22
    }

    private var opacity: Double {
        symbol.backgroundKind == .emblemLandmark ? 0.24 : 0.28
    }
}

private struct WallpaperTextOverlay: View {
    let config: WallpaperRenderConfig
    let canvasSize: CGSize

    var body: some View {
        VStack(spacing: 10) {
            if let quote = config.maoQuote {
                Text(quote.text)
                    .font(.system(size: quoteFontSize, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.97))
                    .lineLimit(2)
                    .minimumScaleFactor(0.62)
                    .allowsTightening(true)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let encouragementText = config.encouragementText {
                Text(encouragementText)
                    .font(.system(size: encouragementFontSize, weight: .medium))
                    .foregroundStyle(Color(red: 1.0, green: 0.82, blue: 0.34).opacity(0.96))
                    .lineLimit(1)
                    .minimumScaleFactor(0.58)
                    .allowsTightening(true)
            }
        }
        .padding(.horizontal, max(canvasSize.width * 0.034, 6))
        .padding(.vertical, max(canvasSize.height * 0.014, 5))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .shadow(color: .black.opacity(0.54), radius: 5, y: 2)
    }

    private var quoteFontSize: CGFloat {
        max(8, min(max(canvasSize.width * 0.034, 9) * config.textScale, 56))
    }

    private var encouragementFontSize: CGFloat {
        max(7, min(max(canvasSize.width * 0.030, 8) * config.textScale, 48))
    }
}

private extension CGRect {
    func insetBy(top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) -> CGRect {
        CGRect(
            x: minX + left,
            y: minY + top,
            width: max(0, width - left - right),
            height: max(0, height - top - bottom)
        )
    }
}
