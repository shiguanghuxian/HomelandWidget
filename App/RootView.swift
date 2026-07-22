import SwiftUI

enum AppSection: String, CaseIterable, Identifiable {
    case gallery
    case preview
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .gallery: "素材库"
        case .preview: "预览"
        case .settings: "设置"
        }
    }

    var systemImage: String {
        switch self {
        case .gallery: "square.grid.2x2"
        case .preview: "rectangle.on.rectangle"
        case .settings: "slider.horizontal.3"
        }
    }
}

struct RootView: View {
    @State private var selectedSection: AppSection = .gallery
    @State private var selectedSymbol: HomelandSymbol = .nationalEmblem
    @State private var selectedStyle: VisualStyle = .landscapeLight
    @State private var selectedInfoMode: InfoMode = .festival
    @State private var selectedLayout: WidgetLayout = .emblemCard
    @State private var showsMaoQuote = MaoQuoteCatalog.defaultShowsQuote
    @State private var wallpaperPlacement = WallpaperPlacement.default
    @State private var wallpaperTextPlacement = WallpaperTextPlacement.default
    @State private var wallpaperTextScale = WallpaperRenderConfig.defaultTextScale
    @State private var wallpaperBackgroundSource = WallpaperBackgroundSource.builtInAsset
    @State private var wallpaperBackgroundBlurRadius = WallpaperRenderConfig.defaultBackgroundBlurRadius
    @State private var wallpaperShowsSymbolBackdrop = false

    var body: some View {
#if os(iOS)
        TabView {
            NavigationStack {
                GalleryView(
                    selectedSymbol: $selectedSymbol,
                    selectedStyle: $selectedStyle,
                    wallpaperPlacement: $wallpaperPlacement,
                    wallpaperTextPlacement: $wallpaperTextPlacement,
                    wallpaperTextScale: $wallpaperTextScale,
                    wallpaperBackgroundSource: $wallpaperBackgroundSource,
                    wallpaperBackgroundBlurRadius: $wallpaperBackgroundBlurRadius,
                    wallpaperShowsSymbolBackdrop: $wallpaperShowsSymbolBackdrop,
                    showsMaoQuote: $showsMaoQuote
                )
            }
            .tabItem { Label(AppSection.gallery.title, systemImage: AppSection.gallery.systemImage) }

            NavigationStack {
                PreviewView(
                    selectedSymbol: $selectedSymbol,
                    selectedStyle: $selectedStyle,
                    selectedInfoMode: $selectedInfoMode,
                    selectedLayout: $selectedLayout,
                    showsMaoQuote: $showsMaoQuote,
                    wallpaperPlacement: $wallpaperPlacement,
                    wallpaperTextPlacement: $wallpaperTextPlacement,
                    wallpaperTextScale: $wallpaperTextScale,
                    wallpaperBackgroundSource: $wallpaperBackgroundSource,
                    wallpaperBackgroundBlurRadius: $wallpaperBackgroundBlurRadius,
                    wallpaperShowsSymbolBackdrop: $wallpaperShowsSymbolBackdrop
                )
            }
            .tabItem { Label(AppSection.preview.title, systemImage: AppSection.preview.systemImage) }

            NavigationStack {
                SettingsView(
                    selectedInfoMode: $selectedInfoMode,
                    selectedLayout: $selectedLayout,
                    showsMaoQuote: $showsMaoQuote
                )
            }
            .tabItem { Label(AppSection.settings.title, systemImage: AppSection.settings.systemImage) }
        }
#else
        NavigationSplitView {
            List(AppSection.allCases, selection: $selectedSection) { section in
                Label(section.title, systemImage: section.systemImage)
                    .tag(section)
            }
            .listStyle(.sidebar)
            .navigationTitle("山河屏")
        } detail: {
            switch selectedSection {
            case .gallery:
                GalleryView(
                    selectedSymbol: $selectedSymbol,
                    selectedStyle: $selectedStyle,
                    wallpaperPlacement: $wallpaperPlacement,
                    wallpaperTextPlacement: $wallpaperTextPlacement,
                    wallpaperTextScale: $wallpaperTextScale,
                    wallpaperBackgroundSource: $wallpaperBackgroundSource,
                    wallpaperBackgroundBlurRadius: $wallpaperBackgroundBlurRadius,
                    wallpaperShowsSymbolBackdrop: $wallpaperShowsSymbolBackdrop,
                    showsMaoQuote: $showsMaoQuote
                )
            case .preview:
                PreviewView(
                    selectedSymbol: $selectedSymbol,
                    selectedStyle: $selectedStyle,
                    selectedInfoMode: $selectedInfoMode,
                    selectedLayout: $selectedLayout,
                    showsMaoQuote: $showsMaoQuote,
                    wallpaperPlacement: $wallpaperPlacement,
                    wallpaperTextPlacement: $wallpaperTextPlacement,
                    wallpaperTextScale: $wallpaperTextScale,
                    wallpaperBackgroundSource: $wallpaperBackgroundSource,
                    wallpaperBackgroundBlurRadius: $wallpaperBackgroundBlurRadius,
                    wallpaperShowsSymbolBackdrop: $wallpaperShowsSymbolBackdrop
                )
            case .settings:
                SettingsView(
                    selectedInfoMode: $selectedInfoMode,
                    selectedLayout: $selectedLayout,
                    showsMaoQuote: $showsMaoQuote
                )
            }
        }
        .frame(minWidth: 960, minHeight: 640)
#endif
    }
}

#Preview {
    RootView()
}
