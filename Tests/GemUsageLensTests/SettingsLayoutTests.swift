import AppKit
import SwiftUI
import XCTest
@testable import GemUsageLens

/// The settings window is sized to its form; the form must not scroll. In a
/// window whose content runs under the title bar — as a SwiftUI Window's does —
/// AppKit insets the form's scroll view by a quarter point more than SwiftUI
/// sizes the window for, and the vertical scroller appeared whenever the
/// system shows scroll bars always.
final class SettingsLayoutTests: XCTestCase {
    func testTheFormHasNoVerticalScroller() {
        let keys = [SettingsKey.budgetEnabled, SettingsKey.budgetCost]
        let saved = keys.map { UserDefaults.standard.object(forKey: $0) }
        UserDefaults.standard.set(true, forKey: SettingsKey.budgetEnabled)
        UserDefaults.standard.set(31.25, forKey: SettingsKey.budgetCost)
        defer {
            for (k, v) in zip(keys, saved) {
                if let v { UserDefaults.standard.set(v, forKey: k) } else { UserDefaults.standard.removeObject(forKey: k) }
            }
        }

        for withPace in [false, true] {
            let model = UsageModel()
            let start = Date(timeIntervalSince1970: 1_780_000_000)
            let pace = withPace ? BudgetForecast(projected: 78.24, percent: 250, exhaustionAt: nil, reliable: true, state: .critical) : nil
            model.budget = BudgetStatus(
                windowStart: start, windowEnd: start.addingTimeInterval(30 * 86_400),
                nextReset: start.addingTimeInterval(30 * 86_400), elapsedFraction: 0.9,
                cost: BudgetBasis(limit: 31.25, used: 77.72, remaining: 0, percent: 249, state: .critical, forecast: pace),
                tokens: BudgetBasis(limit: 0, used: 0, remaining: 0, percent: 0, state: .unset, forecast: nil),
                partialRecords: 0)

            let host = NSHostingView(rootView: SettingsView().environmentObject(model))
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 400),
                                  styleMask: [.titled, .closable, .fullSizeContentView],
                                  backing: .buffered, defer: false)
            window.contentView = host
            for _ in 0..<3 {
                host.layoutSubtreeIfNeeded()
                window.setContentSize(host.fittingSize)
            }
            host.layoutSubtreeIfNeeded()

            let scrollViews = Self.scrollViews(in: host)
            XCTAssertFalse(scrollViews.isEmpty, "the grouped form is expected to sit in a scroll view")
            // Whether a scroller is drawn depends on the system's scroll-bar
            // setting; whether the form has one does not.
            for s in scrollViews {
                XCTAssertFalse(s.hasVerticalScroller, "pace=\(withPace): the form the window is sized to must not scroll")
            }
        }
    }

    private static func scrollViews(in view: NSView) -> [NSScrollView] {
        ((view as? NSScrollView).map { [$0] } ?? []) + view.subviews.flatMap(scrollViews(in:))
    }
}
