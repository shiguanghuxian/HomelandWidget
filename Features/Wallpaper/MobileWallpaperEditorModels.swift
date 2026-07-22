import SwiftUI

#if os(iOS)
enum MobileWallpaperEditorMetrics {
    static let minimumTouchTarget: CGFloat = 44
    static let primaryButtonHeight: CGFloat = 48
    static let toolItemHeight: CGFloat = 56
    static let screenHorizontalPadding: CGFloat = 12
    static let topPadding: CGFloat = 8
    static let bottomPadding: CGFloat = 8
    static let statusSpacing: CGFloat = 8
    static let canvasMinimumGap: CGFloat = 8
    static let drawerHorizontalPadding: CGFloat = 12
    static let drawerVerticalPadding: CGFloat = 10
    static let drawerCornerRadius: CGFloat = 20
    static let drawerDragThreshold: CGFloat = 28
    static let drawerContentHeightRatio: CGFloat = 0.34
    static let drawerContentMinimumHeight: CGFloat = 132
    static let drawerContentMaximumHeight: CGFloat = 300
    static let controlSpacing: CGFloat = 14

    static func drawerContentHeight(for availableHeight: CGFloat) -> CGFloat {
        min(
            drawerContentMaximumHeight,
            max(drawerContentMinimumHeight, availableHeight * drawerContentHeightRatio)
        )
    }
}

enum WallpaperEditorDrawerState: String, Equatable {
    case collapsed
    case expanded

    var isExpanded: Bool {
        self == .expanded
    }

    mutating func toggle() {
        self = isExpanded ? .collapsed : .expanded
    }
}

enum WallpaperEditorTool: String, CaseIterable, Identifiable {
    case materials
    case subject
    case text
    case background
    case export

    var id: String { rawValue }

    var title: String {
        switch self {
        case .materials: "素材"
        case .subject: "主体"
        case .text: "文字"
        case .background: "背景"
        case .export: "导出"
        }
    }

    var systemImage: String {
        switch self {
        case .materials: "square.grid.2x2"
        case .subject: "move.3d"
        case .text: "text.quote"
        case .background: "photo"
        case .export: "square.and.arrow.down"
        }
    }

    var requiresExpandedPanel: Bool {
        switch self {
        case .materials, .background, .export:
            true
        case .subject, .text:
            false
        }
    }

    func canvasInteraction(showsText: Bool) -> MobileWallpaperCanvasInteraction {
        switch self {
        case .subject:
            .subject
        case .text where showsText:
            .text
        case .text:
            .textDisabled
        case .materials, .background, .export:
            .preview
        }
    }
}

enum MobileWallpaperCanvasInteraction: Equatable {
    case subject
    case text
    case textDisabled
    case preview

    var title: String {
        switch self {
        case .subject: "正在调整主体"
        case .text: "正在调整文字"
        case .textDisabled: "文字未开启"
        case .preview: "画布仅预览"
        }
    }

    var systemImage: String {
        switch self {
        case .subject: "hand.draw"
        case .text: "text.cursor"
        case .textDisabled: "text.badge.xmark"
        case .preview: "eye"
        }
    }

    var accessibilityHint: String {
        switch self {
        case .subject: "可拖动主体并双指缩放，重置操作位于控制面板"
        case .text: "可拖动文字，重置操作位于控制面板"
        case .textDisabled: "请在文字工具中先开启文字"
        case .preview: "选择主体或文字工具后可以直接操作画布"
        }
    }
}

enum WallpaperEditorResetTarget: String, Identifiable {
    case subject
    case text

    var id: String { rawValue }

    var actionTitle: String {
        switch self {
        case .subject: "重置主体"
        case .text: "重置文字"
        }
    }

    var confirmationTitle: String {
        switch self {
        case .subject: "重置主体调整？"
        case .text: "重置文字调整？"
        }
    }

    var confirmationMessage: String {
        switch self {
        case .subject: "主体的位置和大小将恢复默认。"
        case .text: "文字的位置和大小将恢复默认。"
        }
    }
}
#endif
