import SwiftUI

#if os(iOS)
struct MobileWallpaperExportPanel: View {
    let outputSizeDescription: String
    let exportState: WallpaperExportState
    let exportedURL: URL?
    let exportAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(outputSizeDescription, systemImage: WallpaperDevice.outputSymbolName)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .lineLimit(2)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    exportButton
                    shareButton
                }

                VStack(spacing: 8) {
                    exportButton
                    shareButton
                }
            }

            ExportStatusView(state: exportState, presentation: .detail)

            Text("保存后可在相册中通过系统分享菜单设为壁纸。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var exportButton: some View {
        Button(action: exportAction) {
            HStack(spacing: 8) {
                if exportState.isWorking {
                    ProgressView()
                        .controlSize(.small)
                        .tint(.white)
                } else {
                    Image(systemName: "square.and.arrow.down")
                }
                Text(exportState.isWorking ? "生成中" : "保存到相册")
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: MobileWallpaperEditorMetrics.primaryButtonHeight)
        }
        .buttonStyle(.borderedProminent)
        .disabled(exportState.isWorking)
        .accessibilityLabel(exportState.isWorking ? "正在生成壁纸" : "保存壁纸到相册")
    }

    @ViewBuilder
    private var shareButton: some View {
        if let exportedURL {
            ShareLink(item: exportedURL) {
                Label("分享", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: MobileWallpaperEditorMetrics.primaryButtonHeight)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel("分享已生成的壁纸")
        }
    }
}
#endif
