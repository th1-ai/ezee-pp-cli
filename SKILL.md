---
name: pp-ezee
description: "Printing Press CLI for Ezee. eZee Technosys / Yanolja Cloud Solution PMS Connectivity API — minimal hand-authored OpenAPI spec covering the most"
author: "DigiGrowthAgency"
license: "Apache-2.0"
argument-hint: "<command> [args] | install cli|mcp"
allowed-tools: "Read Bash"
metadata:
  openclaw:
    requires:
      bins:
        - ezee-pp-cli
---

# Ezee — Printing Press CLI

## Prerequisites: Install the CLI

This skill drives the `ezee-pp-cli` binary. **You must verify the CLI is installed before invoking any command from this skill.** If it is missing, install it first:

1. Install via the Printing Press installer. It defaults binaries to `$HOME/.local/bin` on macOS/Linux and `%LOCALAPPDATA%\Programs\PrintingPress\bin` on Windows:
   ```bash
   npx -y @mvanhorn/printing-press-library install ezee --cli-only
   ```
2. Verify: `ezee-pp-cli --version`
3. Ensure the reported install directory is on `$PATH` for the agent/runtime that will invoke this skill.

If the `npx` install fails before this CLI has a public-library category, install Node or use the category-specific Go fallback after publish.

If `--version` reports "command not found" after install, the runtime cannot see the binary directory on `$PATH`. Do not proceed with skill commands until verification succeeds.

eZee Technosys / Yanolja Cloud Solution PMS Connectivity API — minimal hand-authored OpenAPI spec covering the most commonly used endpoints across eZee Absolute (PMS), eZee Centrix (channel manager), and eZee Reservation (booking engine).

**Auth quirk:** The real eZee API uses request-BODY parameters `HotelCode` (integer) and `AuthCode` (string) rather than standard header bearer/API-key auth. The generated CLI exposes these as `EZEE_HOTEL_CODE` and `EZEE_AUTH_CODE` environment variables; the printed client constructs the body payload at request time.

Mandatory header `User-Agent: openAPI-<vendor/property>` is also required by the upstream API.

Full docs (publicly readable but partner-gated for credentials): https://api.ezeetechnosys.com/

## Command Reference

**booking** — Manage booking

- `ezee-pp-cli booking` — eZee Reservation booking-engine listing endpoint

**index-php** — Manage index php

- `ezee-pp-cli index-php kiosk-connectivity` — eZee Kiosk connectivity endpoint
- `ezee-pp-cli index-php pos-to-pms` — POS-to-PMS posting endpoint

**pmsinterface** — Manage pmsinterface

- `ezee-pp-cli pmsinterface pms-data-fetch` — Read-side counterpart to pms_connectivity.php. Used for bookings, inventory, rates, and hotel info retrieval.
- `ezee-pp-cli pmsinterface pms-request` — eZee's PMS Connectivity uses a single POST endpoint with a `RequestType` body field that dispatches to all PMS


### Finding the right command

When you know what you want to do but not which command does it, ask the CLI directly:

```bash
ezee-pp-cli which "<capability in your own words>"
```

`which` resolves a natural-language capability query to the best matching command from this CLI's curated feature index. Exit code `0` means at least one match; exit code `2` means no confident match — fall back to `--help` or use a narrower query.

## Auth Setup
Run `ezee-pp-cli auth setup` to print the URL and steps for getting a key (add `--launch` to open the URL). Then set:

```bash
export EZEE_HOTEL_CODE="<your-key>"
```

Or persist it in `~/.config/ezee-yanolja-cloud-pp-cli/config.toml`.

Run `ezee-pp-cli doctor` to verify setup.

## Agent Mode

Add `--agent` to any command. Expands to: `--json --compact --no-input --no-color --yes`.

- **Pipeable** — JSON on stdout, errors on stderr
- **Filterable** — `--select` keeps a subset of fields. Dotted paths descend into nested structures; arrays traverse element-wise. Critical for keeping context small on verbose APIs:

  ```bash
  ezee-pp-cli booking --agent --select id,name,status
  ```
- **Previewable** — `--dry-run` shows the request without sending
- **Non-interactive** — never prompts, every input is a flag
- **Explicit retries** — use `--idempotent` only when an already-existing create should count as success

## Agent Feedback

When you (or the agent) notice something off about this CLI, record it:

```
ezee-pp-cli feedback "the --since flag is inclusive but docs say exclusive"
ezee-pp-cli feedback --stdin < notes.txt
ezee-pp-cli feedback list --json --limit 10
```

Entries are stored locally at `~/.local/share/ezee-pp-cli/feedback.jsonl`. They are never POSTed unless `EZEE_FEEDBACK_ENDPOINT` is set AND either `--send` is passed or `EZEE_FEEDBACK_AUTO_SEND=true`. Default behavior is local-only.

Write what *surprised* you, not a bug report. Short, specific, one line: that is the part that compounds.

## Output Delivery

Every command accepts `--deliver <sink>`. The output goes to the named sink in addition to (or instead of) stdout, so agents can route command results without hand-piping. Three sinks are supported:

| Sink | Effect |
|------|--------|
| `stdout` | Default; write to stdout only |
| `file:<path>` | Atomically write output to `<path>` (tmp + rename) |
| `webhook:<url>` | POST the output body to the URL (`application/json` or `application/x-ndjson` when `--compact`) |

Unknown schemes are refused with a structured error naming the supported set. Webhook failures return non-zero and log the URL + HTTP status on stderr.

## Named Profiles

A profile is a saved set of flag values, reused across invocations. Use it when a scheduled agent calls the same command every run with the same configuration - HeyGen's "Beacon" pattern.

```
ezee-pp-cli profile save briefing --json
ezee-pp-cli --profile briefing booking
ezee-pp-cli profile list --json
ezee-pp-cli profile show briefing
ezee-pp-cli profile delete briefing --yes
```

Explicit flags always win over profile values; profile values win over defaults. `agent-context` lists all available profiles under `available_profiles` so introspecting agents discover them at runtime.

## Exit Codes

| Code | Meaning |
|------|---------|
| 0 | Success |
| 2 | Usage error (wrong arguments) |
| 3 | Resource not found |
| 4 | Authentication required |
| 5 | API error (upstream issue) |
| 7 | Rate limited (wait and retry) |
| 10 | Config error |

## Argument Parsing

Parse `$ARGUMENTS`:

1. **Empty, `help`, or `--help`** → show `ezee-pp-cli --help` output
2. **Starts with `install`** → ends with `mcp` → MCP installation; otherwise → see Prerequisites above
3. **Anything else** → Direct Use (execute as CLI command with `--agent`)

## MCP Server Installation

Install the MCP binary from this CLI's published public-library entry or pre-built release, then register it:

```bash
claude mcp add ezee-pp-mcp -- ezee-pp-mcp
```

Verify: `claude mcp list`

## Direct Use

1. Check if installed: `which ezee-pp-cli`
   If not found, offer to install (see Prerequisites at the top of this skill).
2. Match the user query to the best command from the Unique Capabilities and Command Reference above.
3. Execute with the `--agent` flag:
   ```bash
   ezee-pp-cli <command> [subcommand] [args] --agent
   ```
4. If ambiguous, drill into subcommand help: `ezee-pp-cli <command> --help`.
