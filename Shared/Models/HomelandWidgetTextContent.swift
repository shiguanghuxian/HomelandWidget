import Foundation

struct HomelandWidgetTextContent {
    let maoQuote: MaoQuote?
    let encouragementText: String?

    static func make(date: Date, showsMaoQuote: Bool) -> HomelandWidgetTextContent {
        let event = FestivalCalendar.event(on: date)
        return make(date: date, showsMaoQuote: showsMaoQuote, event: event)
    }

    static func make(
        date: Date,
        showsMaoQuote: Bool,
        event: FestivalEvent?
    ) -> HomelandWidgetTextContent {
        guard showsMaoQuote else {
            return HomelandWidgetTextContent(maoQuote: nil, encouragementText: nil)
        }

        let quote = MaoQuoteCatalog.quote(on: date, event: event)
        return HomelandWidgetTextContent(
            maoQuote: quote,
            encouragementText: MaoEncouragementCatalog.random(for: quote)
        )
    }
}
