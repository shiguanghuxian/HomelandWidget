import SwiftUI

#if os(iOS)
struct MobileWallpaperBottomDrawer: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var selectedTool: WallpaperEditorTool
    @Binding var drawerState: WallpaperEditorDrawerState
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @Binding var placement: WallpaperPlacement
    @Binding var textPlacement: WallpaperTextPlacement
    @Binding var textScale: CGFloat
    @Binding var backgroundSource: WallpaperBackgroundSource
    @Binding var backgroundBlurRadius: CGFloat
    @Binding var showsSymbolBackdrop: Bool
    @Binding var showsText: Bool
    let outputSizeDescription: String
    let exportState: WallpaperExportState
    let exportedURL: URL?
    let availableHeight: CGFloat
    let requestReset: (WallpaperEditorResetTarget) -> Void
    let exportAction: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            drawerHandle

            if drawerState.isExpanded {
                ScrollView {
                    selectedToolContent
                        .padding(.horizontal, 2)
                        .padding(.bottom, 4)
                }
                .scrollIndicators(.visible)
                .frame(height: MobileWallpaperEditorMetrics.drawerContentHeight(for: availableHeight))

                Divider().opacity(0.45)
            }

            MobileWallpaperToolStrip(
                selectedTool: $selectedTool,
                drawerState: $drawerState,
                textIsEnabled: showsText
            )
        }
        .padding(.horizontal, MobileWallpaperEditorMetrics.drawerHorizontalPadding)
        .padding(.top, 6)
        .padding(.bottom, MobileWallpaperEditorMetrics.drawerVerticalPadding)
        .background(
            .regularMaterial,
            in: RoundedRectangle(
                cornerRadius: MobileWallpaperEditorMetrics.drawerCornerRadius,
                style: .continuous
            )
        )
        .animation(reduceMotion ? nil : .snappy(duration: 0.22), value: drawerState)
    }

    private var drawerHandle: some View {
        Button(action: toggleDrawer) {
            HStack(spacing: 10) {
                Capsule(style: .continuous)
                    .fill(.secondary.opacity(0.4))
                    .frame(width: 36, height: 5)

                Text(selectedTool.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Spacer(minLength: 0)

                Text(drawerState.isExpanded ? "收起" : "展开")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Image(systemName: drawerState.isExpanded ? "chevron.down" : "chevron.up")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: MobileWallpaperEditorMetrics.minimumTouchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .simultaneousGesture(drawerDragGesture)
        .accessibilityLabel(drawerState.isExpanded ? "收起编辑抽屉" : "展开编辑抽屉")
        .accessibilityValue("当前工具：\(selectedTool.title)")
    }

    private var drawerDragGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onEnded { value in
                let vertical = value.translation.height
                guard abs(vertical) > MobileWallpaperEditorMetrics.drawerDragThreshold else { return }
                setDrawerState(vertical > 0 ? .collapsed : .expanded)
            }
    }

    @ViewBuilder
    private var selectedToolContent: some View {
        switch selectedTool {
        case .materials:
            MobileWallpaperMaterialPanel(
                selectedSymbol: $selectedSymbol,
                selectedStyle: $selectedStyle
            )
        case .subject:
            MobileWallpaperSubjectPanel(
                placement: $placement,
                requestReset: { requestReset(.subject) }
            )
        case .text:
            MobileWallpaperTextPanel(
                showsText: $showsText,
                textPlacement: $textPlacement,
                textScale: $textScale,
                requestReset: { requestReset(.text) }
            )
        case .background:
            MobileWallpaperBackgroundPanel(
                backgroundSource: $backgroundSource,
                backgroundBlurRadius: $backgroundBlurRadius,
                showsSymbolBackdrop: $showsSymbolBackdrop
            )
        case .export:
            MobileWallpaperExportPanel(
                outputSizeDescription: outputSizeDescription,
                exportState: exportState,
                exportedURL: exportedURL,
                exportAction: exportAction
            )
        }
    }

    private func toggleDrawer() {
        setDrawerState(drawerState.isExpanded ? .collapsed : .expanded)
    }

    private func setDrawerState(_ state: WallpaperEditorDrawerState) {
        let animation: Animation? = reduceMotion ? nil : .snappy(duration: 0.22)
        withAnimation(animation) {
            drawerState = state
        }
    }
}
#endif
