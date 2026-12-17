import XCTest
@testable import GemUsageLens

final class RefreshTests: XCTestCase {
    // A child that writes more than a pipe holds to stderr must not hang the
    // call, whether it then succeeds or fails.
    //
    // The calls run off the test's thread with a deadline: the defect this
    // guards against is a deadlock, and a deadlock inline would hang the suite
    // instead of failing the test.
    func testRunDrainsStderrWhileReadingStdout() throws {
        let noisy = "head -c 300000 /dev/zero | tr '\\0' 'e' >&2; printf ok"
        let finished = expectation(description: "both calls return")
        DispatchQueue.global().async {
            let out = try? CLIRunner.run(executable: "/bin/sh", ["-c", noisy])
            XCTAssertEqual(out.flatMap { String(data: $0, encoding: .utf8) }, "ok")

            do {
                _ = try CLIRunner.run(executable: "/bin/sh", ["-c", noisy + "; exit 3"])
                XCTFail("a non-zero exit did not throw")
            } catch CLIError.runFailed(_, let detail) {
                XCTAssertEqual(detail.count, 300_000, "the whole of stderr is kept for the detail")
            } catch {
                XCTFail("unexpected error: \(error)")
            }
            finished.fulfill()
        }
        wait(for: [finished], timeout: 20)
    }

    // A grandchild that keeps stderr open must not hold the call past the
    // child's exit by more than the drain's grace period.
    func testRunDoesNotWaitForeverOnAStderrHeldOpen() throws {
        let finished = expectation(description: "the call returns")
        DispatchQueue.global().async {
            let out = try? CLIRunner.run(executable: "/bin/sh", ["-c", "(sleep 30 >/dev/null) & printf ok"])
            XCTAssertEqual(out.flatMap { String(data: $0, encoding: .utf8) }, "ok")
            finished.fulfill()
        }
        wait(for: [finished], timeout: 15)
    }

    func testIngestNotice() {
        XCTAssertNil(UsageModel.ingestNotice {})
        let s = UsageModel.ingestNotice { throw CLIError.runFailed(summary: "no access", detail: "raw") }
        XCTAssertEqual(s, "The newest usage may be missing. no access")
    }

    // The CLI ingests the sources it can read and exits non-zero for the one it
    // cannot. The figures must still be shown, with the reason beside them, and
    // the reason must go once an ingest succeeds.
    func testAFailedIngestDoesNotHideTheFigures() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let fail = dir.appendingPathComponent("fail"), cli = dir.appendingPathComponent("cli")
        try Data().write(to: fail)
        try """
        #!/bin/sh
        if [ "$1" = ingest ]; then
          [ -e '\(fail.path)' ] && { echo 'error: open /x: permission denied' >&2; exit 1; }
          exit 0
        fi
        [ "$1" = report ] || exit 1
        echo '{"first_day":"","last_day":"","active_days":1,"records":1,"output_tokens":1,"total_usd":1.25,"daily_avg_usd":1.25,"peak_day":"","peak_usd":1.25,"projection_30d_usd":1,"prompt_tokens":1,"thoughts_tokens":0,"cached_tokens":0,"total_tokens":2}'
        """.write(to: cli, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: cli.path)
        setenv("GEM_USAGE_LENS_BIN", cli.path, 1)
        defer { unsetenv("GEM_USAGE_LENS_BIN") }

        let model = UsageModel()
        func refresh() {
            let before = model.lastUpdated
            model.refreshToday()
            let done = XCTNSPredicateExpectation(
                predicate: NSPredicate { _, _ in model.lastUpdated != before || model.lastError != nil }, object: nil)
            wait(for: [done], timeout: 20)
        }
        refresh()
        XCTAssertEqual(model.todayPrice, "$1.25")
        XCTAssertNil(model.lastError)
        XCTAssertTrue(model.notice?.contains("permission denied") ?? false, model.notice ?? "no notice")

        try FileManager.default.removeItem(at: fail)
        refresh()
        XCTAssertEqual(model.todayPrice, "$1.25")
        XCTAssertNil(model.notice)
    }
}
