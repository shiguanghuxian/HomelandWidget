import SwiftUI

#if os(iOS)
struct TouchFriendlySliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    var step: Double?
    var valueFormatter: ((Double) -> String)?

    init(
        title: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        step: Double? = nil,
        valueFormatter: ((Double) -> String)? = nil
    ) {
        self.title = title
        _value = value
        self.range = range
        self.step = step
        self.valueFormatter = valueFormatter
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)

                Spacer(minLength: 8)

                Text(valueText)
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Group {
                if let step {
                    Slider(value: $value, in: range, step: step)
                } else {
                    Slider(value: $value, in: range)
                }
            }
            .frame(minHeight: MobileWallpaperEditorMetrics.minimumTouchTarget)
            .accessibilityLabel(title)
            .accessibilityValue(valueText)
        }
    }

    private var valueText: String {
        if let valueFormatter {
            return valueFormatter(value)
        }

        return String(format: "%.0f%%", value * 100)
    }
}
#endif
