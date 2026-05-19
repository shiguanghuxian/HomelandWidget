import CoreGraphics
import SwiftUI

enum WidgetPreviewSizing {
    static func actualSize(for family: WidgetChromeFamily) -> CGSize {
        family.size
    }

    static func displaySize(for family: WidgetChromeFamily, scale: CGFloat = 1) -> CGSize {
        let size = actualSize(for: family)
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    static func fittingScale(
        for family: WidgetChromeFamily,
        in availableSize: CGSize,
        maximumScale: CGFloat = 1
    ) -> CGFloat {
        let size = actualSize(for: family)
        guard size.width > 0, size.height > 0, availableSize.width > 0, availableSize.height > 0 else {
            return 1
        }

        return min(maximumScale, availableSize.width / size.width, availableSize.height / size.height)
    }

    static func sceneScale(
        containerSize: CGSize,
        referenceFamily: WidgetChromeFamily,
        widthRatio: CGFloat,
        heightRatio: CGFloat = 1,
        maximumScale: CGFloat
    ) -> CGFloat {
        let referenceSize = actualSize(for: referenceFamily)
        guard referenceSize.width > 0, referenceSize.height > 0 else {
            return maximumScale
        }

        return min(
            maximumScale,
            containerSize.width * widthRatio / referenceSize.width,
            containerSize.height * heightRatio / referenceSize.height
        )
    }
}

struct WidgetFamilyPreview: View {
    let family: WidgetChromeFamily
    let asset: HomelandAsset
    let infoMode: InfoMode
    let layout: WidgetLayout
    let date: Date
    var maoQuote: MaoQuote? = nil
    var encouragementText: String? = nil
    var renderStyle: HomelandWidgetRenderStyle = .fullColor
    var scale: CGFloat = 1

    var body: some View {
        let displaySize = WidgetPreviewSizing.displaySize(for: family, scale: scale)

        HomelandWidgetSurfaceChrome(family: family, usesFixedSize: true) {
            HomelandWidgetCard(
                asset: asset,
                infoMode: infoMode,
                layout: layout,
                date: date,
                maoQuote: maoQuote,
                encouragementText: encouragementText,
                isPreview: true,
                renderStyle: renderStyle
            )
        }
        .scaleEffect(scale, anchor: .topLeading)
        .frame(width: displaySize.width, height: displaySize.height, alignment: .topLeading)
    }
}
