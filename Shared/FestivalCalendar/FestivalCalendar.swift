import Foundation

struct FestivalEvent: Equatable, Identifiable, Sendable {
    let id: String
    let title: String
    let month: Int
    let day: Int
    let isLunar: Bool
}

enum FestivalCalendar {
    private static let fixedEvents: [FestivalEvent] = [
        FestivalEvent(id: "new-year", title: "元旦", month: 1, day: 1, isLunar: false),
        FestivalEvent(id: "labor-day", title: "劳动节", month: 5, day: 1, isLunar: false),
        FestivalEvent(id: "youth-day", title: "青年节", month: 5, day: 4, isLunar: false),
        FestivalEvent(id: "children-day", title: "儿童节", month: 6, day: 1, isLunar: false),
        FestivalEvent(id: "party-day", title: "建党节", month: 7, day: 1, isLunar: false),
        FestivalEvent(id: "army-day", title: "建军节", month: 8, day: 1, isLunar: false),
        FestivalEvent(id: "national-day", title: "国庆节", month: 10, day: 1, isLunar: false),
        FestivalEvent(id: "young-pioneers-day", title: "少先队建队日", month: 10, day: 13, isLunar: false)
    ]

    private static let lunarEvents: [FestivalEvent] = [
        FestivalEvent(id: "spring-festival", title: "春节", month: 1, day: 1, isLunar: true)
    ]

    static func event(on date: Date, calendar: Calendar = Calendar(identifier: .gregorian)) -> FestivalEvent? {
        let components = calendar.dateComponents([.month, .day], from: date)
        if let event = fixedEvents.first(where: { $0.month == components.month && $0.day == components.day }) {
            return event
        }

        let chineseCalendar = Calendar(identifier: .chinese)
        let lunarComponents = chineseCalendar.dateComponents([.month, .day], from: date)
        return lunarEvents.first { $0.month == lunarComponents.month && $0.day == lunarComponents.day }
    }

    static func displayDate(for date: Date, locale: Locale = Locale(identifier: "zh_CN")) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateFormat = "M月d日 EEEE"
        return formatter.string(from: date)
    }

    static func nextRefresh(after date: Date, calendar: Calendar = Calendar(identifier: .gregorian)) -> Date {
        let start = calendar.startOfDay(for: date)
        return calendar.date(byAdding: .day, value: 1, to: start) ?? date.addingTimeInterval(24 * 60 * 60)
    }
}
