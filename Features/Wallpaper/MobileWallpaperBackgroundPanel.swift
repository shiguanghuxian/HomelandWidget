import PhotosUI
import SwiftUI

#if os(iOS)
struct MobileWallpaperBackgroundPanel: View {
    @Binding var backgroundSource: WallpaperBackgroundSource
    @Binding var backgroundBlurRadius: CGFloat
    @Binding var showsSymbolBackdrop: Bool
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var importState: MobileWallpaperBackgroundImportState = .idle
    @State private var showsMoreAdjustments = false

    var body: some View {
        VStack(alignment: .leading, spacing: MobileWallpaperEditorMetrics.controlSpacing) {
            MobileWallpaperControlSection(title: "壁纸底图", systemImage: "photo") {
                WallpaperBackgroundSourceStatus(
                    source: backgroundSource,
                    detail: "可选用当前壁纸原图或截图作为底图。"
                )

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) {
                        photoPicker
                        restoreButton
                    }

                    VStack(spacing: 8) {
                        photoPicker
                        restoreButton
                    }
                }

                if importState.isWorking {
                    HStack(spacing: 8) {
                        ProgressView()
                            .controlSize(.small)
                        Text("正在导入图片")
                            .font(.caption.weight(.medium))
                    }
                    .frame(minHeight: MobileWallpaperEditorMetrics.minimumTouchTarget)
                    .accessibilityElement(children: .combine)
                } else if let message = importState.message {
                    WallpaperStatusLabel(message: message, isSuccess: importState.isSuccess)
                }
            }

            MobileWallpaperMoreAdjustments(isExpanded: $showsMoreAdjustments) {
                VStack(alignment: .leading, spacing: 12) {
                    TouchFriendlySliderRow(
                        title: "底图模糊",
                        value: blurBinding,
                        range: Double(WallpaperRenderConfig.backgroundBlurRange.lowerBound)...Double(WallpaperRenderConfig.backgroundBlurRange.upperBound),
                        step: 1,
                        valueFormatter: { String(format: "%.0f", $0) }
                    )

                    Toggle("虚化主体背景", isOn: $showsSymbolBackdrop)
                        .font(.subheadline.weight(.medium))
                        .frame(minHeight: MobileWallpaperEditorMetrics.minimumTouchTarget)
                }
            }
        }
        .onChange(of: selectedPhotoItem) { _, item in
            importSelectedPhoto(item)
        }
    }

    private var photoPicker: some View {
        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
            Label(importState.isWorking ? "导入中" : "选择图片", systemImage: "photo.on.rectangle")
                .frame(maxWidth: .infinity)
                .frame(minHeight: MobileWallpaperEditorMetrics.primaryButtonHeight)
        }
        .buttonStyle(.borderedProminent)
        .disabled(importState.isWorking)
        .accessibilityLabel(importState.isWorking ? "正在导入图片" : "选择壁纸底图")
    }

    private var restoreButton: some View {
        Button(action: restoreBuiltInBackground) {
            Label("恢复内置", systemImage: "arrow.counterclockwise")
                .frame(maxWidth: .infinity)
                .frame(minHeight: MobileWallpaperEditorMetrics.primaryButtonHeight)
        }
        .buttonStyle(.bordered)
        .disabled(importState.isWorking || !backgroundSource.isCustomImage)
        .accessibilityLabel("恢复内置背景")
    }

    private var blurBinding: Binding<Double> {
        Binding(
            get: { Double(backgroundBlurRadius) },
            set: { backgroundBlurRadius = WallpaperRenderConfig.clampedBackgroundBlurRadius(CGFloat($0)) }
        )
    }

    private func restoreBuiltInBackground() {
        backgroundSource = .builtInAsset
        importState = .idle
    }

    private func importSelectedPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        importState = .working

        Task {
            do {
                guard let data = try await item.loadTransferable(type: Data.self) else {
                    throw WallpaperBackgroundImageStoreError.invalidImage
                }
                backgroundSource = try await WallpaperBackgroundImageStore.importImageData(
                    data,
                    suggestedName: "ios-wallpaper-background"
                )
                importState = .success("已使用所选图片。")
            } catch {
                importState = .failure(error.localizedDescription)
            }

            selectedPhotoItem = nil
        }
    }
}

private enum MobileWallpaperBackgroundImportState: Equatable {
    case idle
    case working
    case success(String)
    case failure(String)

    var isWorking: Bool {
        self == .working
    }

    var isSuccess: Bool {
        if case .success = self {
            return true
        }
        return false
    }

    var message: String? {
        switch self {
        case .idle, .working:
            nil
        case .success(let message), .failure(let message):
            message
        }
    }
}
#endif
