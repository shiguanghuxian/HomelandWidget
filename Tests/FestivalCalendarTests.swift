import XCTest

final class FestivalCalendarTests: XCTestCase {
    func testFixedFestivalLookup() throws {
        let date = try XCTUnwrap(makeDate(year: 2026, month: 10, day: 1))
        XCTAssertEqual(FestivalCalendar.event(on: date)?.title, "国庆节")
    }

    func testNextRefreshIsNextDayStart() throws {
        let date = try XCTUnwrap(makeDate(year: 2026, month: 5, day: 14, hour: 15))
        let next = FestivalCalendar.nextRefresh(after: date)
        let components = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day, .hour, .minute], from: next)
        XCTAssertEqual(components.year, 2026)
        XCTAssertEqual(components.month, 5)
        XCTAssertEqual(components.day, 15)
        XCTAssertEqual(components.hour, 0)
        XCTAssertEqual(components.minute, 0)
    }

    private func makeDate(year: Int, month: Int, day: Int, hour: Int = 9) -> Date? {
        Calendar(identifier: .gregorian).date(from: DateComponents(year: year, month: month, day: day, hour: hour))
    }
}

