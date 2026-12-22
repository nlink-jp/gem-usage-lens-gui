# AGENTS.md — gem-usage-lens-gui

## What this is

A macOS menu-bar app (SwiftUI, `MenuBarExtra`, `LSUIElement`) that shows
today's gem-agent and nagent (Vertex AI Gemini) usage cost, expands into charts, and
monitors a calendar-month budget. A thin front-end over the `gem-usage-lens`
CLI — the CLI owns parsing / pricing / aggregation / budget arithmetic; this
app only invokes it (`--json`) and renders. macOS 14+. Forked from
`claude-usage-lens-gui`; the differences are the JSON contract, the monthly
(not weekly, not calibrated) budget, and the token vocabulary.

## Build & test

```sh
make run        # swift run (debug)
make build      # swift build -c release
make build-app  # signed .app (embeds the CLI from $CLI_BIN into Resources)
make package    # build-app + notarize + staple + zip
make verify-release  # gate: .notarized marker + stapler validate + bundled CLI version
make test       # swift test
```

## Structure

```
Sources/GemUsageLens/
  Entry.swift        @main; single-instance guard, then GemUsageLensApp.main()
  SingleInstance.swift singleInstanceDecision() — pure startup duplicate guard
  App.swift          MenuBarExtra live label (tinted by budget state) + Window("analysis") + Window("settings")
  UsageModel.swift   ObservableObject; timer → ingest + summaries + budget; loadAnalysis(); notifications
  CLIRunner.swift    locate + run the CLI, decode JSON (CLIJSON.decoder for RFC 3339 dates)
  Models.swift       Codable Row / Summary / BudgetStatus (match the CLI's --json)
  MenuBarMode.swift  price / tokens / both / month (spent so far) / monthly (budget left, labelled "Left")
  Settings.swift     UserDefaults keys + BudgetSettings snapshot → CLI `budget` flags
  LoginItem.swift    SMAppService wrapper for launch-at-login (pure state mapping)
  AppVersion.swift   the build's version for display (pure fallback rule)
  PopoverView.swift  today + this month + last 30 + unpriced badge + monthly bar + pace
  AnalysisView.swift Swift Charts: daily or cumulative (each optionally stacked by model); plain-SwiftUI lists: by model / by source / top projects
  SettingsView.swift monthly-budget Form
Info.plist           LSUIElement, LSMultipleInstancesProhibited
scripts/             codesign-darwin-app.sh, notarize-darwin-app.sh, make-icns.sh, brew helpers
assets/              AppIcon-1024.png (→ AppIcon.icns at build)
```

## Gotchas / conventions

- **The release build pins the linked SDK.** macOS decides which generation of
  window chrome to draw from `LC_BUILD_VERSION`'s sdk field, and the Xcode 27 /
  Swift 6.4 `swift build` stamps it with the deployment target, not the SDK it
  compiled against — an app shipped that way draws with the previous design
  (square window corners). `make build` passes `-platform_version macos
  $(MACOS_MIN) $(MACOS_SDK)` (the minimum read from Package.swift, so it is
  stated once), and `make verify-release` fails if the built bundle's sdk is not
  the current one. Signing, notarization and every test pass either way, so the
  gate is the only thing that can catch it.
- **CLI is the data source, including the budget.** `BudgetSettings.cliArguments`
  turns the UserDefaults into `budget --limit-usd/--limit-tokens/--warn/--critical
  --tz local --json`; `BudgetStatus` decodes the answer. Nothing here computes a
  window, a percent or a forecast — only `percentPair` (display rounding, same
  rule as the CLI) and label text. If the CLI's `budget --json` changes, change
  `Models.swift` in lockstep (`DecodeTests` pins the shape).
- **Only the chosen basis carries a limit**; the other is passed as 0 so the
  CLI answers `state: "unset"` for it. `BudgetStatus.watched` picks the basis
  with a limit. Two limits at once are not a UI option.
- **Every settings change re-runs the CLI** (`refreshBudget`). It is a
  millisecond process; keeping the arithmetic in one place is worth it.
  Notifications fire only from the periodic refresh on an upward severity
  crossing, once per window (the rank resets when `window_start` changes).
- **JSON dates**: the CLI emits whole-second RFC 3339; `CLIJSON.decoder()`
  also tolerates fractional seconds. Don't use `.iso8601` directly.
- **Token vocabulary**: prompt / cached (a share of prompt, not an addition) /
  output / thoughts / billed (`total_tokens` = prompt + output + thoughts).
  Charts plot `total_tokens`. Never add cached to anything.
- **Month to date** comes from `report --since month --summary` (the CLI's
  keyword; `calendarSince` passes it through), not from `budget`, so it exists
  with the monitor off. The popover row is hidden only when the budget section
  already prints the cost (`showsMonthRow`). The analysis window's cumulative
  series is a running sum of the CLI's daily rows — presentation, like
  `percentPair`; the budget line is drawn only for the `month` period in the
  budget's own measure (`budgetLimit`).
- **Category axes are checked on screen, not assumed.** Built against the
  macOS 27 SDK, `AxisMarks(values: [String])` did not thin a category axis
  (every day was labelled) and `AxisMarks(position: .leading)` drew a
  horizontal bar chart's labels over its bars. So `dayAxis` filters inside the
  `AxisMarks { value in … }` closure against `axisDayLabels`, and the three
  breakdowns are plain SwiftUI rows (`barList`), not Charts. Its labels turn
  collision handling off: with it on, each is cut to its own day's width, which
  at 90 days is less than a line of text. Tests cannot see any of these; after
  touching a chart, put the view in a real window and capture it.
- **The toolbar sets the analysis window's minimum width.** A segmented picker
  gives every segment the width of the widest, and one that does not fit is
  dropped into the toolbar's overflow menu. Measured with four periods: gone at
  660, shown at 680; the minimum is 720. Re-measure when a period is added or
  renamed.
- **Partial records**: `partial_records` (summary, rows, budget) count calls
  from pre-ADR-0057 transcripts; `UsageModel.partialLabel` renders the
  lower-bound note in the popover, analysis header and budget section.
- **Calls outside the Vertex cost** (CLI ≥ 0.3.0, its ADR-0002): every figure
  covers Vertex calls only. The summary's `excluded` (kind → records, tokens)
  and `location_assumed_records` are optional in `Summary` so an older CLI
  still decodes; `UsageModel.last30Notes` renders them, with the partial note,
  under "Last 30 days" — one line each, only when non-zero, in a fixed order
  (`ExcludedTests`). "Not in the Vertex cost", never "free": the server may be
  a paid one.
- **Finding the CLI** (`CLIRunner.findBinary` → pure `resolveBinary`): bundled
  Resources first (signed/notarized trust anchor), then `/usr/local/bin`,
  `/opt/homebrew/bin`. `$GEM_USAGE_LENS_BIN` and the dev paths are
  `#if DEBUG`-only.
- **A failed ingest is not a failed refresh.** The CLI exits non-zero when it
  cannot read one sessions root, after storing what the others held. So `refreshToday`
  catches the ingest alone (`ingestNotice`), reads the figures anyway and
  publishes `ingestError`; `notice` (`lastError ?? ingestError`) is the line
  shown beside figures that are on screen. `RefreshTests` runs it against a
  stand-in CLI.
- **stderr is drained while stdout is read** (`CLIRunner.run(executable:_:)`,
  the same code as active-lens-gui): read one after the other, a child that
  fills the stderr pipe waits for this side, which waits for it, forever.
- **Unpriced badge**: `unpriced_records` / `unpriced_models` from the
  **last-30-days** summary drive `⚠︎` on the menu label, the orange popover
  section and the Reprice button (`RepricePhase` names every state). The
  CLI's stderr warning never reaches the app — the JSON field is the contract.
- **Live menu-bar label**: the App holds `UsageModel` as `@StateObject`; the
  refresh `Timer` is registered in `.common` run-loop mode so it keeps ticking
  while a menu / popover is tracked; App Nap is opted out via `beginActivity`.
- **Popover root is `.fixedSize(horizontal: false, vertical: true)`** so
  MenuBarExtra gives it the height it needs instead of squeezing children.
- **Settings / analysis are plain `Window`s**, opened via `openWindow(id:)` +
  `NSApp.activate` — the `Settings` scene doesn't focus reliably for an
  LSUIElement app.
- **Notifications**: permission is requested when the user turns the monitor
  (or notifications) on, not when the first alert would fire; a denial is
  logged to stderr with the System Settings hint. `ForegroundBannerDelegate`
  keeps banners visible while the app is briefly frontmost.
- **Single instance**: `LSMultipleInstancesProhibited` + `singleInstanceDecision`
  in `Entry.main` (before the model exists). To run a `dist/` build, quit the
  installed instance first.
- **Version on screen**: `make build-app` substitutes `git describe` into
  Info.plist; the popover footer prints it verbatim (`AppVersion`).
- **Signing**: `--deep` signs the bundled CLI too. No entitlements needed
  (pure SwiftUI/AppKit). `make verify-release` refuses a bundled CLI whose
  `--version` is not a clean `vX.Y.Z`.

- **Launch at login (`LoginItem.swift`)**: `SMAppService.mainApp` is the source of
  truth — no persisted flag; the toggle mirrors `LoginItem.current` on appear and
  after every change. `.notFound` (never registered) maps to `notEnabled`, never to
  a disabled control (the only way to register is the switch). Every call is read
  back (`verifyMessage`) and any disagreement is shown beside the toggle with an
  "Open Login Items" button. Registration needs a real `.app`; `swift run` says so.

## Design reference

- The CLI (JSON contract, pricing, budget): https://github.com/nlink-jp/gem-usage-lens
- Sibling app (origin of the skeleton): https://github.com/nlink-jp/claude-usage-lens-gui
