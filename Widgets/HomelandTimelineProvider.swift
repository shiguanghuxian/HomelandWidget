import WidgetKit
import SwiftUI

struct HomelandTimelineEntry: TimelineEntry {
    let date: Date
    let configuration: HomelandWidgetIntent
    let maoQuote: MaoQuote?
    let encouragementText: String?

    var asset: HomelandAsset {
        HomelandAssetCatalog.asset(
            symbol: configuration.symbol,
            style: configuration.style,
            theme: configuration.theme
        )
    }
}

struct HomelandTimelineProvider: AppIntentTimelineProvider {
    private static let encouragementRefreshInterval: TimeInterval = 6 * 60 * 60

    func placeholder(in context: Context) -> HomelandTimelineEntry {
        makeEntry(date: .now, configuration: HomelandWidgetIntent())
    }

    func snapshot(for configuration: HomelandWidgetIntent, in context: Context) async -> HomelandTimelineEntry {
        makeEntry(date: .now, configuration: configuration)
    }

    func timeline(for configuration: HomelandWidgetIntent, in context: Context) async -> Timeline<HomelandTimelineEntry> {
        let now = Date()
        let refreshDate = FestivalCalendar.nextRefresh(after: now)
        let entries = makeEntries(from: now, until: refreshDate, configuration: configuration)
        return Timeline(entries: entries, policy: .after(refreshDate))
    }

    private func makeEntry(date: Date, configuration: HomelandWidgetIntent) -> HomelandTimelineEntry {
        let event = FestivalCalendar.event(on: date)
        let textContent = HomelandWidgetTextContent.make(
            date: date,
            showsMaoQuote: configuration.showsMaoQuote,
            event: event
        )
        return HomelandTimelineEntry(
            date: date,
            configuration: configuration,
            maoQuote: textContent.maoQuote,
            encouragementText: textContent.encouragementText
        )
    }

    private func makeEntries(
        from startDate: Date,
        until refreshDate: Date,
        configuration: HomelandWidgetIntent
    ) -> [HomelandTimelineEntry] {
        var entries: [HomelandTimelineEntry] = []
        var entryDate = startDate

        while entryDate < refreshDate {
            entries.append(makeEntry(date: entryDate, configuration: configuration))
            entryDate = entryDate.addingTimeInterval(Self.encouragementRefreshInterval)
        }

        return entries.isEmpty ? [makeEntry(date: startDate, configuration: configuration)] : entries
    }
}

struct HomelandWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode
    @Environment(\.showsWidgetContainerBackground) private var showsWidgetContainerBackground
    let entry: HomelandTimelineEntry

    var body: some View {
#if os(iOS)
        switch family {
        case .accessoryInline:
            AccessoryInlineView(entry: entry)
        case .accessoryCircular:
            AccessoryCircularView(entry: entry)
        case .accessoryRectangular:
            AccessoryRectangularView(entry: entry)
        default:
            standardWidgetCard
            .containerBackground(for: .widget) {
                HomelandWidgetTextureBackground(asset: entry.asset, renderStyle: renderStyle)
            }
        }
#else
        standardWidgetCard
        .containerBackground(for: .widget) {
            HomelandWidgetTextureBackground(asset: entry.asset, renderStyle: renderStyle)
        }
#endif
    }

    private var standardWidgetCard: some View {
        HomelandWidgetSurfaceChrome(family: chromeFamily) {
            HomelandWidgetCard(
                asset: entry.asset,
                infoMode: entry.configuration.infoMode,
                layout: entry.configuration.layout,
                date: entry.date,
                maoQuote: entry.maoQuote,
                encouragementText: entry.encouragementText,
                renderStyle: renderStyle
            )
        }
    }

    private var chromeFamily: WidgetChromeFamily {
        WidgetChromeFamily(widgetFamily: family) ?? .small
    }

    private var renderStyle: HomelandWidgetRenderStyle {
        HomelandWidgetRenderStyle(
            widgetRenderingMode: widgetRenderingMode,
            showsContainerBackground: showsWidgetContainerBackground
        )
    }
}

#if os(iOS)
private struct AccessoryInlineView: View {
    let entry: HomelandTimelineEntry

    var body: some View {
        Text(FestivalCalendar.event(on: entry.date)?.title ?? FestivalCalendar.displayDate(for: entry.date))
            .widgetAccentable()
    }
}

private struct AccessoryCircularView: View {
    let entry: HomelandTimelineEntry

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            Text(entry.asset.symbol.shortTitle)
                .font(.caption2.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.55)
                .padding(5)
        }
        .widgetAccentable()
    }
}

private struct AccessoryRectangularView: View {
    let entry: HomelandTimelineEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(entry.asset.symbol.shortTitle)
                .font(.headline)
                .lineLimit(1)
            Text(FestivalCalendar.event(on: entry.date)?.title ?? FestivalCalendar.displayDate(for: entry.date))
                .font(.caption)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .widgetAccentable()
    }
}
#endif

#Preview(as: .systemSmall) {
    HomelandGlanceWidget()
} timeline: {
    HomelandTimelineEntry(
        date: .now,
        configuration: HomelandWidgetIntent(),
        maoQuote: MaoQuoteCatalog.quote(on: .now, event: FestivalCalendar.event(on: .now)),
        encouragementText: MaoEncouragementCatalog.random(for: MaoQuoteCatalog.quote(on: .now, event: FestivalCalendar.event(on: .now)) as MaoQuote)
    )
}
