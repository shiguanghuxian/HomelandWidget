import WidgetKit
import SwiftUI

@main
struct HomelandWidgetBundle: WidgetBundle {
    var body: some Widget {
        HomelandGlanceWidget()
    }
}

struct HomelandGlanceWidget: Widget {
    let kind = "com.shiguanghuxian.HomelandWidget.glance"

    var body: some WidgetConfiguration {
#if os(macOS)
        AppIntentConfiguration(
            kind: kind,
            intent: HomelandWidgetIntent.self,
            provider: HomelandTimelineProvider()
        ) { entry in
            HomelandWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("山河屏")
        .description("展示标准标志、主题视觉与日期节日。")
        .supportedFamilies(Self.supportedFamilies)
        .contentMarginsDisabled()
        .containerBackgroundRemovable(false)
#else
        AppIntentConfiguration(
            kind: kind,
            intent: HomelandWidgetIntent.self,
            provider: HomelandTimelineProvider()
        ) { entry in
            HomelandWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("山河屏")
        .description("展示标准标志、主题视觉与日期节日。")
        .supportedFamilies(Self.supportedFamilies)
        .contentMarginsDisabled()
#endif
    }

    private static var supportedFamilies: [WidgetFamily] {
#if os(iOS)
        [
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .systemExtraLarge,
            .accessoryInline,
            .accessoryCircular,
            .accessoryRectangular
        ]
#else
        [
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .systemExtraLarge
        ]
#endif
    }
}
