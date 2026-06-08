# Ezee CLI

eZee Technosys / Yanolja Cloud Solution PMS Connectivity API — minimal hand-authored OpenAPI spec covering the most commonly used endpoints across eZee Absolute (PMS), eZee Centrix (channel manager), and eZee Reservation (booking engine).

**Auth quirk:** The real eZee API uses request-BODY parameters `HotelCode` (integer) and `AuthCode` (string) rather than standard header bearer/API-key auth. The generated CLI exposes these as `EZEE_HOTEL_CODE` and `EZEE_AUTH_CODE` environment variables; the printed client constructs the body payload at request time.

Mandatory header `User-Agent: openAPI-<vendor/property>` is also required by the upstream API.

Full docs (publicly readable but partner-gated for credentials): https://api.ezeetechnosys.com/

Created by [@PiersThackray](https://github.com/PiersThackray) (DigiGrowthAgency).

## Install

The recommended path installs both the `ezee-pp-cli` binary and the `pp-ezee` agent skill (Claude Code, Codex, Cursor, Gemini CLI, GitHub Copilot, and other agents supported by the upstream [`skills`](https://github.com/vercel-labs/skills) CLI) in one shot:

```bash
npx -y @mvanhorn/printing-press-library install ezee
```

For CLI only (no skill):

```bash
npx -y @mvanhorn/printing-press-library install ezee --cli-only
```

For skill only — installs the skill into the same agents as the default command above, but skips the CLI binary (use this to update or reinstall just the skill):

```bash
npx -y @mvanhorn/printing-press-library install ezee --skill-only
```

To constrain the skill install to one or more specific agents (repeatable — agent names match the [`skills`](https://github.com/vercel-labs/skills) CLI):

```bash
npx -y @mvanhorn/printing-press-library install ezee --agent claude-code
npx -y @mvanhorn/printing-press-library install ezee --agent claude-code --agent codex
```

### Without Node

The generated install path is category-agnostic until this CLI is published. If `npx` is not available before publish, install Node or use the category-specific Go fallback from the public-library entry after publish.

### Pre-built binary

Download a pre-built binary for your platform from the [latest release](https://github.com/mvanhorn/printing-press-library/releases/tag/ezee-current). On macOS, clear the Gatekeeper quarantine: `xattr -d com.apple.quarantine <binary>`. On Unix, mark it executable: `chmod +x <binary>`.

<!-- pp-hermes-install-anchor -->
## Install for Hermes

Install the CLI binary first. The installer writes binaries to a per-user managed bin directory by default: `$HOME/.local/bin` on macOS/Linux and `%LOCALAPPDATA%\Programs\PrintingPress\bin` on Windows.

```bash
npx -y @mvanhorn/printing-press-library install ezee --cli-only
```

Then install the focused Hermes skill.

From the Hermes CLI:

```bash
hermes skills install mvanhorn/printing-press-library/cli-skills/pp-ezee --force
```

Inside a Hermes chat session:

```bash
/skills install mvanhorn/printing-press-library/cli-skills/pp-ezee --force
```

Restart the Hermes session or gateway if the newly installed skill is not visible immediately.

## Install for OpenClaw
Install both the CLI binary and the focused OpenClaw skill. The installer defaults binaries to a per-user bin directory (`$HOME/.local/bin` on macOS/Linux, `%LOCALAPPDATA%\Programs\PrintingPress\bin` on Windows):

```bash
npx -y @mvanhorn/printing-press-library install ezee --agent openclaw
```

Restart the OpenClaw session or gateway if the newly installed skill is not visible immediately.

## Use with Claude Desktop

This CLI ships an [MCPB](https://github.com/modelcontextprotocol/mcpb) bundle — Claude Desktop's standard format for one-click MCP extension installs (no JSON config required).

To install:

1. Download the `.mcpb` for your platform from the [latest release](https://github.com/mvanhorn/printing-press-library/releases/tag/ezee-current).
2. Double-click the `.mcpb` file. Claude Desktop opens and walks you through the install.
3. Fill in `EZEE_HOTEL_CODE` when Claude Desktop prompts you.

Requires Claude Desktop 1.0.0 or later. Pre-built bundles ship for macOS Apple Silicon (`darwin-arm64`) and Windows (`amd64`, `arm64`); for other platforms, use the manual config below.

<details>
<summary>Manual JSON config (advanced)</summary>

If you can't use the MCPB bundle (older Claude Desktop, unsupported platform), install the MCP binary and configure it manually.


Install the MCP binary from this CLI's published public-library entry or pre-built release.

Add to your Claude Desktop config (`~/Library/Application Support/Claude/claude_desktop_config.json`):

```json
{
  "mcpServers": {
    "ezee": {
      "command": "ezee-pp-mcp",
      "env": {
        "EZEE_HOTEL_CODE": "<your-key>"
      }
    }
  }
}
```

</details>

## Quick Start

### 1. Install

See [Install](#install) above.

### 2. Set Up Credentials

Get your API key from your API provider's developer portal. The key typically looks like a long alphanumeric string.

```bash
export EZEE_HOTEL_CODE="<paste-your-key>"
```

You can also persist this in your config file at `~/.config/ezee-yanolja-cloud-pp-cli/config.toml`.

### 3. Verify Setup

```bash
ezee-pp-cli doctor
```

This checks your configuration and credentials.

### 4. Try Your First Command

```bash
ezee-pp-cli booking
```

## Usage

Run `ezee-pp-cli --help` for the full command reference and flag list.

## Commands

### booking

Manage booking

- **`ezee-pp-cli booking`** - eZee Reservation booking-engine listing endpoint

### index-php

Manage index php

- **`ezee-pp-cli index-php kiosk-connectivity`** - eZee Kiosk connectivity endpoint
- **`ezee-pp-cli index-php pos-to-pms`** - POS-to-PMS posting endpoint

### pmsinterface

Manage pmsinterface

- **`ezee-pp-cli pmsinterface pms-data-fetch`** - Read-side counterpart to pms_connectivity.php. Used for bookings, inventory, rates, and hotel info retrieval.
Body uses `RequestType` + `HotelCode` + `AuthCode` + filters.
- **`ezee-pp-cli pmsinterface pms-request`** - eZee's PMS Connectivity uses a single POST endpoint with a `RequestType` body field that dispatches to all PMS operations
(Hotel Configuration, Bookings, Rate/Inventory updates). Refer to the eZee Connectivity Portal documentation for the
per-RequestType body shape. This generic command is the catch-all.


## Output Formats

```bash
# Human-readable table (default in terminal, JSON when piped)
ezee-pp-cli booking

# JSON for scripting and agents
ezee-pp-cli booking --json

# Filter to specific fields
ezee-pp-cli booking --json --select id,name,status

# Dry run — show the request without sending
ezee-pp-cli booking --dry-run

# Agent mode — JSON + compact + no prompts in one flag
ezee-pp-cli booking --agent
```

## Agent Usage

This CLI is designed for AI agent consumption:

- **Non-interactive** - never prompts, every input is a flag
- **Pipeable** - `--json` output to stdout, errors to stderr
- **Filterable** - `--select id,name` returns only fields you need
- **Previewable** - `--dry-run` shows the request without sending
- **Explicit retries** - add `--idempotent` to create retries when a no-op success is acceptable
- **Confirmable** - `--yes` for explicit confirmation of destructive actions
- **Piped input** - write commands can accept structured input when their help lists `--stdin`
- **Agent-safe by default** - no colors or formatting unless `--human-friendly` is set

Exit codes: `0` success, `2` usage error, `3` not found, `4` auth error, `5` API error, `7` rate limited, `10` config error.

## Health Check

```bash
ezee-pp-cli doctor
```

Verifies configuration, credentials, and connectivity to the API.

## Configuration

Config file: `~/.config/ezee-yanolja-cloud-pp-cli/config.toml`

Static request headers can be configured under `headers`; per-command header overrides take precedence.

Environment variables:

| Name | Kind | Required | Description |
| --- | --- | --- | --- |
| `EZEE_HOTEL_CODE` | per_call | Yes | Set to your API credential. |
| `EZEE_AUTH_CODE` | per_call | Yes | Set to your API credential. |

### agentcookie (optional)

If you use agentcookie to sync secrets across machines, this CLI auto-adopts agentcookie-managed credentials with no extra setup. When the daemon writes to this CLI's config, `ezee-pp-cli doctor` reports `agentcookie: detected` and `auth-status` labels the source as `agentcookie`. Skip this section if you don't use agentcookie - the CLI works the same as any other.

## Troubleshooting
**Authentication errors (exit code 4)**
- Run `ezee-pp-cli doctor` to check credentials
- Verify the environment variable is set: `echo $EZEE_HOTEL_CODE`
**Not found errors (exit code 3)**
- Check the resource ID is correct
- Run the `list` command to see available items

---

Generated by [CLI Printing Press](https://github.com/mvanhorn/cli-printing-press)
