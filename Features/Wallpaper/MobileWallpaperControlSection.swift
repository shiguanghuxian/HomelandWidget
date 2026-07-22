import SwiftUI

#if os(iOS)
struct MobileWallpaperControlSection<Content: View>: View {
    let title: String
    let systemImage: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: systemImage)
                .font(.headline)

            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct MobileWallpaperMoreAdjustments<Content: View>: View {
    @Binding var isExpanded: Bool
    @ViewBuilder let content: Content

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            content
                .padding(.top, 10)
        } label: {
            Label("更多调整", systemImage: "slider.horizontal.3")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: MobileWallpaperEditorMetrics.minimumTouchTarget, alignment: .leading)
                .contentShape(Rectangle())
        }
        .tint(.primary)
    }
}
#endif
