import SwiftUI

struct WallpaperPreview: View {
    let config: WallpaperRenderConfig
    var cornerRadius: CGFloat = 8

    var body: some View {
        WallpaperPreviewCanvas(config: config)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: .black.opacity(0.20), radius: 24, y: 12)
            .padding(12)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct WallpaperPreviewCanvas: View {
    let config: WallpaperRenderConfig

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width / config.outputSize.width, proxy.size.height / config.outputSize.height)
            let scaledSize = CGSize(width: config.outputSize.width * scale, height: config.outputSize.height * scale)

            HomelandWallpaperView(config: config)
                .scaleEffect(scale, anchor: .topLeading)
                .frame(width: scaledSize.width, height: scaledSize.height, alignment: .topLeading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .aspectRatio(config.outputSize.width / config.outputSize.height, contentMode: .fit)
    }
}
