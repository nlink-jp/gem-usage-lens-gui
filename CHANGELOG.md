# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [0.3.6] - 2026-12-22

### Fixed

- At 90 days, the dates under the day-by-day chart were cut to the width of one
  bar.
- The analysis window could be opened, and by default was, too narrow for its
  period picker, which then sat behind the toolbar's » menu. The window is now
  at least 720 points wide (was 620).

## [0.3.5] - 2026-12-19

### Changed

- **Bundles gem-usage-lens v0.4.1** (was v0.4.0). Gemini Helium
  (`gemini-helium`) is priced at $1.50 / $7.50 per 1M tokens, and what Google
  Search grounding fed back to a `web_search` call is no longer billed. Calls
  to Helium stored before this update cost $0 until `gem-usage-lens reprice` is
  run once. See the CLI's CHANGELOG.

## [0.3.4] - 2026-12-17

### Changed

- **Bundles gem-usage-lens v0.4.0** (was v0.3.2). A refresh no longer fails with
  `database is locked` while another process reads the store, and a sessions
  root that is a symlink is now read. Where the clocks skip midnight (Chile,
  Cuba, Egypt), a day — and a budget month that starts on one — no longer begins
  an hour early. See the CLI's CHANGELOG.
- **A sessions root that cannot be read is now said.** Until now it was taken for
  an empty one. The figures stay on screen, and the popover and the analysis
  window say that the newest usage may be missing, and why.
- A `config.toml` that may not be read is now an error; the built-in prices and
  the default roots were used without a word.

### Fixed

- **A refresh could hang for good** when the CLI wrote a lot to its error output.
  The app now reads that output while the CLI runs.

## [0.3.3] - 2026-12-03

### Fixed

- **Bundles gem-usage-lens v0.3.2**: calls from nagent's evaluator at intake
  (source `intake`) and its measuring tool now count under their project in
  **Top projects**. Their transcripts have no header naming a project, so they
  were stored without one; the CLI now reads the project from the `.project`
  marker beside the transcript (or above the project's `worker/`), and the
  app's next refresh names the rows an earlier version stored without a
  project. Totals, the budget and the other breakdowns are unchanged. See the
  CLI's CHANGELOG.

## [0.3.2] - 2026-12-01

### Changed

- **Bundles gem-usage-lens v0.3.1**, which prices Gemini 4 Carbon and Gemini 4
  Argon at $4 / $20 per 1M tokens from 2026-12-01 (midnight US Pacific Time,
  17:00 in Japan), up from the promotional $2 / $10 that ran through
  2026-11-30. Calls before that instant keep the promotional price. Calls
  made after it but ingested by an earlier version of this app were stored at
  $2 / $10 and carry no badge, since they are priced; run
  `gem-usage-lens reprice` once from the v0.3.1 CLI (Homebrew) after updating
  the app to correct them. See the CLI's CHANGELOG.

## [0.3.1] - 2026-11-30

### Fixed

- The Monthly Budget window no longer shows a scroll bar when the system
  shows scroll bars always (or a mouse is attached). The window is sized to
  its form, but the form's scroll view was inset a quarter point more than
  the window allowed for, so it could scroll by that much; the form no longer
  scrolls.
- The settings note and two error messages named gem-agent alone; they now
  name nagent too.

## [0.3.0] - 2026-11-30

### Added

- **nagent's usage is counted**: bundles gem-usage-lens v0.3.0, which reads
  nagent's transcripts beside gem-agent's (`~/.local/state/nagent/sessions`,
  or `[sources] nagent_sessions_root` in the CLI's config) into the same
  figures and budget.
- The popover says, under **Last 30 days**, how many calls ran on a backend
  other than Vertex (a local LLM, usually) and are not in the Vertex cost, and
  how many Vertex calls were priced as global because their region was not
  recorded. Each line appears only when its count is not zero.

### Changed

- Every figure now covers Vertex calls only. For gem-agent's usage nothing
  changes; a nagent session that ran on a local model shows its Vertex calls
  alone, and the popover names the rest.

## [0.2.3] - 2026-11-19

### Changed

- **Bundles gem-usage-lens v0.2.5**, which prices Gemini 4 Neon
  (`gemini-4-neon`, $3.00 / $15.00 per 1M tokens, cached input $0.15).
  Neon calls recorded before this update show as unpriced; press
  **Reprice** on the badge once to price them. As for Hydrogen, the pricing
  page schedules a cache-write price for Neon from 2027-01-12 that the
  figures do not include; see the CLI's CHANGELOG.

## [0.2.2] - 2026-11-13

### Changed

- **Bundles gem-usage-lens v0.2.4**, which prices Gemini 4 Hydrogen
  (`gemini-4-hydrogen`, $1.50 / $7.50 per 1M tokens, cached input $0.075).
  Hydrogen calls recorded before this update show as unpriced; press
  **Reprice** on the badge once to price them. See the CLI's CHANGELOG, which
  also notes two charges the figures do not include: a cache-write price the
  pricing page schedules for Hydrogen from 2027-01-12, and Gemini 4
  completions over 32K tokens that end in a timeout.

## [0.2.1] - 2026-11-13

### Fixed

- **Analysis window: breakdown labels printed over the bars.** In the By
  model / By call source / Top projects boxes the names were drawn inside the
  plot, on top of the bars and the amounts, at every window size. Each
  breakdown is now a list — name and cost on one line, the bar behind them —
  that reads at the minimum window size too; a long name is shortened in the
  middle and shown in full on hover.
- **Analysis window: the day axis labelled every day.** The thinning meant to
  keep about a dozen labels had no effect, so 30 and 90 days were a smear of
  overlapping dates. The labels are thinned again, and the last day's label
  no longer lands on top of its neighbour.
- Token counts of a billion or more are shown in billions ("25.68B") instead
  of as thousands of millions ("25678.8M").
- The three breakdown boxes stay side by side at every width instead of
  restacking below 700 points, where they no longer fit the window's height.

## [0.2.0] - 2026-11-13

### Added

- **This month's consumption in the popover.** Vertex AI bills per calendar
  month, but the month's running total was shown only as part of the budget
  monitor. A **This month** row now shows the cost and billed tokens since
  the 1st whether or not a budget is set. When the budget watches cost, its
  own section already prints the figure and the row is left out; when it
  watches tokens, the row reads **Cost this month** and shows the cost only.
- **A Month mode for the menu bar**: this calendar month's cost so far,
  beside the modes that show today.
- **This month and a cumulative series in the analysis window.** The period
  picker gains **This month** (since the 1st), and the day-by-day chart can
  be switched from **Daily** to **Cumulative** — the running total, also
  stackable by model. For This month, the monthly budget is drawn across the
  cumulative chart as a line when it is measured in what the chart plots.

### Changed

- The token chart's heading is now "Daily billed tokens" / "Cumulative billed
  tokens"; what counts as billed (prompt + output + thoughts) moved to the
  heading's tooltip, so the heading stays on one line beside the new switch.
- The menu-bar mode that shows the budget remaining is now labelled **Left**
  (was **Monthly**), to tell it apart from **Month**. A stored choice keeps
  its meaning.

## [0.1.9] - 2026-11-11

### Changed

- **Bundles gem-usage-lens v0.2.3**, which prices Gemini 4 Carbon
  (`gemini-4-carbon`, $2 / $10 per 1M tokens, promotional through 2026-11-30)
  and corrects Gemini 4 Argon's cached input, which was priced at twice the
  pricing page's figure ($0.20 instead of $0.10 per 1M tokens). Carbon calls
  recorded before this update show as unpriced; press **Reprice** on the badge
  once to price them. The Argon correction raises no badge — the calls were
  priced, only too high — so run `gem-usage-lens reprice` once to apply it to
  the history already stored; new calls are priced correctly either way. See
  the CLI's CHANGELOG.

## [0.1.8] - 2026-11-04

### Changed

- **Bundles gem-usage-lens v0.2.2.** Its config file is now read by
  nlink-jp/toml instead of the third-party `BurntSushi/toml`; it reads as
  before, unknown keys still refused with the CLI's own message. See the CLI's
  CHANGELOG.

## [0.1.7] - 2026-10-14

### Changed

- **Bundles gem-usage-lens v0.2.1**, which prices Gemini 4 Argon
  (`gemini-4-argon`, $2 / $10 per 1M tokens, promotional through 2026-11-30)
  and prices a model id written with Google's publisher qualification
  (`google/gemini-4-argon`) as the model it names. Argon calls recorded
  before this update show as unpriced; press **Reprice** on the badge once to
  price them. The app ingests and reprices with its bundled CLI, so the older
  app would keep recording them at $0.

## [0.1.6] - 2026-09-29

### Changed

- **Bundles gem-usage-lens v0.2.0**, which prices each call at the rate in
  force when it was made. Nothing changes on screen today: no stored cost moves.
  It is the groundwork for the Gemini 3.8 / 3.7 / 3.6 Flash price change Google
  lists for 2027-01-01, which reaches this app only through a later release
  bundling the CLI that adds it — the app ingests and reprices with its bundled
  CLI.

### Fixed

- The release zip no longer carries AppleDouble (`._*`) entries: the app is
  zipped with `ditto --norsrc --noextattr`, so its signature survives unpacking
  with `unzip`. `make verify-release` refuses a zip that carries them.
- **`make verify-release` now pins the bundled CLI to one version.** It already
  refused a missing CLI and a development build, but accepted any clean tag, so an
  app built against an older CLI release passed. `CLI_VERSION` now states the CLI
  this release ships, and the bundled binary must report exactly that tag. `CLI_BIN`
  also finds the CLI's release binary (`dist/<cli>-darwin-arm64`, which is what its
  `make package` leaves) before the development one.

## [0.1.5] - 2026-09-05

Bundles gem-usage-lens v0.1.4, which follows gem-agent ADR-0071 (v0.66.0:
session ids are UUIDs and `/clear` opens a new transcript). The CLI's
parsing needed no change; its `sessions` listing is now chronological with
STARTED / LAST columns, and every `report --json` row carries
`first_record` / `last_record`. The app reads neither the session listing
nor the new keys (unknown keys are ignored on decode), so there is no
app-side change.

## [0.1.4] - 2026-09-03

Bundles gem-usage-lens v0.1.3: `gemini-3.8-flash` (released 2026-09-02) is
priced in the built-in rate table at the same introductory rate as 3.7 / 3.6
Flash, and Grounding with Google Search is charged at the Gemini 3 rate of
$14 per 1,000 Grounding Queries instead of the Gemini 2.x $35. Use
**Reprice** in the popover after updating to apply the new grounding rate to
stored history. No app-side change.

## [0.1.3] - 2026-09-03

Bundles gem-usage-lens v0.1.2: the `tool_prompt` bucket is derived only when
the key is absent from a transcript (written before gem-agent v0.62.0 /
ADR-0066); an explicit value, zero included, is taken as written, so a record
that says zero and does not balance is reported as a checksum mismatch
instead of being re-labelled as derived. The `riskbook_learn` source joins
the known sources. No app-side change.

## [0.1.2] - 2026-09-03

### Added

- **Launch at login** toggle in Settings (General). SMAppService is the source
  of truth: the switch mirrors its status, a change is read back and any
  disagreement (approval pending, not registered, bare binary) is written
  next to the switch with a button to System Settings › Login Items.

## [0.1.1] - 2026-09-03

Bundles gem-usage-lens v0.1.1 (tool-result tokens no longer fail the accounting checksum).

### Added

- The popover's token grid shows a "Tool results" row when built-in tool
  results (search grounding, URL context) were fed back as input
  (`tool_prompt_tokens`, optional in the contract).

## [0.1.0] - 2026-09-03

Initial release — the gem-agent counterpart of claude-usage-lens-gui, bundling
gem-usage-lens v0.1.0.

### Added

- Menu-bar label: today's cost, today's billed tokens, both, or the monthly
  budget remaining with its percent; tinted orange / red by the budget state;
  `⚠︎` while the store holds unpriced calls.
- Popover: today's prompt (with the cached share) / output / thoughts / billed
  tokens, last 30 days, the monthly budget bar with used / left in amount and
  percent, the reset date, a pace forecast line, the running version, and an
  unpriced badge with a Reprice button.
- Analysis window: daily cost or tokens (7 / 30 / 90 days, optionally stacked
  by model), by model, by call source, top projects.
- Settings window: monthly budget on/off, notifications, basis (cost or
  billed tokens), limit, warning / critical thresholds, current state. The
  arithmetic is the CLI's `budget --json`; the app passes settings as flags.
- Notes for calls from pre-ADR-0057 transcripts (lower bound) wherever they
  affect a figure.
- Single-instance guard, App Nap opt-out, `.common`-mode refresh timer,
  foreground notification banners, signed + notarized `.app` with the CLI
  bundled.
