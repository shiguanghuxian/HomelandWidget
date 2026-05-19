import Foundation

enum GalleryProductMode: String, CaseIterable, Identifiable {
    case widget
    case wallpaper

    var id: String { rawValue }

    var title: String {
        switch self {
        case .widget: "小组件"
        case .wallpaper: "壁纸"
        }
    }
}

enum PreviewDisplayMode: String, CaseIterable, Identifiable {
    case combined
    case widget
    case wallpaper

    var id: String { rawValue }

    var title: String {
        switch self {
        case .combined: "组合效果"
        case .widget: "小组件"
        case .wallpaper: "壁纸"
        }
    }
}
