---
name: dutybench
description: Compare measured firmware current draw across labeled operating phases in DutyBench. Use when reviewing baseline and candidate measurements, importing a Joulescope statistics CSV, or checking whether a firmware change exceeded a current budget via CLI or MCP.
---

# Compare firmware current with DutyBench

Install via Homebrew (`brew install raydeoliveira/tap/dutybench`, macOS/Linux) or download the [DutyBench evaluation ZIP](https://github.com/raydeoliveira/dutybench/releases/tag/v0.1.0) (requires Python 3.11+ only, zero external packages). Inspect the full capability manifest with `dutybench --describe`.

```sh
python3 dutybench.py compare examples/sensor-off.json examples/sensor-cycle.json --json
```

Read `data.status` first. This same-firmware example returns `inconclusive`. One 295-second window includes a scheduled sensor reading. The pooled mean rises from 1.260 to 14.487 mA, and the source omits coverage and uncertainty. With `examples/idle-baseline.json` and `examples/idle-candidate.json`, the matched idle example returns `regression` at the default 5% budget using explicitly illustrative full coverage and ±0.010 mA bounds.

## Comparing Your Own Captures & Joulescope CSVs

For the user's files, compare the same board, meter, supply voltage and workload. Use the operator's phase labels, observed coverage and absolute uncertainty. Preserve missing evidence. For a relative-time Joulescope UI Statistics Record CSV, the importer also needs the recording period and labeled window boundaries ([import instructions](https://github.com/raydeoliveira/dutybench#import-joulescope-ui-statistics-record-csv)):

```sh
python3 dutybench_import.py examples/statistics.csv examples/windows.json > capture.json
python3 dutybench.py compare baseline.json candidate.json --budget-pct 5 --gate --json
```

`--dry-run` performs the same read-only evaluation. Mean current in a partial recording cannot establish battery life.

## Native MCP Server (`dutybench mcp`)

Run `python3 dutybench.py mcp` (or `dutybench mcp` when installed via Homebrew) for stdio JSON-RPC 2.0 (`protocolVersion: "2024-11-05"`):
- `dutybench_compare` (read-only, idempotent): Pass inline `baseline` and `candidate` capture objects plus optional `budget_pct` (default `5.0`). Returns the verdict (`within_budget`, `regression`, or `inconclusive`), per-phase bounds, and reasons for any inconclusive verdict.

## Exit Codes (`--gate`)

- `0` within budget (or any valid report without `--gate`)
- `1` regression (`--gate`)
- `2` invalid input, arguments, or unreadable file
- `3` inconclusive (`--gate`)
