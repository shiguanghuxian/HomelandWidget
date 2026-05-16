import XCTest

final class MaoEncouragementCatalogTests: XCTestCase {
    func testEncouragementCatalogCoversEveryQuote() {
        for quote in MaoQuoteCatalog.allQuotes {
            let encouragements = MaoEncouragementCatalog.encouragements(for: quote)
            XCTAssertGreaterThanOrEqual(encouragements.count, 3, "\(quote.id) should have local encouragement copy.")
        }
    }

    func testEncouragementCopyIsDisplayable() {
        for quote in MaoQuoteCatalog.allQuotes {
            let encouragements = MaoEncouragementCatalog.encouragements(for: quote)
            XCTAssertTrue(encouragements.allSatisfy { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
        }
    }

    func testSeededRandomSelectionUsesQuoteCopy() throws {
        let quote = try XCTUnwrap(MaoQuoteCatalog.allQuotes.first { $0.id == "investigation" })
        var generator = FixedRandomNumberGenerator(values: [0, 1, 2, 3])
        let selected = MaoEncouragementCatalog.random(for: quote, using: &generator)
        XCTAssertTrue(MaoEncouragementCatalog.encouragements(for: quote).contains(selected))
    }

    func testNilQuoteDoesNotGenerateEncouragement() {
        let quote: MaoQuote? = nil
        XCTAssertNil(quote.map { MaoEncouragementCatalog.random(for: $0) })
    }
}

private struct FixedRandomNumberGenerator: RandomNumberGenerator {
    var values: [UInt64]
    private var index = 0

    init(values: [UInt64]) {
        self.values = values
    }

    mutating func next() -> UInt64 {
        defer { index += 1 }
        return values[index % values.count]
    }
}
