import XCTest

final class MaoQuoteCatalogTests: XCTestCase {
    func testQuoteCatalogHasDisplayableContent() {
        XCTAssertGreaterThanOrEqual(MaoQuoteCatalog.allQuotes.count, 30)
        XCTAssertTrue(MaoQuoteCatalog.allQuotes.allSatisfy { !$0.id.isEmpty })
        XCTAssertTrue(MaoQuoteCatalog.allQuotes.allSatisfy { !$0.text.isEmpty })
        XCTAssertTrue(MaoQuoteCatalog.allQuotes.allSatisfy { !$0.source.isEmpty })
    }

    func testQuoteAttributionUsesAuthorName() {
        XCTAssertTrue(MaoQuoteCatalog.allQuotes.allSatisfy { $0.authorAttribution == "--- 毛泽东" })
    }

    func testDailyQuoteIsStableForSameDate() throws {
        let date = try XCTUnwrap(makeDate(year: 2026, month: 5, day: 14))
        let first = MaoQuoteCatalog.quote(on: date)
        let second = MaoQuoteCatalog.quote(on: date)
        XCTAssertEqual(first, second)
    }

    func testDailyQuoteCanChangeAcrossDays() throws {
        let firstDay = try XCTUnwrap(makeDate(year: 2026, month: 5, day: 14))
        let secondDay = try XCTUnwrap(makeDate(year: 2026, month: 5, day: 15))
        XCTAssertNotEqual(MaoQuoteCatalog.quote(on: firstDay).id, MaoQuoteCatalog.quote(on: secondDay).id)
    }

    func testFestivalQuoteTakesPriority() throws {
        let date = try XCTUnwrap(makeDate(year: 2026, month: 10, day: 1))
        let event = try XCTUnwrap(FestivalCalendar.event(on: date))
        let quote = MaoQuoteCatalog.quote(on: date, event: event)
        XCTAssertTrue(quote.festivalIDs.contains("national-day"))
    }

    private func makeDate(year: Int, month: Int, day: Int) -> Date? {
        Calendar(identifier: .gregorian).date(from: DateComponents(year: year, month: month, day: day, hour: 9))
    }
}
