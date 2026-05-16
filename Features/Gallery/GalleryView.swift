import SwiftUI

struct GalleryView: View {
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @State private var previewFamily: WidgetChromeFamily = .medium

    private let columns = [
        GridItem(.adaptive(minimum: 300, maximum: 420), spacing: 16)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Picker("预览尺寸", selection: $previewFamily) {
                ForEach(WidgetChromeFamily.allCases) { family in
                    Text(family.title).tag(family)
                }
            }
            .pickerStyle(.segmented)
            .padding([.horizontal, .top])

            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(HomelandAssetCatalog.allAssets) { asset in
                        Button {
                            selectedSymbol = asset.symbol
                            selectedStyle = asset.style
                        } label: {
                            GalleryAssetTile(asset: asset, previewFamily: previewFamily)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(asset.accessibilityLabel)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("素材库")
    }
}

private struct GalleryAssetTile: View {
    let asset: HomelandAsset
    let previewFamily: WidgetChromeFamily

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ScaledWidgetPreview(
                family: previewFamily,
                asset: asset,
                infoMode: .festival,
                layout: .emblemCard,
                date: .now
            )

            VStack(alignment: .leading, spacing: 3) {
                Text(asset.title)
                    .font(.headline)
                    .lineLimit(1)
                Text(asset.style.title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(10)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
