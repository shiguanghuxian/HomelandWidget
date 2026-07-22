import SwiftUI

#if os(iOS)
struct MobileWallpaperMaterialPanel: View {
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle

    private let symbolColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)

    var body: some View {
        VStack(alignment: .leading, spacing: MobileWallpaperEditorMetrics.controlSpacing) {
            MobileWallpaperControlSection(title: "主体素材", systemImage: "square.grid.2x2") {
                LazyVGrid(columns: symbolColumns, spacing: 8) {
                    ForEach(HomelandSymbol.displayOrder) { symbol in
                        symbolButton(symbol)
                    }
                }
            }

            MobileWallpaperControlSection(title: "视觉风格", systemImage: "paintpalette") {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(VisualStyle.allCases) { style in
                            styleButton(style)
                        }
                    }
                    .padding(.vertical, 2)
                }
                .scrollClipDisabled()
            }
        }
    }

    private func symbolButton(_ symbol: HomelandSymbol) -> some View {
        let isSelected = selectedSymbol == symbol
        return Button {
            selectedSymbol = symbol
        } label: {
            VStack(spacing: 6) {
                Image(systemName: symbol.systemImage)
                    .font(.headline)
                Text(symbol.title)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 64)
            .foregroundStyle(isSelected ? .white : .primary)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isSelected ? Color.accentColor : Color.secondary.opacity(0.12))
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(symbol.title)
        .accessibilityValue(isSelected ? "已选择" : "未选择")
    }

    private func styleButton(_ style: VisualStyle) -> some View {
        let isSelected = selectedStyle == style
        return Button {
            selectedStyle = style
        } label: {
            Text(style.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .foregroundStyle(isSelected ? .white : .primary)
                .padding(.horizontal, 14)
                .frame(minHeight: MobileWallpaperEditorMetrics.minimumTouchTarget)
                .background(
                    Capsule(style: .continuous)
                        .fill(isSelected ? Color.accentColor : Color.secondary.opacity(0.12))
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(style.title)
        .accessibilityValue(isSelected ? "已选择" : "未选择")
    }
}
#endif
