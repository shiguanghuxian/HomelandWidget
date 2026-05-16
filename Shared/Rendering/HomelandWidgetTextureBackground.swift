import SwiftUI

struct HomelandWidgetTextureBackground: View {
    let asset: HomelandAsset
    var renderStyle: HomelandWidgetRenderStyle = .fullColor

    var body: some View {
        ZStack {
            baseFill

            Image(asset.backgroundImageName)
                .resizable()
                .scaledToFill()
                .opacity(backgroundImageOpacity)

            LinearGradient(
                colors: shadeColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            HomelandTextureLines()
                .stroke(lineColor, lineWidth: renderStyle == .fullColor ? 0.65 : 0.75)
                .opacity(renderStyle == .fullColor ? 0.26 : 0.18)

            RadialGradient(
                colors: [
                    accentColor.opacity(renderStyle == .fullColor ? 0.28 : 0.10),
                    .clear
                ],
                center: .topTrailing,
                startRadius: 8,
                endRadius: 260
            )
        }
        .clipped()
    }

    @ViewBuilder
    private var baseFill: some View {
        switch renderStyle {
        case .fullColor:
            LinearGradient(
                colors: [
                    asset.theme.palette.primary,
                    asset.theme.palette.secondary
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .accented:
            LinearGradient(
                colors: [
                    Color(red: 0.28, green: 0.04, blue: 0.04),
                    Color(red: 0.12, green: 0.02, blue: 0.02)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .vibrant:
            LinearGradient(
                colors: [
                    Color(white: 0.12),
                    Color(white: 0.22)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var shadeColors: [Color] {
        switch renderStyle {
        case .fullColor:
            [
                .black.opacity(0.02),
                .black.opacity(0.18),
                .black.opacity(0.52)
            ]
        case .accented:
            [
                .black.opacity(0.02),
                .black.opacity(0.20),
                .black.opacity(0.54)
            ]
        case .vibrant:
            [
                .white.opacity(0.04),
                .black.opacity(0.20),
                .black.opacity(0.62)
            ]
        }
    }

    private var backgroundImageOpacity: Double {
        switch renderStyle {
        case .fullColor:
            0.82
        case .accented:
            0.20
        case .vibrant:
            0.14
        }
    }

    private var accentColor: Color {
        renderStyle == .fullColor ? asset.theme.palette.accent : .white
    }

    private var lineColor: Color {
        renderStyle == .fullColor ? .white : .white.opacity(0.72)
    }
}

private struct HomelandTextureLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let spacing: CGFloat = 18
        let overscan = rect.height
        var x = rect.minX - overscan

        while x < rect.maxX + overscan {
            path.move(to: CGPoint(x: x, y: rect.maxY))
            path.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
            x += spacing
        }

        return path
    }
}
