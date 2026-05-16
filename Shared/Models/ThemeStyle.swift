import SwiftUI

struct ThemePalette {
    let primary: Color
    let secondary: Color
    let accent: Color
    let text: Color
}

enum ThemeStyle: String, CaseIterable, Identifiable, Hashable, Sendable {
    case system
    case classicRedGold
    case mountainGreen
    case nightGold
    case youthBright

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "跟随系统"
        case .classicRedGold: "红金经典"
        case .mountainGreen: "山河青绿"
        case .nightGold: "夜幕金辉"
        case .youthBright: "少年明亮"
        }
    }

    var palette: ThemePalette {
        switch self {
        case .system:
            ThemePalette(primary: .red, secondary: .blue, accent: .yellow, text: .primary)
        case .classicRedGold:
            ThemePalette(primary: Color(red: 0.72, green: 0.03, blue: 0.04), secondary: Color(red: 0.98, green: 0.72, blue: 0.20), accent: Color(red: 1.0, green: 0.89, blue: 0.56), text: .white)
        case .mountainGreen:
            ThemePalette(primary: Color(red: 0.04, green: 0.34, blue: 0.30), secondary: Color(red: 0.68, green: 0.77, blue: 0.52), accent: Color(red: 0.94, green: 0.72, blue: 0.24), text: .white)
        case .nightGold:
            ThemePalette(primary: Color(red: 0.06, green: 0.08, blue: 0.16), secondary: Color(red: 0.82, green: 0.55, blue: 0.16), accent: Color(red: 1.0, green: 0.82, blue: 0.34), text: .white)
        case .youthBright:
            ThemePalette(primary: Color(red: 0.92, green: 0.10, blue: 0.12), secondary: Color(red: 0.10, green: 0.48, blue: 0.82), accent: Color(red: 1.0, green: 0.86, blue: 0.22), text: .white)
        }
    }
}
