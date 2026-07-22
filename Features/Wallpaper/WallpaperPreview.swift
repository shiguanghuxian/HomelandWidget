import SwiftUI

enum WallpaperCanvasEditableLayer: String, CaseIterable, Identifiable {
    case subject
    case text

    var id: String { rawValue }

    var title: String {
        switch self {
        case .subject: "主体"
        case .text: "文字"
        }
    }
}

enum WallpaperCanvasDragMode: Hashable {
    case automatic
    case locked(WallpaperCanvasEditableLayer)
    case disabled
}

struct WallpaperPreview: View {
    let config: WallpaperRenderConfig
    var cornerRadius: CGFloat = 8

    var body: some View {
        WallpaperPreviewCanvas(config: config)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: .black.opacity(0.20), radius: 24, y: 12)
            .padding(12)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct InteractiveWallpaperPreview: View {
    let config: WallpaperRenderConfig
    @Binding var placement: WallpaperPlacement
    @Binding var textPlacement: WallpaperTextPlacement
    var dragMode: WallpaperCanvasDragMode = .automatic
    var allowsDoubleTapReset = true
    var cornerRadius: CGFloat = 8

    var body: some View {
        WallpaperInteractiveCanvas(
            config: config,
            placement: $placement,
            textPlacement: $textPlacement,
            dragMode: dragMode,
            allowsDoubleTapReset: allowsDoubleTapReset
        )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: .black.opacity(0.20), radius: 24, y: 12)
            .padding(12)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct WallpaperPreviewCanvas: View {
    let config: WallpaperRenderConfig

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width / config.outputSize.width, proxy.size.height / config.outputSize.height)
            let scaledSize = CGSize(width: config.outputSize.width * scale, height: config.outputSize.height * scale)

            HomelandWallpaperView(config: config)
                .scaleEffect(scale, anchor: .topLeading)
                .frame(width: scaledSize.width, height: scaledSize.height, alignment: .topLeading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .aspectRatio(config.outputSize.width / config.outputSize.height, contentMode: .fit)
    }
}

struct WallpaperInteractiveCanvas: View {
    let config: WallpaperRenderConfig
    @Binding var placement: WallpaperPlacement
    @Binding var textPlacement: WallpaperTextPlacement
    var dragMode: WallpaperCanvasDragMode = .automatic
    var allowsDoubleTapReset = true
    @State private var dragStartPlacement: WallpaperPlacement?
    @State private var dragStartTextPlacement: WallpaperTextPlacement?
    @State private var magnificationStartScale: CGFloat?
    @State private var activeDragTarget: WallpaperCanvasEditableLayer?
    @State private var usesDirectTextDrag = false

    var body: some View {
        GeometryReader { proxy in
            let canvasSize = WallpaperDisplayCanvas.canvasSize(
                for: config.outputSize,
                in: proxy.size
            )
            let canvasOrigin = CGPoint(
                x: (proxy.size.width - canvasSize.width) / 2,
                y: (proxy.size.height - canvasSize.height) / 2
            )

            WallpaperDisplayCanvas(config: currentConfig)
                .contentShape(Rectangle())
                .gesture(dragGesture(canvasSize: canvasSize, canvasOrigin: canvasOrigin))
                .simultaneousGesture(magnificationGesture)
                .onTapGesture(count: 2) {
                    if allowsDoubleTapReset {
                        resetActiveEditableLayer()
                    }
                }
        }
        .aspectRatio(config.outputSize.width / config.outputSize.height, contentMode: .fit)
        .accessibilityHint(accessibilityHint)
    }

    private var currentConfig: WallpaperRenderConfig {
        var updated = config
        updated.placement = placement
        updated.textPlacement = textPlacement
        return updated
    }

    private func dragGesture(canvasSize: CGSize, canvasOrigin: CGPoint) -> some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { value in
                guard dragMode != .disabled else { return }
                guard canvasSize.width > 0, canvasSize.height > 0 else { return }

                let localStartLocation = CGPoint(
                    x: value.startLocation.x - canvasOrigin.x,
                    y: value.startLocation.y - canvasOrigin.y
                )
                let localLocation = CGPoint(
                    x: value.location.x - canvasOrigin.x,
                    y: value.location.y - canvasOrigin.y
                )

                if activeDragTarget == nil {
                    let metrics = WallpaperLayoutMetrics(
                        size: canvasSize,
                        symbol: config.asset.symbol,
                        placement: placement,
                        textPlacement: textPlacement,
                        textScale: config.textScale
                    )
                    activeDragTarget = resolvedDragTarget(
                        localStartLocation: localStartLocation,
                        metrics: metrics
                    )
                    usesDirectTextDrag = shouldDirectlyMoveText(
                        localStartLocation: localStartLocation,
                        metrics: metrics
                    )
                }

                switch activeDragTarget {
                case .text:
                    moveText(
                        canvasSize: canvasSize,
                        localLocation: localLocation,
                        translation: value.translation
                    )
                case .subject, .none:
                    if dragStartPlacement == nil {
                        dragStartPlacement = placement
                    }
                    guard let dragStartPlacement else { return }
                    placement = WallpaperLayoutMetrics.placementByDraggingSubject(
                        from: dragStartPlacement,
                        canvasSize: canvasSize,
                        symbol: config.asset.symbol,
                        translation: value.translation
                    )
                }
            }
            .onEnded { _ in
                dragStartPlacement = nil
                dragStartTextPlacement = nil
                activeDragTarget = nil
                usesDirectTextDrag = false
            }
    }

    private func resolvedDragTarget(
        localStartLocation: CGPoint,
        metrics: WallpaperLayoutMetrics
    ) -> WallpaperCanvasEditableLayer? {
        switch dragMode {
        case .automatic:
            config.showsText && metrics.textRect.contains(localStartLocation) ? .text : .subject
        case .locked(.subject):
            .subject
        case .locked(.text):
            config.showsText ? .text : nil
        case .disabled:
            nil
        }
    }

    private func shouldDirectlyMoveText(
        localStartLocation: CGPoint,
        metrics: WallpaperLayoutMetrics
    ) -> Bool {
        guard case .locked(.text) = dragMode else { return false }
        return config.showsText && !metrics.textRect.contains(localStartLocation)
    }

    private func moveText(
        canvasSize: CGSize,
        localLocation: CGPoint,
        translation: CGSize
    ) {
        if usesDirectTextDrag {
            textPlacement = WallpaperLayoutMetrics.placementForTextCenter(
                localLocation,
                canvasSize: canvasSize,
                textPlacement: textPlacement,
                textScale: config.textScale
            )
            return
        }

        if dragStartTextPlacement == nil {
            dragStartTextPlacement = textPlacement
        }
        guard let dragStartTextPlacement else { return }
        textPlacement = WallpaperLayoutMetrics.placementByDraggingText(
            from: dragStartTextPlacement,
            canvasSize: canvasSize,
            translation: translation,
            textScale: config.textScale
        )
    }

    private var magnificationGesture: some Gesture {
        MagnificationGesture()
            .onChanged { value in
                guard dragMode != .disabled else { return }
                if magnificationStartScale == nil {
                    magnificationStartScale = placement.subjectScale
                }
                let startScale = magnificationStartScale ?? placement.subjectScale
                placement.subjectScale = WallpaperPlacement.clampedSubjectScale(startScale * value)
            }
            .onEnded { _ in
                magnificationStartScale = nil
            }
    }

    private func resetActiveEditableLayer() {
        switch dragMode {
        case .automatic, .locked(.subject):
            placement = .default
        case .locked(.text):
            if config.showsText {
                textPlacement = .default
            }
        case .disabled:
            break
        }
    }

    private var accessibilityHint: String {
        switch dragMode {
        case .automatic:
            allowsDoubleTapReset
                ? "可拖动主体或文字，双指缩放主体，双击恢复主体默认位置"
                : "可拖动主体或文字，双指缩放主体"
        case .locked(.subject):
            allowsDoubleTapReset
                ? "可拖动主体，双指缩放主体，双击恢复主体默认位置"
                : "可拖动主体，双指缩放主体"
        case .locked(.text):
            allowsDoubleTapReset
                ? "可拖动文字到任意安全位置，双击恢复文字默认位置"
                : "可拖动文字到任意安全位置"
        case .disabled:
            "画布当前仅用于预览，选择主体或文字工具后可以调整"
        }
    }
}
