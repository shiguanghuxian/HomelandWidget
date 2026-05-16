import SwiftUI

struct ScaledWidgetPreview: View {
    let family: WidgetChromeFamily
    let asset: HomelandAsset
    let infoMode: InfoMode
    let layout: WidgetLayout
    let date: Date
    var maoQuote: MaoQuote? = nil
    var encouragementText: String? = nil
    var renderStyle: HomelandWidgetRenderStyle = .fullColor

    var body: some View {
        GeometryReader { proxy in
            let widgetSize = family.size
            let scale = min(proxy.size.width / widgetSize.width, proxy.size.height / widgetSize.height)
            let scaledSize = CGSize(width: widgetSize.width * scale, height: widgetSize.height * scale)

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
            .frame(width: scaledSize.width, height: scaledSize.height, alignment: .topLeading)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .aspectRatio(family.size.width / family.size.height, contentMode: .fit)
    }
}
