import WidgetKit

enum WidgetRefreshService {
    static func reloadGlanceTimelines() {
        WidgetCenter.shared.reloadTimelines(ofKind: HomelandWidgetKind.glance)
    }
}
