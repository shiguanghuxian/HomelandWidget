import SwiftUI

#if os(iOS)
struct ExportStatusView: View {
    enum Presentation {
        case banner
        case detail
    }

    let state: WallpaperExportState
    var presentation: Presentation = .detail

    var body: some View {
        if state != .idle {
            HStack(alignment: .center, spacing: 10) {
                statusIcon

                Text(statusText)
                    .font(presentation == .banner ? .caption.weight(.semibold) : .subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .lineLimit(presentation == .banner ? 2 : nil)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .frame(minHeight: MobileWallpaperEditorMetrics.minimumTouchTarget)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .accessibilityElement(children: .combine)
            .accessibilityLabel(statusText)
        }
    }

    @ViewBuilder
    private var statusIcon: some View {
        switch state {
        case .idle:
            EmptyView()
        case .working:
            ProgressView()
                .controlSize(.small)
                .accessibilityHidden(true)
        case .success:
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .accessibilityHidden(true)
        case .failure:
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
                .accessibilityHidden(true)
        }
    }

    private var statusText: String {
        switch state {
        case .idle:
            ""
        case .working:
            "正在生成壁纸，请稍候"
        case .success(let message), .failure(let message):
            message
        }
    }
}
#endif
