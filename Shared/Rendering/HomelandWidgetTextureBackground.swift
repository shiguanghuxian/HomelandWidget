import SwiftUI

struct HomelandWidgetTextureBackground: View {
    let asset: HomelandAsset
    var renderStyle: HomelandWidgetRenderStyle = .fullColor

    var body: some View {
        Image(asset.backgroundImageName)
            .resizable()
            .scaledToFill()
        .clipped()
    }
}
