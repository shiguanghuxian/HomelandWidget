import Foundation

struct HomelandAsset: Identifiable, Hashable, Sendable {
    let id: String
    let symbol: HomelandSymbol
    let style: VisualStyle
    let backgroundImageName: String
    let officialLayerName: String
    let title: String
    let subtitle: String
    let accessibilityLabel: String

    init(symbol: HomelandSymbol, style: VisualStyle) {
        self.symbol = symbol
        self.style = style
        id = "\(symbol.rawValue)-\(style.rawValue)"
        backgroundImageName = "hw_\(symbol.assetKey)_\(style.rawValue)"
        officialLayerName = symbol.officialImageName ?? "symbol_\(symbol.assetKey)"
        title = "\(symbol.title) · \(style.title)"
        subtitle = style.title
        accessibilityLabel = "\(symbol.title)，\(style.title)"
    }
}

enum HomelandAssetCatalog {
    static let visualSymbols: [HomelandSymbol] = HomelandSymbol.displayOrder

    static var allAssets: [HomelandAsset] {
        visualSymbols.flatMap { symbol in
            VisualStyle.allCases.map { style in
                HomelandAsset(symbol: symbol, style: style)
            }
        }
    }

    static func asset(
        symbol: HomelandSymbol,
        style: VisualStyle
    ) -> HomelandAsset {
        HomelandAsset(symbol: symbol, style: style)
    }
}

enum GallerySymbolFilter: Hashable, Identifiable, Sendable {
    case all
    case symbol(HomelandSymbol)

    var id: String {
        switch self {
        case .all:
            "all"
        case .symbol(let symbol):
            symbol.id
        }
    }

    static var allCases: [GallerySymbolFilter] {
        [.all] + HomelandSymbol.displayOrder.map(GallerySymbolFilter.symbol)
    }

    var title: String {
        switch self {
        case .all:
            "全部"
        case .symbol(let symbol):
            symbol.shortTitle
        }
    }

    var systemImage: String {
        switch self {
        case .all:
            "square.grid.2x2.fill"
        case .symbol(let symbol):
            symbol.systemImage
        }
    }

    func matches(_ asset: HomelandAsset) -> Bool {
        switch self {
        case .all:
            true
        case .symbol(let symbol):
            asset.symbol == symbol
        }
    }
}
