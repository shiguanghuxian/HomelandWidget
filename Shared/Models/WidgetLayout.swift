import Foundation

enum WidgetLayout: String, CaseIterable, Identifiable, Hashable, Sendable {
    case emblemCard
    case flagBanner
    case landscapePanorama
    case todayCommemoration
    case lockscreenMinimal

    var id: String { rawValue }

    var title: String {
        switch self {
        case .emblemCard: "徽章卡"
        case .flagBanner: "旗帜横幅"
        case .landscapePanorama: "山河全景"
        case .todayCommemoration: "今日纪念"
        case .lockscreenMinimal: "极简锁屏"
        }
    }

    var previewAspectRatio: Double {
        switch self {
        case .emblemCard: 1.0
        case .flagBanner: 2.05
        case .landscapePanorama: 1.95
        case .todayCommemoration: 1.0
        case .lockscreenMinimal: 2.6
        }
    }
}
