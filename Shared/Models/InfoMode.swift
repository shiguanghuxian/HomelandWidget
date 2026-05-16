import Foundation

enum InfoMode: String, CaseIterable, Identifiable, Hashable, Sendable {
    case none
    case date
    case festival

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: "纯展示"
        case .date: "日期"
        case .festival: "日期节日"
        }
    }
}
