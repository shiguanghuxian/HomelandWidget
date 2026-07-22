import Foundation

enum WallpaperBackgroundSource: Hashable, Sendable {
    case builtInAsset
    case customImageFile(URL)

    var isCustomImage: Bool {
        if case .customImageFile = self {
            return true
        }

        return false
    }

    var displayTitle: String {
        switch self {
        case .builtInAsset:
            "内置背景"
        case .customImageFile:
            "自选壁纸底图"
        }
    }
}
