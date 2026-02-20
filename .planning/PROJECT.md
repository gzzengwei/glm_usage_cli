# GLM Usage CLI Enhancement

## What This Is

A Ruby command-line tool for querying GLM Coding Plan usage statistics from Z.ai and ZHIPU platforms. Currently outputs raw JSON with separate arrays. This enhancement restructures output to be more readable and adds table formatting options.

## Core Value

Usage data should be easy to read and consume - whether you're a human scanning it in a terminal or a script parsing JSON.

## Requirements

### Validated

- ✓ Query model usage statistics — existing
- ✓ Query tool (MCP) usage statistics — existing
- ✓ Query quota limits — existing
- ✓ Support multiple platforms (Z.ai, ZHIPU production, ZHIPU development) — existing
- ✓ Pretty JSON output formatting — existing
- ✓ Custom time range queries — existing
- ✓ Zero external dependencies (Ruby stdlib only) — existing

### Active

- [ ] Restructure JSON output to array of objects format for all 3 commands
- [ ] Add `--format table` option for Markdown table output
- [ ] Include all hours in output (display nulls as 0 or empty)
- [ ] Include totals/summary row in all output formats

### Out of Scope

- CSV format — can be added later if needed
- Real-time streaming — batch queries only
- Authentication changes — uses existing API key setup

## Context

This is an existing CLI tool used to monitor GLM Coding Plan usage. The current JSON output format has separate parallel arrays (`x_time`, `modelCallCount`, `tokensUsage`) which is harder to consume. Users want:
1. JSON where each time slot is a single object
2. A readable table format option for terminal output

Example current vs desired JSON structure:
```json
// Current (separate arrays)
{"x_time": ["2026-02-12 06:00", "2026-02-12 07:00"], "modelCallCount": [5, null], "tokensUsage": [62414, null]}

// Desired (array of objects)
[{"time": "2026-02-12 06:00", "calls": 5, "tokens": 62414}, {"time": "2026-02-12 07:00", "calls": 0, "tokens": 0}]
```

## Constraints

- **Tech Stack**: Ruby 2.6+, stdlib only — no external gems
- **Compatibility**: Existing API and CLI flags must continue to work
- **Platform Support**: Must work across Z.ai, ZHIPU prod, ZHIPU dev

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| `--format table` flag | Explicit and extensible (can add `--format csv` later) | — Pending |
| Array of objects JSON | More idiomatic for consumers, easier to map/filter | — Pending |
| Markdown tables | Works well in terminals, copy-pasteable to docs | — Pending |
| Display nulls as 0 | Cleaner than "null" strings, still accurate | — Pending |

---
*Last updated: 2026-02-21 after initialization*
