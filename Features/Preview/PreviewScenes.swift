import SwiftUI

struct PreviewStage: View {
    let mode: PreviewDisplayMode
    let state: PreviewRenderState
    let textContent: HomelandWidgetTextContent
    let date: Date
    let family: WidgetChromeFamily
    let backdropMode: WidgetPreviewBackdropMode
    @Binding var wallpaperPlacement: WallpaperPlacement
    @Binding var wallpaperTextPlacement: WallpaperTextPlacement

    var body: some View {
        Group {
            switch mode {
            case .combined:
#if os(iOS)
                PhoneHomeScenePreview(
                    state: state,
                    textContent: textContent,
                    date: date,
                    family: family,
                    backdropMode: backdropMode
                )
                .frame(maxWidth: 310)
#else
                DesktopScenePreview(
                    state: state,
                    textContent: textContent,
                    date: date,
                    family: family,
                    backdropMode: backdropMode
                )
                .frame(maxWidth: 900)
#endif
            case .widget:
                WidgetDetailPreview(
                    state: state,
                    textContent: textContent,
                    date: date,
                    family: family,
                    backdropMode: backdropMode
                )
            case .wallpaper:
                WallpaperDetailPreview(
                    state: state,
                    textContent: textContent,
                    wallpaperPlacement: $wallpaperPlacement,
                    wallpaperTextPlacement: $wallpaperTextPlacement
                )
                .frame(maxWidth: wallpaperDetailMaxWidth)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private var wallpaperDetailMaxWidth: CGFloat {
        WallpaperDevice.currentOutputSize.width > WallpaperDevice.currentOutputSize.height ? 720 : 430
    }
}

private struct PhoneHomeScenePreview: View {
    let state: PreviewRenderState
    let textContent: HomelandWidgetTextContent
    let date: Date
    let family: WidgetChromeFamily
    let backdropMode: WidgetPreviewBackdropMode

    private var wallpaperConfig: WallpaperRenderConfig {
        state.wallpaperConfig(
            outputSize: WallpaperDevice.currentOutputSize,
            textContent: textContent
        )
    }

    var body: some View {
        DeviceSceneCard(title: "手机主屏", detail: "壁纸 + 小组件 + App 占位") {
            GeometryReader { proxy in
                let layout = PhoneWidgetSceneLayout(family: family, containerSize: proxy.size)
                let iconSize = min(max(proxy.size.width * 0.116, 36), 56)

                ZStack {
                    WallpaperPreviewCanvas(config: wallpaperConfig)

                    VStack(spacing: max(proxy.size.height * 0.020, 10)) {
                        PhoneStatusBar()
                            .padding(.top, max(proxy.size.height * 0.028, 16))

                        WidgetFamilyPreview(
                            family: family,
                            asset: state.asset,
                            infoMode: state.infoMode,
                            layout: state.layout,
                            date: date,
                            maoQuote: textContent.maoQuote,
                            encouragementText: textContent.encouragementText,
                            renderStyle: backdropMode.renderStyle,
                            scale: layout.widgetScale
                        )
                        .frame(maxWidth: .infinity, alignment: layout.widgetAlignment)
                        .shadow(color: .black.opacity(0.22), radius: 18, y: 8)
                        .padding(.top, 6)

                        AppPlaceholderGrid(iconSize: iconSize, rows: layout.appRows)

                        Spacer(minLength: 0)

                        PhoneDock(iconSize: iconSize)
                            .padding(.bottom, max(proxy.size.height * 0.028, 16))
                    }
                    .padding(.horizontal, max(proxy.size.width * 0.064, 18))
                    .frame(maxWidth: .infinity)
                }
            }
            .aspectRatio(wallpaperConfig.outputSize.width / wallpaperConfig.outputSize.height, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
        }
    }
}

private struct PhoneWidgetSceneLayout {
    let family: WidgetChromeFamily
    let containerSize: CGSize

    var widgetScale: CGFloat {
        let familySize = WidgetPreviewSizing.actualSize(for: family)
        let horizontalAvailable = max(1, containerSize.width - 42)
        let verticalRatio: CGFloat = family == .large || family == .extraLarge ? 0.48 : 0.30
        let verticalAvailable = max(1, containerSize.height * verticalRatio)

        return min(
            1,
            horizontalAvailable / familySize.width,
            verticalAvailable / familySize.height
        )
    }

    var widgetAlignment: Alignment {
        family == .small ? .leading : .center
    }

    var appRows: Int {
        family == .large || family == .extraLarge ? 2 : 4
    }
}

private struct DesktopScenePreview: View {
    let state: PreviewRenderState
    let textContent: HomelandWidgetTextContent
    let date: Date
    let family: WidgetChromeFamily
    let backdropMode: WidgetPreviewBackdropMode

    private var wallpaperConfig: WallpaperRenderConfig {
        state.wallpaperConfig(
            outputSize: WallpaperDevice.currentOutputSize,
            textContent: textContent
        )
    }

    var body: some View {
        DeviceSceneCard(title: "电脑桌面", detail: "桌面壁纸 + 桌面小组件 + Dock 占位") {
            GeometryReader { proxy in
                let iconSize = min(max(proxy.size.width * 0.045, 34), 52)
                let sceneScale = WidgetPreviewSizing.sceneScale(
                    containerSize: proxy.size,
                    referenceFamily: .medium,
                    widthRatio: 0.38,
                    heightRatio: 0.48,
                    maximumScale: 0.92
                )
                let widgetScale = WidgetPreviewSizing.fittingScale(
                    for: family,
                    in: CGSize(width: max(1, proxy.size.width - iconSize - 88), height: max(1, proxy.size.height - 88)),
                    maximumScale: sceneScale
                )

                ZStack(alignment: .topLeading) {
                    WallpaperPreviewCanvas(config: wallpaperConfig)

                    DesktopMenuBar()

                    HStack(alignment: .top) {
                        DesktopIconColumn(iconSize: iconSize)
                        Spacer(minLength: 12)
                        WidgetFamilyPreview(
                            family: family,
                            asset: state.asset,
                            infoMode: state.infoMode,
                            layout: state.layout,
                            date: date,
                            maoQuote: textContent.maoQuote,
                            encouragementText: textContent.encouragementText,
                            renderStyle: backdropMode.renderStyle,
                            scale: widgetScale
                        )
                        .shadow(color: .black.opacity(0.24), radius: 20, y: 10)
                    }
                    .padding(.top, 42)
                    .padding(.horizontal, 22)

                    VStack {
                        Spacer()
                        DesktopDock()
                            .padding(.bottom, 14)
                    }
                }
            }
            .aspectRatio(wallpaperConfig.outputSize.width / wallpaperConfig.outputSize.height, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }
}

private struct WidgetDetailPreview: View {
    let state: PreviewRenderState
    let textContent: HomelandWidgetTextContent
    let date: Date
    let family: WidgetChromeFamily
    let backdropMode: WidgetPreviewBackdropMode

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("小组件细节")
                    .font(.headline)
                Spacer(minLength: 12)
                Text("\(family.title) · \(family.detail) · \(backdropMode.title)")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HomelandWidgetSurfaceChrome(family: family, usesFixedSize: true) {
                    HomelandWidgetCard(
                        asset: state.asset,
                        infoMode: state.infoMode,
                        layout: state.layout,
                        date: date,
                        maoQuote: textContent.maoQuote,
                        encouragementText: textContent.encouragementText,
                        isPreview: true,
                        renderStyle: backdropMode.renderStyle
                    )
                }
                .shadow(color: .black.opacity(0.18), radius: 24, y: 12)
                .padding(.vertical, 12)
                .padding(.trailing, 12)
            }
        }
    }
}

private struct WallpaperDetailPreview: View {
    let state: PreviewRenderState
    let textContent: HomelandWidgetTextContent
    @Binding var wallpaperPlacement: WallpaperPlacement
    @Binding var wallpaperTextPlacement: WallpaperTextPlacement

    private var wallpaperConfig: WallpaperRenderConfig {
        state.wallpaperConfig(
            outputSize: WallpaperDevice.currentOutputSize,
            textContent: textContent
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("壁纸细节")
                    .font(.headline)
                Spacer(minLength: 12)
                Text(WallpaperDevice.outputSizeDescription)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            InteractiveWallpaperPreview(
                config: wallpaperConfig,
                placement: $wallpaperPlacement,
                textPlacement: $wallpaperTextPlacement
            )
        }
    }
}

private struct DeviceSceneCard<Content: View>: View {
    let title: String
    let detail: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer(minLength: 12)
                Text(detail)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            content
                .shadow(color: .black.opacity(0.20), radius: 24, y: 12)
                .padding(12)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }
}

private struct PhoneStatusBar: View {
    var body: some View {
        HStack {
            Text("09:41")
                .font(.caption.weight(.semibold))
            Spacer()
            HStack(spacing: 5) {
                Image(systemName: "cellularbars")
                Image(systemName: "wifi")
                Image(systemName: "battery.100")
            }
            .font(.caption2.weight(.semibold))
        }
        .foregroundStyle(.white.opacity(0.92))
        .shadow(color: .black.opacity(0.32), radius: 3, y: 1)
    }
}

private struct AppPlaceholderGrid: View {
    let iconSize: CGFloat
    let rows: Int

    private let apps: [AppPlaceholder] = [
        .init(title: "日历", symbol: "calendar"),
        .init(title: "照片", symbol: "photo"),
        .init(title: "备忘", symbol: "note.text"),
        .init(title: "天气", symbol: "cloud.sun.fill"),
        .init(title: "文件", symbol: "folder.fill"),
        .init(title: "地图", symbol: "map.fill"),
        .init(title: "音乐", symbol: "music.note"),
        .init(title: "健康", symbol: "heart.fill"),
        .init(title: "提醒", symbol: "checklist"),
        .init(title: "时钟", symbol: "clock.fill"),
        .init(title: "书籍", symbol: "book.fill"),
        .init(title: "设置", symbol: "gearshape.fill"),
        .init(title: "新闻", symbol: "newspaper.fill"),
        .init(title: "播客", symbol: "waveform"),
        .init(title: "家庭", symbol: "house.fill"),
        .init(title: "短语", symbol: "quote.bubble.fill")
    ]

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 14) {
            ForEach(apps.prefix(rows * 4)) { app in
                VStack(spacing: 4) {
                    PlaceholderAppIcon(app: app, size: iconSize)
                    Text(app.title)
                        .font(.system(size: min(iconSize * 0.18, 10), weight: .medium))
                        .foregroundStyle(.white.opacity(0.88))
                        .lineLimit(1)
                        .shadow(color: .black.opacity(0.30), radius: 2, y: 1)
                }
            }
        }
    }
}

private struct PhoneDock: View {
    let iconSize: CGFloat

    private let apps: [AppPlaceholder] = [
        .init(title: "电话", symbol: "phone.fill"),
        .init(title: "信息", symbol: "message.fill"),
        .init(title: "浏览", symbol: "safari.fill"),
        .init(title: "相机", symbol: "camera.fill")
    ]

    var body: some View {
        HStack(spacing: max(iconSize * 0.22, 10)) {
            ForEach(apps) { app in
                PlaceholderAppIcon(app: app, size: iconSize)
            }
        }
        .padding(.horizontal, max(iconSize * 0.28, 14))
        .padding(.vertical, max(iconSize * 0.20, 10))
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

private struct DesktopMenuBar: View {
    var body: some View {
        HStack(spacing: 12) {
            Text("山河屏")
                .font(.caption.weight(.semibold))
            Text("文件")
            Text("编辑")
            Text("显示")
            Spacer()
            Image(systemName: "wifi")
            Image(systemName: "magnifyingglass")
            Text("09:41")
        }
        .font(.caption2.weight(.medium))
        .foregroundStyle(.white.opacity(0.90))
        .padding(.horizontal, 14)
        .frame(height: 28)
        .background(Color.black.opacity(0.26))
    }
}

private struct DesktopIconColumn: View {
    let iconSize: CGFloat

    private let items: [AppPlaceholder] = [
        .init(title: "文稿", symbol: "folder.fill"),
        .init(title: "图片", symbol: "photo.stack.fill"),
        .init(title: "项目", symbol: "shippingbox.fill"),
        .init(title: "壁纸", symbol: "photo.on.rectangle")
    ]

    var body: some View {
        VStack(alignment: .center, spacing: 14) {
            ForEach(items) { item in
                VStack(spacing: 5) {
                    PlaceholderAppIcon(app: item, size: iconSize)
                    Text(item.title)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.white.opacity(0.90))
                        .shadow(color: .black.opacity(0.30), radius: 2, y: 1)
                }
            }
        }
    }
}

private struct DesktopDock: View {
    private let apps: [AppPlaceholder] = [
        .init(title: "访达", symbol: "face.smiling.fill"),
        .init(title: "素材", symbol: "square.grid.2x2.fill"),
        .init(title: "预览", symbol: "rectangle.on.rectangle"),
        .init(title: "照片", symbol: "photo.fill"),
        .init(title: "设置", symbol: "gearshape.fill"),
        .init(title: "文件", symbol: "folder.fill")
    ]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(apps) { app in
                PlaceholderAppIcon(app: app, size: 34)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct PlaceholderAppIcon: View {
    let app: AppPlaceholder
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: max(size * 0.22, 8), style: .continuous)
                .fill(app.gradient)
            Image(systemName: app.symbol)
                .font(.system(size: size * 0.43, weight: .semibold))
                .foregroundStyle(.white.opacity(0.96))
                .symbolRenderingMode(.hierarchical)
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.18), radius: 5, y: 2)
    }
}

private struct AppPlaceholder: Identifiable {
    let title: String
    let symbol: String

    var id: String { title }

    var gradient: LinearGradient {
        let palette = palettes[stablePaletteIndex]
        return LinearGradient(
            colors: palette,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var stablePaletteIndex: Int {
        title.unicodeScalars.reduce(0) { partial, scalar in
            (partial + Int(scalar.value)) % palettes.count
        }
    }

    private var palettes: [[Color]] {
        [
            [Color(red: 0.83, green: 0.10, blue: 0.12), Color(red: 1.00, green: 0.62, blue: 0.20)],
            [Color(red: 0.12, green: 0.38, blue: 0.72), Color(red: 0.24, green: 0.72, blue: 0.68)],
            [Color(red: 0.38, green: 0.18, blue: 0.72), Color(red: 0.95, green: 0.38, blue: 0.42)],
            [Color(red: 0.10, green: 0.50, blue: 0.28), Color(red: 0.78, green: 0.78, blue: 0.24)],
            [Color(red: 0.22, green: 0.25, blue: 0.32), Color(red: 0.60, green: 0.66, blue: 0.76)]
        ]
    }
}
