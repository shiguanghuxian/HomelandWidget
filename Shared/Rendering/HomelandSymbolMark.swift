import SwiftUI

#if canImport(WidgetKit)
import WidgetKit
#endif

enum SymbolMarkContentMode {
    case fit
    case fill
}

struct HomelandSymbolMark: View {
    let symbol: HomelandSymbol
    var contentMode: SymbolMarkContentMode = .fit
    var renderStyle: HomelandWidgetRenderStyle = .fullColor

    @ViewBuilder
    var body: some View {
        if let officialImageName = symbol.officialImageName {
            GeometryReader { proxy in
                let image = Image(officialImageName)
                    .renderingMode(.original)
                    .resizable()

                switch contentMode {
                case .fit:
                    fullColorProtectedImage(image)
                        .aspectRatio(symbol.officialAspectRatio, contentMode: .fit)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                case .fill:
                    fullColorProtectedImage(image)
                        .aspectRatio(symbol.officialAspectRatio, contentMode: .fill)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .clipped()
                }
            }
        } else {
            EmptyView()
        }
    }

    @ViewBuilder
    private func fullColorProtectedImage(_ image: Image) -> some View {
#if canImport(WidgetKit)
        if renderStyle.usesHighVisibilityContent {
            if #available(iOS 18.0, macOS 15.0, watchOS 11.0, visionOS 26.0, *) {
                image.widgetAccentedRenderingMode(.fullColor)
            } else {
                image
            }
        } else {
            image
        }
#else
        image
#endif
    }
}
