import SwiftUI

struct WallpaperPanelSection<Content: View>: View {
    let title: String
    let systemImage: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: systemImage)
                .font(.headline)

            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.secondary.opacity(0.08))
        )
    }
}

struct WallpaperBackgroundSourceStatus: View {
    let source: WallpaperBackgroundSource
    var detail: String?

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: source.isCustomImage ? "photo.fill" : "mountain.2.fill")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(Circle().fill(source.isCustomImage ? Color.accentColor : Color.secondary))

            VStack(alignment: .leading, spacing: 2) {
                Text(source.displayTitle)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)

                Text(detail ?? source.defaultDetail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct WallpaperStatusLabel: View {
    let message: String
    let isSuccess: Bool

    var body: some View {
        Label(message, systemImage: isSuccess ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
            .font(.caption)
            .foregroundStyle(isSuccess ? .green : .orange)
            .fixedSize(horizontal: false, vertical: true)
    }
}

private extension WallpaperBackgroundSource {
    var defaultDetail: String {
        switch self {
        case .builtInAsset:
            "使用山河屏内置山河/古迹背景。"
        case .customImageFile:
            "使用你选择的本地图片作为壁纸底图。"
        }
    }
}
