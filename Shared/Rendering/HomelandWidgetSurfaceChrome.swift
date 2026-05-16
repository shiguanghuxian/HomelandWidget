import SwiftUI

struct HomelandWidgetSurfaceChrome<Content: View>: View {
    let family: WidgetChromeFamily
    var usesFixedSize = false
    private let content: Content

    init(
        family: WidgetChromeFamily,
        usesFixedSize: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        self.family = family
        self.usesFixedSize = usesFixedSize
        self.content = content()
    }

    var body: some View {
        let metrics = WidgetChromeMetrics(family: family)

        Group {
            if usesFixedSize {
                content
                    .frame(width: metrics.size.width, height: metrics.size.height)
                    .clipShape(RoundedRectangle(cornerRadius: metrics.cornerRadius, style: .continuous))
            } else {
                content
                    .clipShape(RoundedRectangle(cornerRadius: metrics.cornerRadius, style: .continuous))
            }
        }
    }
}
