import SwiftUI

#if os(iOS)
struct MobileWallpaperEditorToolbar: View {
    let title: String
    let subtitle: String
    let interaction: MobileWallpaperCanvasInteraction
    let dismissAction: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: dismissAction) {
                Image(systemName: "xmark")
                    .font(.headline)
                    .frame(
                        width: MobileWallpaperEditorMetrics.minimumTouchTarget,
                        height: MobileWallpaperEditorMetrics.minimumTouchTarget
                    )
            }
            .buttonStyle(.plain)
            .background(.regularMaterial, in: Circle())
            .accessibilityLabel("关闭壁纸编辑")

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.72))
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            Label(interaction.title, systemImage: interaction.systemImage)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 10)
                .frame(minHeight: MobileWallpaperEditorMetrics.minimumTouchTarget)
                .background(.regularMaterial, in: Capsule(style: .continuous))
                .accessibilityHint(interaction.accessibilityHint)
        }
    }
}
#endif
