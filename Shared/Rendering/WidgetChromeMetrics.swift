import CoreGraphics

#if canImport(WidgetKit)
import WidgetKit
#endif

enum HomelandWidgetRenderStyle: Equatable {
    case fullColor
    case accented
    case vibrant

    var usesFullColorArtwork: Bool {
        self == .fullColor
    }

    var usesHighVisibilityContent: Bool {
        self != .fullColor
    }

#if canImport(WidgetKit)
    init(widgetRenderingMode: WidgetRenderingMode, showsContainerBackground: Bool) {
        guard showsContainerBackground else {
            self = .vibrant
            return
        }

        if widgetRenderingMode == .fullColor {
            self = .fullColor
        } else if widgetRenderingMode == .accented {
            self = .accented
        } else {
            self = .vibrant
        }
    }
#endif
}

enum WidgetChromeFamily: String, CaseIterable, Identifiable {
    case small
    case medium
    case large
    case extraLarge

    var id: String { rawValue }

    var title: String {
        switch self {
        case .small: "小"
        case .medium: "中"
        case .large: "大"
        case .extraLarge: "超大"
        }
    }

    var size: CGSize {
        switch self {
        case .small:
            CGSize(width: 170, height: 170)
        case .medium:
            CGSize(width: 360, height: 170)
        case .large:
            CGSize(width: 360, height: 376)
        case .extraLarge:
            CGSize(width: 744, height: 376)
        }
    }

    var detail: String {
        "\(Int(size.width)) x \(Int(size.height))"
    }

    var sizeClass: WidgetCardSizeClass {
        WidgetCardSizeClass(size: size)
    }

#if canImport(WidgetKit)
    init?(widgetFamily: WidgetFamily) {
        switch widgetFamily {
        case .systemSmall:
            self = .small
        case .systemMedium:
            self = .medium
        case .systemLarge:
            self = .large
        case .systemExtraLarge:
            self = .extraLarge
        default:
            return nil
        }
    }
#endif
}

struct WidgetChromeMetrics {
    let family: WidgetChromeFamily

    var size: CGSize {
        family.size
    }

    var cornerRadius: CGFloat {
        switch family {
        case .small:
            24
        case .medium:
            26
        case .large:
            30
        case .extraLarge:
            32
        }
    }
}

enum WidgetCardSizeClass {
    case small
    case medium
    case large

    init(size: CGSize) {
        if size.width >= 300, size.height < 230 {
            self = .medium
        } else if size.width < 230 || size.height < 190 {
            self = .small
        } else {
            self = .large
        }
    }
}
