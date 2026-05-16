import SwiftUI

#if canImport(WidgetKit)
import WidgetKit
#endif

struct HomelandWidgetCard: View {
    let asset: HomelandAsset
    let infoMode: InfoMode
    let layout: WidgetLayout
    let date: Date
    var maoQuote: MaoQuote? = nil
    var encouragementText: String? = nil
    var isPreview: Bool = false
    var renderStyle: HomelandWidgetRenderStyle = .fullColor

    private var event: FestivalEvent? {
        FestivalCalendar.event(on: date)
    }

    private var hasMaoQuote: Bool {
        maoQuote != nil
    }

    var body: some View {
        GeometryReader { proxy in
            let sizeClass = WidgetCardSizeClass(size: proxy.size)
            let compact = sizeClass == .small
            ZStack {
                if layout == .lockscreenMinimal {
                    HomelandBackdrop(asset: asset, renderStyle: renderStyle)
                    lockscreenMinimal(size: proxy.size, compact: compact)
                } else {
                    heroCard(size: proxy.size, sizeClass: sizeClass)
                }
            }
            .contentShape(Rectangle())
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
    }

    private var infoText: String? {
        switch infoMode {
        case .none:
            nil
        case .date:
            FestivalCalendar.displayDate(for: date)
        case .festival:
            if let event {
                "\(FestivalCalendar.displayDate(for: date)) · \(event.title)"
            } else {
                FestivalCalendar.displayDate(for: date)
            }
        }
    }

    private var accessibilityLabel: String {
        [asset.accessibilityLabel, infoText, maoQuote?.text, encouragementText].compactMap { $0 }.joined(separator: "，")
    }

    private var heroMarkShadowColor: Color {
        renderStyle.usesHighVisibilityContent ? .black.opacity(0.46) : .black.opacity(0.12)
    }

    private var heroMarkShadowRadius: CGFloat {
        renderStyle.usesHighVisibilityContent ? 16 : 8
    }

    private var heroMarkShadowY: CGFloat {
        renderStyle.usesHighVisibilityContent ? 7 : 3
    }

    private var infoTextColor: Color {
        renderStyle.usesHighVisibilityContent ? .white.opacity(0.98) : .white.opacity(0.92)
    }

    @ViewBuilder
    private func heroCard(size: CGSize, sizeClass: WidgetCardSizeClass) -> some View {
        let heroMetrics = HeroVisualMetrics(
            size: size,
            sizeClass: sizeClass,
            symbol: asset.symbol,
            hasTextOverlay: hasMaoQuote || infoText != nil
        )
        let quoteMetrics = hasMaoQuote ? QuoteOverlayMetrics(size: size, sizeClass: sizeClass, preferredAvoidRect: heroMetrics.subjectRect) : nil
        let infoMetrics = !hasMaoQuote && infoText != nil ? InfoOverlayMetrics(size: size, sizeClass: sizeClass) : nil

        ZStack {
            heroVisual(size: size, metrics: heroMetrics)

            if let quoteMetrics {
                quoteOverlay(metrics: quoteMetrics, sizeClass: sizeClass)
            } else if let infoMetrics {
                infoOverlay(metrics: infoMetrics, sizeClass: sizeClass)
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }

    private func heroVisual(size: CGSize, metrics: HeroVisualMetrics) -> some View {
        ZStack {
            HomelandBackdrop(asset: asset, renderStyle: renderStyle)

            HeroSymbolBackdropLayer(symbol: asset.symbol, renderStyle: renderStyle)

            LinearGradient(
                colors: [
                    .black.opacity(metrics.topShadeOpacity),
                    .clear,
                    .black.opacity(metrics.bottomShadeOpacity)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            HomelandSymbolMark(symbol: asset.symbol, renderStyle: renderStyle)
                .frame(width: metrics.subjectRect.width, height: metrics.subjectRect.height)
                .clipped()
                .position(x: metrics.subjectRect.midX, y: metrics.subjectRect.midY)
                .accessibilityHidden(true)
                .widgetAccentable(false)
                .shadow(color: heroMarkShadowColor, radius: heroMarkShadowRadius, y: heroMarkShadowY)
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }

    @ViewBuilder
    private func quoteOverlay(metrics: QuoteOverlayMetrics, sizeClass: WidgetCardSizeClass) -> some View {
        quoteOverlayContent(metrics: metrics, sizeClass: sizeClass)
            .frame(width: metrics.overlayRect.width, height: metrics.overlayRect.height)
            .position(x: metrics.overlayRect.midX, y: metrics.overlayRect.midY)
            .widgetAccentable(false)
    }

    private func quoteOverlayContent(metrics: QuoteOverlayMetrics, sizeClass: WidgetCardSizeClass) -> some View {
        ZStack(alignment: metrics.contentAlignment) {
            quoteBlock(
                size: metrics.contentSize,
                sizeClass: sizeClass,
                alignment: metrics.textHorizontalAlignment,
                textAlignment: metrics.textAlignment
            )
            .frame(maxWidth: .infinity, alignment: metrics.contentAlignment)
            .padding(metrics.innerInsets)
        }
        .background(
            RoundedRectangle(cornerRadius: metrics.cornerRadius, style: .continuous)
                .fill(Color.black.opacity(overlayBackgroundOpacity(metrics.backgroundOpacity)))
        )
        .overlay(
            RoundedRectangle(cornerRadius: metrics.cornerRadius, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.22), radius: 10, y: 4)
    }

    @ViewBuilder
    private func infoOverlay(metrics: InfoOverlayMetrics, sizeClass: WidgetCardSizeClass) -> some View {
        if let infoText {
            Text(infoText)
                .font(sizeClass == .small ? .caption2.weight(.semibold) : .caption.weight(.semibold))
                .foregroundStyle(infoTextColor)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .allowsTightening(true)
                .padding(metrics.innerInsets)
                .frame(width: metrics.overlayRect.width, height: metrics.overlayRect.height, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: metrics.cornerRadius, style: .continuous)
                        .fill(Color.black.opacity(overlayBackgroundOpacity(metrics.backgroundOpacity)))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: metrics.cornerRadius, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 0.5)
                )
                .position(x: metrics.overlayRect.midX, y: metrics.overlayRect.midY)
                .widgetAccentable(renderStyle.usesHighVisibilityContent)
        }
    }

    @ViewBuilder
    private func quoteFocusedCard(size: CGSize, sizeClass: WidgetCardSizeClass) -> some View {
        switch sizeClass {
        case .small:
            smallQuoteCard(size: size)
        case .medium:
            mediumQuoteCard(size: size)
        case .large:
            largeQuoteCard(size: size)
        }
    }

    private func smallQuoteCard(size: CGSize) -> some View {
        let markSize = fittedMarkSize(
            size: size,
            widthRatio: 0.94,
            heightRatio: 0.62,
            cap: 112
        )

        return VStack(spacing: 4) {
            symbolMark(size: markSize)
                .layoutPriority(3)

            quoteBlock(size: size, sizeClass: .small)
                .layoutPriority(4)
        }
        .padding(8)
    }

    private func mediumQuoteCard(size: CGSize) -> some View {
        let padding: CGFloat = 12
        let spacing: CGFloat = 10
        let contentWidth = max(0, size.width - padding * 2)
        let contentHeight = max(0, size.height - padding * 2)
        let markWidth = min(max(contentWidth * 0.49, 150), contentWidth * 0.52)
        let textSize = CGSize(
            width: max(0, contentWidth - markWidth - spacing),
            height: contentHeight
        )
        let markSize = fittedMarkSize(
            size: CGSize(width: markWidth, height: contentHeight),
            widthRatio: 1,
            heightRatio: 0.96,
            cap: 180
        )

        return HStack(alignment: .center, spacing: spacing) {
            symbolMark(size: markSize)
                .frame(width: markWidth, height: contentHeight, alignment: .center)
                .layoutPriority(2)

            quoteBlock(size: textSize, sizeClass: .medium, alignment: .leading, textAlignment: .leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                .layoutPriority(4)
        }
        .padding(padding)
    }

    @ViewBuilder
    private func largeQuoteCard(size: CGSize) -> some View {
        if size.width > size.height * 1.25 {
            largeWideQuoteCard(size: size)
        } else {
            largeTallQuoteCard(size: size)
        }
    }

    private func largeWideQuoteCard(size: CGSize) -> some View {
        let padding: CGFloat = 22
        let spacing: CGFloat = 18
        let contentWidth = max(0, size.width - padding * 2)
        let contentHeight = max(0, size.height - padding * 2)
        let markWidth = contentWidth * 0.46
        let textSize = CGSize(
            width: max(0, contentWidth - markWidth - spacing),
            height: contentHeight
        )
        let markSize = fittedMarkSize(
            size: CGSize(width: markWidth, height: contentHeight),
            widthRatio: 1,
            heightRatio: 0.92,
            cap: 280
        )

        return HStack(alignment: .center, spacing: spacing) {
            symbolMark(size: markSize)
                .frame(width: markWidth, height: contentHeight, alignment: .center)
                .layoutPriority(3)

            quoteBlock(size: textSize, sizeClass: .large, alignment: .leading, textAlignment: .leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                .layoutPriority(4)
        }
        .padding(padding)
    }

    private func largeTallQuoteCard(size: CGSize) -> some View {
        let padding: CGFloat = 18
        let spacing: CGFloat = 12
        let contentWidth = max(0, size.width - padding * 2)
        let contentHeight = max(0, size.height - padding * 2)
        let markHeight = contentHeight * 0.58
        let markSize = fittedMarkSize(
            size: CGSize(width: contentWidth, height: markHeight),
            widthRatio: 1,
            heightRatio: 1,
            cap: 280
        )

        return VStack(spacing: spacing) {
            symbolMark(size: markSize)
                .frame(width: contentWidth, height: markHeight, alignment: .center)
                .layoutPriority(3)

            quoteBlock(size: CGSize(width: contentWidth, height: contentHeight - markHeight - spacing), sizeClass: .large)
                .layoutPriority(4)
        }
        .padding(padding)
    }

    private func emblemCard(size: CGSize, compact: Bool) -> some View {
        let markSize = emblemMarkSize(size: size, compact: compact)

        return VStack(spacing: compact ? 4 : 12) {
            symbolMark(size: markSize)
                .layoutPriority(hasMaoQuote ? 2 : 3)

            VStack(spacing: compact ? 1 : 4) {
                if shouldShowInfoText(compact: compact), let infoText {
                    Text(infoText)
                        .font(compact ? .caption2.weight(.medium) : .caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.86))
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                }

                quoteBlock(size: size, compact: compact)
            }
            .layoutPriority(hasMaoQuote ? 3 : 1)
        }
        .padding(compact ? 8 : 18)
    }

    private func flagBanner(size: CGSize, compact: Bool) -> some View {
        let markSize = bannerMarkSize(size: size, compact: compact)

        return HStack(spacing: compact ? 10 : 18) {
            symbolMark(size: markSize)
                .layoutPriority(hasMaoQuote ? 2 : 3)

            VStack(alignment: .leading, spacing: compact ? 4 : 6) {
                if shouldShowInfoText(compact: compact), let infoText {
                    Text(infoText)
                        .font(compact ? .caption2.weight(.medium) : .callout.weight(.medium))
                        .foregroundStyle(.white.opacity(0.86))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                quoteBlock(size: size, compact: compact, alignment: .leading, textAlignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .layoutPriority(hasMaoQuote ? 3 : 1)
        }
        .padding(compact ? 10 : 22)
    }

    private func landscapePanorama(size: CGSize, compact: Bool) -> some View {
        let markSize = panoramaMarkSize(size: size, compact: compact)

        return VStack(alignment: .leading, spacing: compact ? 6 : 10) {
            Spacer(minLength: 0)
            HStack(alignment: .bottom, spacing: compact ? 10 : 18) {
                VStack(alignment: .leading, spacing: compact ? 3 : 5) {
                    if shouldShowInfoText(compact: compact), let infoText {
                        Text(infoText)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.white.opacity(0.88))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    quoteBlock(size: size, compact: compact, alignment: .leading, textAlignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(hasMaoQuote ? 3 : 1)

                symbolMark(size: markSize)
                    .layoutPriority(hasMaoQuote ? 2 : 3)
            }
        }
        .padding(compact ? 10 : 22)
    }

    private func todayCard(size: CGSize, compact: Bool) -> some View {
        let markSize = todayMarkSize(size: size, compact: compact)

        return VStack(alignment: .leading, spacing: compact ? 6 : 12) {
            HStack(alignment: .top, spacing: 10) {
                symbolMark(size: markSize)
                    .layoutPriority(hasMaoQuote ? 2 : 3)
                Spacer(minLength: 0)
                if !hasMaoQuote || !compact {
                    Text(FestivalCalendar.displayDate(for: date))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.88))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }

            if !hasMaoQuote {
                Spacer(minLength: 0)
            }

            if let event, !hasMaoQuote || !compact {
                Text(event.title)
                    .font(todayTitleFont(compact: compact))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }

            quoteBlock(size: size, compact: compact, alignment: .leading, textAlignment: .leading)
        }
        .padding(compact ? 10 : 22)
    }

    private func lockscreenMinimal(size: CGSize, compact: Bool) -> some View {
        let markSize = fittedMarkSize(size: size, widthRatio: infoText == nil ? 0.84 : 0.32, heightRatio: 0.78, cap: compact ? 54 : 72)

        return HStack(spacing: 8) {
            symbolMark(size: markSize)
            if let infoText {
                Text(infoText)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }
        }
        .padding(.horizontal, compact ? 8 : 14)
    }

    private func emblemMarkSize(size: CGSize, compact: Bool) -> CGFloat {
        if hasMaoQuote {
            return fittedMarkSize(
                size: size,
                widthRatio: compact ? 0.92 : 0.82,
                heightRatio: compact ? 0.62 : 0.64,
                cap: compact ? 112 : 240
            )
        }

        return fittedMarkSize(size: size, widthRatio: 0.94, heightRatio: 0.86, cap: compact ? 148 : 300)
    }

    private func bannerMarkSize(size: CGSize, compact: Bool) -> CGFloat {
        if hasMaoQuote {
            return fittedMarkSize(
                size: size,
                widthRatio: compact ? 0.56 : 0.54,
                heightRatio: compact ? 0.76 : 0.84,
                cap: compact ? 92 : 190
            )
        }

        return fittedMarkSize(size: size, widthRatio: compact ? 0.68 : 0.62, heightRatio: 0.9, cap: compact ? 136 : 250)
    }

    private func panoramaMarkSize(size: CGSize, compact: Bool) -> CGFloat {
        if hasMaoQuote {
            return fittedMarkSize(
                size: size,
                widthRatio: compact ? 0.54 : 0.50,
                heightRatio: compact ? 0.66 : 0.78,
                cap: compact ? 90 : 185
            )
        }

        return fittedMarkSize(size: size, widthRatio: compact ? 0.62 : 0.58, heightRatio: 0.84, cap: compact ? 124 : 230)
    }

    private func todayMarkSize(size: CGSize, compact: Bool) -> CGFloat {
        if hasMaoQuote {
            return fittedMarkSize(
                size: size,
                widthRatio: compact ? 0.54 : 0.50,
                heightRatio: compact ? 0.58 : 0.68,
                cap: compact ? 88 : 180
            )
        }

        return fittedMarkSize(size: size, widthRatio: compact ? 0.72 : 0.62, heightRatio: 0.74, cap: compact ? 136 : 230)
    }

    private func fittedMarkSize(size: CGSize, widthRatio: CGFloat, heightRatio: CGFloat, cap: CGFloat) -> CGFloat {
        min(size.width * widthRatio / asset.symbol.officialAspectRatio, size.height * heightRatio, cap)
    }

    @ViewBuilder
    private func symbolMark(size: CGFloat, contentMode: SymbolMarkContentMode = .fit) -> some View {
        let dimensions = markDimensions(for: size)
        let mark = HomelandSymbolMark(symbol: asset.symbol, contentMode: contentMode, renderStyle: renderStyle)
            .frame(width: dimensions.width, height: dimensions.height)
            .accessibilityHidden(true)

        if asset.symbol.requiresUnmodifiedOfficialRendering && renderStyle == .fullColor {
            mark
        } else {
            mark.shadow(color: .black.opacity(0.22), radius: 14, y: 8)
        }
    }

    private func markDimensions(for size: CGFloat) -> CGSize {
        CGSize(width: size * asset.symbol.officialAspectRatio, height: size)
    }

    @ViewBuilder
    private func quoteBlock(
        size: CGSize,
        compact: Bool,
        alignment: HorizontalAlignment = .center,
        textAlignment: TextAlignment = .center
    ) -> some View {
        quoteBlock(size: size, sizeClass: WidgetCardSizeClass(size: size), alignment: alignment, textAlignment: textAlignment)
    }

    @ViewBuilder
    private func quoteBlock(
        size: CGSize,
        sizeClass: WidgetCardSizeClass,
        alignment: HorizontalAlignment = .center,
        textAlignment: TextAlignment = .center
    ) -> some View {
        if let maoQuote {
            let style = quoteBlockStyle(size: size, sizeClass: sizeClass)

            if style.requiresEncouragement {
                requiredEncouragementQuoteBlock(
                    quote: maoQuote,
                    style: style,
                    alignment: alignment,
                    textAlignment: textAlignment
                )
            } else {
                compactQuoteBlock(
                    quote: maoQuote,
                    style: style,
                    alignment: alignment,
                    textAlignment: textAlignment
                )
            }
        }
    }

    private func requiredEncouragementQuoteBlock(
        quote: MaoQuote,
        style: QuoteBlockStyle,
        alignment: HorizontalAlignment,
        textAlignment: TextAlignment
    ) -> some View {
        ViewThatFits(in: [.horizontal, .vertical]) {
            quoteContent(
                quote: quote,
                style: style,
                alignment: alignment,
                textAlignment: textAlignment,
                quoteLineLimit: style.quoteLineLimit,
                encouragementLineLimit: style.encouragementLineLimit,
                showsAttribution: style.showsAttribution,
                showsEncouragement: true
            )

            quoteContent(
                quote: quote,
                style: style,
                alignment: alignment,
                textAlignment: textAlignment,
                quoteLineLimit: style.quoteLineLimit,
                encouragementLineLimit: style.encouragementLineLimit,
                showsAttribution: false,
                showsEncouragement: true
            )

            quoteContent(
                quote: quote,
                style: style,
                alignment: alignment,
                textAlignment: textAlignment,
                quoteLineLimit: nil,
                encouragementLineLimit: style.encouragementLineLimit,
                showsAttribution: false,
                showsEncouragement: true
            )

            quoteContent(
                quote: quote,
                style: style,
                alignment: alignment,
                textAlignment: textAlignment,
                quoteLineLimit: nil,
                encouragementLineLimit: nil,
                showsAttribution: false,
                showsEncouragement: true
            )
        }
        .layoutPriority(4)
    }

    private func compactQuoteBlock(
        quote: MaoQuote,
        style: QuoteBlockStyle,
        alignment: HorizontalAlignment,
        textAlignment: TextAlignment
    ) -> some View {
        ViewThatFits(in: [.horizontal, .vertical]) {
            quoteContent(
                quote: quote,
                style: style,
                alignment: alignment,
                textAlignment: textAlignment,
                quoteLineLimit: style.quoteLineLimit,
                encouragementLineLimit: style.encouragementLineLimit,
                showsAttribution: style.showsAttribution,
                showsEncouragement: style.showsEncouragement
            )

            quoteContent(
                quote: quote,
                style: style,
                alignment: alignment,
                textAlignment: textAlignment,
                quoteLineLimit: nil,
                encouragementLineLimit: style.encouragementLineLimit,
                showsAttribution: style.showsAttribution,
                showsEncouragement: style.showsEncouragement
            )

            quoteContent(
                quote: quote,
                style: style,
                alignment: alignment,
                textAlignment: textAlignment,
                quoteLineLimit: nil,
                encouragementLineLimit: nil,
                showsAttribution: false,
                showsEncouragement: style.showsEncouragement
            )

            quoteContent(
                quote: quote,
                style: style,
                alignment: alignment,
                textAlignment: textAlignment,
                quoteLineLimit: nil,
                encouragementLineLimit: nil,
                showsAttribution: false,
                showsEncouragement: false
            )
        }
        .layoutPriority(4)
    }

    private func quoteContent(
        quote: MaoQuote,
        style: QuoteBlockStyle,
        alignment: HorizontalAlignment,
        textAlignment: TextAlignment,
        quoteLineLimit: Int?,
        encouragementLineLimit: Int?,
        showsAttribution: Bool,
        showsEncouragement: Bool
    ) -> some View {
        VStack(alignment: alignment, spacing: style.spacing) {
            Text(quote.text)
                .font(style.textFont)
                .foregroundStyle(style.quoteColor)
                .lineLimit(quoteLineLimit)
                .minimumScaleFactor(quoteLineLimit == 1 ? style.singleLineMinimumScaleFactor : style.minimumScaleFactor)
                .allowsTightening(true)
                .multilineTextAlignment(textAlignment)
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(5)

            if showsAttribution {
                Text(quote.authorAttribution)
                    .font(style.sourceFont)
                    .foregroundStyle(style.sourceColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.45)
                    .allowsTightening(true)
                    .layoutPriority(1)
            }

            if showsEncouragement, let encouragementText {
                Text(encouragementText)
                    .font(style.encouragementFont)
                    .foregroundStyle(style.encouragementColor)
                    .lineLimit(encouragementLineLimit)
                    .minimumScaleFactor(style.encouragementMinimumScaleFactor)
                    .allowsTightening(true)
                    .multilineTextAlignment(textAlignment)
                    .fixedSize(horizontal: false, vertical: encouragementLineLimit == nil)
                    .layoutPriority(2)
            }
        }
    }

    private func shouldShowInfoText(compact: Bool) -> Bool {
        !(compact && hasMaoQuote)
    }

    private func todayTitleFont(compact: Bool) -> Font {
        if compact && hasMaoQuote {
            return .caption.weight(.semibold)
        }

        return compact ? .title3.weight(.semibold) : .largeTitle.weight(.semibold)
    }

    private func quoteBlockStyle(size: CGSize, sizeClass: WidgetCardSizeClass) -> QuoteBlockStyle {
        let quoteColor: Color = renderStyle.usesHighVisibilityContent ? .white.opacity(0.99) : .white.opacity(0.97)
        let sourceColor: Color = renderStyle.usesHighVisibilityContent ? .white.opacity(0.78) : .white.opacity(0.62)
        let encouragementColor: Color = renderStyle.usesHighVisibilityContent
            ? Color(red: 1.0, green: 0.86, blue: 0.42).opacity(0.98)
            : Color(red: 1.0, green: 0.82, blue: 0.34).opacity(0.96)

        switch sizeClass {
        case .small:
            return QuoteBlockStyle(
                textFont: .system(size: size.width < 150 ? 7.2 : 8.0, weight: .semibold),
                sourceFont: .system(size: 7, weight: .medium),
                encouragementFont: .system(size: 7.0, weight: .medium),
                quoteColor: quoteColor,
                sourceColor: sourceColor,
                encouragementColor: encouragementColor,
                quoteLineLimit: 1,
                encouragementLineLimit: 1,
                minimumScaleFactor: 0.65,
                singleLineMinimumScaleFactor: 0.52,
                encouragementMinimumScaleFactor: 0.55,
                spacing: 1,
                showsAttribution: false,
                showsEncouragement: true,
                requiresEncouragement: false
            )
        case .medium:
            return QuoteBlockStyle(
                textFont: .system(size: 9.8, weight: .semibold),
                sourceFont: .system(size: 8, weight: .medium),
                encouragementFont: .system(size: 8.8, weight: .medium),
                quoteColor: quoteColor,
                sourceColor: sourceColor,
                encouragementColor: encouragementColor,
                quoteLineLimit: 1,
                encouragementLineLimit: 1,
                minimumScaleFactor: 0.72,
                singleLineMinimumScaleFactor: 0.56,
                encouragementMinimumScaleFactor: 0.56,
                spacing: 3,
                showsAttribution: true,
                showsEncouragement: true,
                requiresEncouragement: true
            )
        case .large:
            return QuoteBlockStyle(
                textFont: .callout.weight(.semibold),
                sourceFont: .caption2.weight(.medium),
                encouragementFont: .footnote.weight(.medium),
                quoteColor: quoteColor,
                sourceColor: sourceColor,
                encouragementColor: encouragementColor,
                quoteLineLimit: 1,
                encouragementLineLimit: 1,
                minimumScaleFactor: 0.72,
                singleLineMinimumScaleFactor: 0.60,
                encouragementMinimumScaleFactor: 0.58,
                spacing: 3,
                showsAttribution: true,
                showsEncouragement: true,
                requiresEncouragement: true
            )
        }
    }

    private func overlayBackgroundOpacity(_ baseOpacity: Double) -> Double {
        renderStyle.usesHighVisibilityContent ? min(0.76, baseOpacity + 0.16) : baseOpacity
    }
}

private struct QuoteBlockStyle {
    let textFont: Font
    let sourceFont: Font
    let encouragementFont: Font
    let quoteColor: Color
    let sourceColor: Color
    let encouragementColor: Color
    let quoteLineLimit: Int?
    let encouragementLineLimit: Int?
    let minimumScaleFactor: CGFloat
    let singleLineMinimumScaleFactor: CGFloat
    let encouragementMinimumScaleFactor: CGFloat
    let spacing: CGFloat
    let showsAttribution: Bool
    let showsEncouragement: Bool
    let requiresEncouragement: Bool
}

private struct HeroSymbolBackdropLayer: View {
    let symbol: HomelandSymbol
    let renderStyle: HomelandWidgetRenderStyle

    var body: some View {
        GeometryReader { proxy in
            HomelandSymbolMark(symbol: symbol, contentMode: .fill, renderStyle: renderStyle)
                .frame(width: proxy.size.width, height: proxy.size.height)
                .scaleEffect(backdropScale)
                .blur(radius: blurRadius)
                .opacity(opacity)
                .saturation(renderStyle == .fullColor ? 1.08 : 0.92)
                .accessibilityHidden(true)
                .widgetAccentable(false)
        }
        .clipped()
    }

    private var opacity: Double {
        switch renderStyle {
        case .fullColor:
            symbol.isWideMark ? 0.36 : 0.26
        case .accented:
            symbol.isWideMark ? 0.24 : 0.18
        case .vibrant:
            symbol.isWideMark ? 0.20 : 0.15
        }
    }

    private var blurRadius: CGFloat {
        renderStyle == .fullColor ? 12 : 10
    }

    private var backdropScale: CGFloat {
        symbol.isWideMark ? 1.04 : 1.10
    }
}

private struct HomelandBackdrop: View {
    let asset: HomelandAsset
    let renderStyle: HomelandWidgetRenderStyle

    var body: some View {
        HomelandWidgetTextureBackground(asset: asset, renderStyle: renderStyle)
    }
}
