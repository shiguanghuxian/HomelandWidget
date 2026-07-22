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

    var next: PreviewDisplayMode {
        let modes = Self.allCases
        guard let index = modes.firstIndex(of: self) else { return self }
        return modes[min(index + 1, modes.count - 1)]
    }

    var previous: PreviewDisplayMode {
        let modes = Self.allCases
        guard let index = modes.firstIndex(of: self) else { return self }
        return modes[max(index - 1, 0)]
    }
}

struct WallpaperEditorSession: Identifiable, Hashable {
    let id = UUID()
    let symbol: HomelandSymbol
    let style: VisualStyle
}
