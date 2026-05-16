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
        case .settings: "主题"
        }
    }

    var systemImage: String {
        switch self {
        case .gallery: "square.grid.2x2"
        case .preview: "rectangle.inset.filled"
        case .settings: "slider.horizontal.3"
        }
    }
}

struct RootView: View {
    @State private var selectedSection: AppSection = .gallery
    @State private var selectedSymbol: HomelandSymbol = .nationalFlag
    @State private var selectedStyle: VisualStyle = .landscapeLight
    @State private var selectedTheme: ThemeStyle = .classicRedGold
    @State private var selectedInfoMode: InfoMode = .festival
    @State private var selectedLayout: WidgetLayout = .emblemCard
    @State private var showsMaoQuote = MaoQuoteCatalog.defaultShowsQuote

    var body: some View {
#if os(iOS)
        TabView {
            NavigationStack {
                GalleryView(selectedSymbol: $selectedSymbol, selectedStyle: $selectedStyle)
            }
            .tabItem { Label(AppSection.gallery.title, systemImage: AppSection.gallery.systemImage) }

            NavigationStack {
                PreviewView(
                    selectedSymbol: $selectedSymbol,
                    selectedStyle: $selectedStyle,
                    selectedTheme: $selectedTheme,
                    selectedInfoMode: $selectedInfoMode,
                    selectedLayout: $selectedLayout,
                    showsMaoQuote: $showsMaoQuote
                )
            }
            .tabItem { Label(AppSection.preview.title, systemImage: AppSection.preview.systemImage) }

            NavigationStack {
                ThemeSettingsView(
                    selectedTheme: $selectedTheme,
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
                GalleryView(selectedSymbol: $selectedSymbol, selectedStyle: $selectedStyle)
            case .preview:
                PreviewView(
                    selectedSymbol: $selectedSymbol,
                    selectedStyle: $selectedStyle,
                    selectedTheme: $selectedTheme,
                    selectedInfoMode: $selectedInfoMode,
                    selectedLayout: $selectedLayout,
                    showsMaoQuote: $showsMaoQuote
                )
            case .settings:
                ThemeSettingsView(
                    selectedTheme: $selectedTheme,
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
