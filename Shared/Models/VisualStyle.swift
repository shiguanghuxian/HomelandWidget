import Foundation

enum VisualStyle: String, CaseIterable, Identifiable, Hashable, Sendable {
    case standard
    case relief3D
    case landscapeLight
    case festival
    case youthClean

    var id: String { rawValue }

    var title: String {
        switch self {
        case .standard: "标准庄重"
        case .relief3D: "立体浮雕"
        case .landscapeLight: "山河光影"
        case .festival: "节日礼赞"
        case .youthClean: "青少年清新"
        }
    }
}
