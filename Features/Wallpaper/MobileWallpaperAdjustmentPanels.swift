import SwiftUI

#if os(iOS)
struct MobileWallpaperSubjectPanel: View {
    @Binding var placement: WallpaperPlacement
    let requestReset: () -> Void
    @State private var showsMoreAdjustments = false

    var body: some View {
        VStack(alignment: .leading, spacing: MobileWallpaperEditorMetrics.controlSpacing) {
            panelHeader(title: "主体调整", resetLabel: "重置主体", action: requestReset)

            Label("拖动主体调整位置，双指缩放。", systemImage: "hand.draw")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            TouchFriendlySliderRow(
                title: "主体大小",
                value: scaleBinding,
                range: WallpaperDevice.subjectScaleRange
            )

            MobileWallpaperMoreAdjustments(isExpanded: $showsMoreAdjustments) {
                WallpaperPositionPresetGrid(placement: $placement)
            }
        }
    }

    private var scaleBinding: Binding<Double> {
        Binding(
            get: { Double(placement.subjectScale) },
            set: { placement.subjectScale = WallpaperPlacement.clampedSubjectScale(CGFloat($0)) }
        )
    }
}

struct MobileWallpaperTextPanel: View {
    @Binding var showsText: Bool
    @Binding var textPlacement: WallpaperTextPlacement
    @Binding var textScale: CGFloat
    let requestReset: () -> Void
    @State private var showsMoreAdjustments = false

    var body: some View {
        VStack(alignment: .leading, spacing: MobileWallpaperEditorMetrics.controlSpacing) {
            panelHeader(title: "文字调整", resetLabel: "重置文字", action: requestReset)

            Toggle("显示毛选文字", isOn: $showsText)
                .font(.subheadline.weight(.medium))
                .frame(minHeight: MobileWallpaperEditorMetrics.minimumTouchTarget)

            if showsText {
                Label("拖动画布上的文字调整位置。", systemImage: "text.cursor")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                TouchFriendlySliderRow(
                    title: "文字大小",
                    value: textScaleBinding,
                    range: Double(WallpaperRenderConfig.textScaleRange.lowerBound)...Double(WallpaperRenderConfig.textScaleRange.upperBound)
                )

                MobileWallpaperMoreAdjustments(isExpanded: $showsMoreAdjustments) {
                    WallpaperTextPositionPresetGrid(placement: $textPlacement)
                }
            } else {
                Label("开启后可在画布上拖动文字。", systemImage: "text.badge.plus")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var textScaleBinding: Binding<Double> {
        Binding(
            get: { Double(textScale) },
            set: { textScale = WallpaperRenderConfig.clampedTextScale(CGFloat($0)) }
        )
    }
}

private func panelHeader(
    title: String,
    resetLabel: String,
    action: @escaping () -> Void
) -> some View {
    HStack(spacing: 10) {
        Text(title)
            .font(.headline)

        Spacer(minLength: 8)

        Button(action: action) {
            Label(resetLabel, systemImage: "arrow.counterclockwise")
                .font(.subheadline.weight(.semibold))
                .labelStyle(.titleAndIcon)
                .frame(minHeight: MobileWallpaperEditorMetrics.minimumTouchTarget)
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(resetLabel)
    }
}
#endif
