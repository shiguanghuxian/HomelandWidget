import Foundation

struct HomelandAsset: Identifiable, Hashable, Sendable {
    let id: String
    let symbol: HomelandSymbol
    let style: VisualStyle
    let theme: ThemeStyle
    let backgroundImageName: String
    let officialLayerName: String
    let title: String
    let subtitle: String
    let accessibilityLabel: String

    init(symbol: HomelandSymbol, style: VisualStyle, theme: ThemeStyle = .classicRedGold) {
        self.symbol = symbol
        self.style = style
        self.theme = theme
        id = "\(symbol.rawValue)-\(style.rawValue)-\(theme.rawValue)"
        backgroundImageName = "hw_\(symbol.assetKey)_\(style.rawValue)"
        officialLayerName = symbol.officialImageName ?? "symbol_\(symbol.assetKey)"
        title = "\(symbol.title) · \(style.title)"
        subtitle = "\(theme.title) · \(style.title)"
        accessibilityLabel = "\(symbol.title)，\(style.title)，\(theme.title)"
    }
}

enum HomelandAssetCatalog {
    static let visualSymbols: [HomelandSymbol] = HomelandSymbol.allCases.filter { $0 != .redScarf }

    static var allAssets: [HomelandAsset] {
        visualSymbols.flatMap { symbol in
            VisualStyle.allCases.map { style in
                HomelandAsset(symbol: symbol, style: style)
            }
        }
    }

    static func asset(
        symbol: HomelandSymbol,
        style: VisualStyle,
        theme: ThemeStyle = .classicRedGold
    ) -> HomelandAsset {
        HomelandAsset(symbol: symbol, style: style, theme: theme)
    }
}
