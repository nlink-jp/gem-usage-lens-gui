import XCTest
@testable import GemUsageLens

/// The notes for what the CLI (≥ 0.3.0, its ADR-0002) leaves out of the totals
/// and for regions it had to assume. Pure state → text rules.
final class ExcludedTests: XCTestCase {
    private let base = """
    {"first_day":"2026-11-30","last_day":"2026-11-30","active_days":1,"records":2,
     "prompt_tokens":1,"output_tokens":1,"thoughts_tokens":0,"cached_tokens":0,"total_tokens":2,
     "total_usd":1,"daily_avg_usd":1,"peak_day":"2026-11-30","peak_usd":1,"projection_30d_usd":30
    """

    private func decode(_ extra: String) throws -> Summary {
        try CLIJSON.decoder().decode(Summary.self, from: (base + extra + "}").data(using: .utf8)!)
    }

    func testDecodesTheNewKeys() throws {
        let s = try decode(#","excluded":{"openai":{"records":21,"tokens":765333}},"location_assumed_records":13"#)
        XCTAssertEqual(s.excluded, ["openai": KindCount(records: 21, tokens: 765333)])
        XCTAssertEqual(s.locationAssumedRecords, 13)
        let empty = try decode(#","excluded":{},"location_assumed_records":0"#)
        XCTAssertEqual(empty.excluded, [:])
        XCTAssertEqual(empty.locationAssumedRecords, 0)
    }

    func testAnOlderCLIStillDecodes() throws {
        let s = try decode("")
        XCTAssertNil(s.excluded)
        XCTAssertNil(s.locationAssumedRecords)
    }

    func testExcludedLabel() {
        XCTAssertNil(UsageModel.excludedLabel([:]))
        XCTAssertNil(UsageModel.excludedLabel(["openai": KindCount(records: 0, tokens: 0)]))
        XCTAssertEqual(UsageModel.excludedLabel(["openai": KindCount(records: 21, tokens: 765333)]),
                       "21 calls on openai not in the Vertex cost")
        XCTAssertEqual(UsageModel.excludedLabel(["openai": KindCount(records: 1, tokens: 5)]),
                       "1 call on openai not in the Vertex cost")
        XCTAssertEqual(UsageModel.excludedLabel(["openai": KindCount(records: 2, tokens: 5), "anthropic": KindCount(records: 1, tokens: 5)]),
                       "3 calls on anthropic, openai not in the Vertex cost")
    }

    func testLocationAssumedLabel() {
        XCTAssertNil(UsageModel.locationAssumedLabel(0))
        XCTAssertEqual(UsageModel.locationAssumedLabel(13), "13 calls priced as global — region not recorded")
        XCTAssertEqual(UsageModel.locationAssumedLabel(1), "1 call priced as global — region not recorded")
    }

    func testNotesKeepTheirOrderAndOnlyWhatHasSomethingToSay() {
        XCTAssertEqual(UsageModel.last30Notes(partial: 0, excluded: [:], locationAssumed: 0), [])
        XCTAssertEqual(UsageModel.last30Notes(partial: 2, excluded: ["openai": KindCount(records: 21, tokens: 1)], locationAssumed: 13), [
            "2 calls from older gem-agent transcripts — figures are a lower bound",
            "21 calls on openai not in the Vertex cost",
            "13 calls priced as global — region not recorded",
        ])
    }
}
