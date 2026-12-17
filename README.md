# gem-usage-lens-gui

A macOS menu-bar app that shows today's [gem-agent](https://github.com/nlink-jp/gem-agent)
and [nagent](https://github.com/nlink-jp/nagent) (Vertex AI Gemini) usage cost, expands into charts, and watches a monthly
budget.

It is a thin front-end over the
[gem-usage-lens](https://github.com/nlink-jp/gem-usage-lens) CLI, which ships
inside the app: the CLI parses the transcripts, prices the tokens and does the
budget arithmetic; the app renders. The counterpart of
[claude-usage-lens-gui](https://github.com/nlink-jp/claude-usage-lens-gui).

> Costs are a Vertex AI **list-price equivalent** (notional), computed from
> the runtimes' own token counts — not your bill.

> macOS releases are **Developer ID signed and Apple-notarized** (stapled).
> They launch without Gatekeeper prompts and work offline.

## Install

Homebrew (macOS 14+, Apple silicon):

```bash
brew install --cask nlink-jp/tap/gem-usage-lens-gui
```

Or download `GemUsageLens.app` from the
[Releases](https://github.com/nlink-jp/gem-usage-lens-gui/releases) page and
drop it into Applications.

Requirements: gem-agent transcripts under `~/.local/state/gem-agent/sessions`,
nagent transcripts under `~/.local/state/nagent/sessions`, or both. No
credentials, no network. If a runtime runs with `GEMAGENT_STATE_DIR` or
`NAGENT_STATE_DIR` set, the app (launched from Finder, without your shell's
environment) will not see it — point the CLI at the directory with
`[sources] sessions_root` / `nagent_sessions_root` in
`~/.config/gem-usage-lens/config.toml` instead.

## What you see

**Menu bar** — today's cost (`$1.47`), today's billed tokens, both, this
calendar month's cost so far (**Month**), or what is left of the monthly
budget (**Left**, `$98 · 98%`). The label turns orange / red as the
budget crosses its warning / critical thresholds, and carries `⚠︎` while the
store holds calls priced at $0 (see below).

**Popover** (click the item) — today's cost with prompt (and how much of it
was cached), output, thoughts and billed tokens; this calendar month so far (shown
whether or not a budget is set); the last 30 days; the
monthly budget bar with used / left in amount and percent, the reset date and
a pace line ("On pace for $23.81 (24%) by the reset"); the running version;
buttons for Analysis, Settings, Refresh, Quit. When some transcripts cannot be
read, the figures stay on screen and a line says that the newest usage may be
missing, and why.

**Analysis window** — cost or tokens for the last 7 / 30 / 90 days or for
**This month** (since the 1st), drawn day by day or as the **Cumulative**
running total, optionally stacked by model. For This month, the cumulative
chart also draws the monthly budget as a line when the budget is measured in
what the chart plots. Plus cost by model, by call source (main /
risk / compaction / web search …) and by project.

**Settings window** — **Launch at login** (a macOS login item; approve it in System Settings › General › Login Items if asked), then the monthly budget: on/off, notifications, measure by
cost or tokens, the limit, warning / critical percents, and the current state.
The month resets on the 1st at 00:00 local time; there is nothing to
calibrate, since Vertex AI has no rolling quota.

### Unpriced calls

If gem-agent starts using a model the bundled CLI's rate table doesn't know,
those calls are stored at $0 and every figure understates. The popover then
shows an orange badge naming the count and model, with a **Reprice** button:
after updating the app (or pricing the model in the CLI's `config.toml`),
Reprice recomputes the stored history in place.

### Calls outside the Vertex cost

nagent can run a use on an OpenAI-compatible server, usually a local LLM. Only
Vertex calls are priced, so those calls are not in any figure here; the popover
says how many there were in the last 30 days ("21 calls on openai not in the
Vertex cost"). It also says how many Vertex calls were priced as global because
the transcript did not record their region ("13 calls priced as global —
region not recorded"); a regional endpoint bills 1.1× that.

### Older transcripts

Transcripts written by gem-agent before v0.55 (ADR-0057, 2026-08-30) recorded only the
main loop, not risk or compaction calls. Figures that include them are a
lower bound, and the popover says so.

## Data and privacy

Everything is local. The app runs the bundled CLI, which reads
`~/.local/state/gem-agent/sessions/**/*.jsonl` and
`~/.local/state/nagent/sessions/**/*.jsonl` and writes
`~/Library/Application Support/gem-usage-lens/usage.db`. Budget settings are
stored in the app's UserDefaults. Nothing is sent anywhere.

## Build

```bash
make build-app    # signed .app with the CLI bundled (CLI_BIN=../gem-usage-lens/dist/gem-usage-lens)
make package      # notarize + staple + zip
make test
```

The CLI must be built first (`make build` in gem-usage-lens); for a release,
build it at its tag with an explicit `VERSION=vX.Y.Z` so the bundled
`--version` is clean.

## Documents

- [Getting started](docs/en/getting-started.md) · [日本語](docs/ja/getting-started.ja.md)
- CLI (data backend, JSON contract, pricing): https://github.com/nlink-jp/gem-usage-lens

## License

MIT
