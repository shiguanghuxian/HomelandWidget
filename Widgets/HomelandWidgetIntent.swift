import AppIntents
import Foundation
import WidgetKit

extension HomelandSymbol: AppEnum {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "标志"
    static var caseDisplayRepresentations: [HomelandSymbol: DisplayRepresentation] = [
        .nationalFlag: "国旗",
        .nationalEmblem: "国徽",
        .partyFlag: "党旗",
        .partyEmblem: "党徽",
        .youngPioneersFlag: "少先队队旗",
        .youngPioneersEmblem: "少先队队徽",
        .redScarf: "红领巾"
    ]
}

extension VisualStyle: AppEnum {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "视觉风格"
    static var caseDisplayRepresentations: [VisualStyle: DisplayRepresentation] = [
        .standard: "标准庄重",
        .relief3D: "立体浮雕",
        .landscapeLight: "山河光影",
        .festival: "节日礼赞",
        .youthClean: "青少年清新"
    ]
}

extension ThemeStyle: AppEnum {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "主题"
    static var caseDisplayRepresentations: [ThemeStyle: DisplayRepresentation] = [
        .system: "跟随系统",
        .classicRedGold: "红金经典",
        .mountainGreen: "山河青绿",
        .nightGold: "夜幕金辉",
        .youthBright: "少年明亮"
    ]
}

extension InfoMode: AppEnum {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "信息"
    static var caseDisplayRepresentations: [InfoMode: DisplayRepresentation] = [
        .none: "纯展示",
        .date: "日期",
        .festival: "日期节日"
    ]
}

extension WidgetLayout: AppEnum {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "布局"
    static var caseDisplayRepresentations: [WidgetLayout: DisplayRepresentation] = [
        .emblemCard: "徽章卡",
        .flagBanner: "旗帜横幅",
        .landscapePanorama: "山河全景",
        .todayCommemoration: "今日纪念",
        .lockscreenMinimal: "极简锁屏"
    ]
}

struct HomelandWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "山河屏"
    static var description = IntentDescription("选择标志、风格、主题、信息和布局。")

    @Parameter(title: "标志", default: .nationalFlag)
    var symbol: HomelandSymbol

    @Parameter(title: "风格", default: .landscapeLight)
    var style: VisualStyle

    @Parameter(title: "主题", default: .classicRedGold)
    var theme: ThemeStyle

    @Parameter(title: "信息", default: .festival)
    var infoMode: InfoMode

    @Parameter(title: "布局", default: .emblemCard)
    var layout: WidgetLayout

    @Parameter(title: "毛选语句", default: true)
    var showsMaoQuote: Bool
}
