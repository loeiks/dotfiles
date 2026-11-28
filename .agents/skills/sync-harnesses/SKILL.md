---
name: sync-harnesses
description: Sync global AI harness settings and MCP servers between dotfiles/files/ai/HARNESSES.md and local harness config files (Claude Code, OpenCode, Antigravity) across Linux/WSL, macOS, and Windows.
---

# sync-harnesses

Keep global AI harness settings and global MCP servers in sync between `files/ai/HARNESSES.md` (in `~/dotfiles`) and this machine's local harness config files.

Only manage **global** settings and **global** MCP servers. Ignore project-scoped configs, caches, session history, and runtime state.

## Harness Config Locations

| Harness | Linux / WSL & macOS | Windows | Notes |
| --- | --- | --- | --- |
| **Claude Code** | `~/.claude/settings.json` (settings)<br>`~/.claude.json` (`mcpServers`) | `%USERPROFILE%\.claude\settings.json`<br>`%USERPROFILE%\.claude.json` | In `~/.claude.json`, only touch top-level `mcpServers`. Never touch `projects`, auth, or other state. |
| **OpenCode** | `~/.config/opencode/opencode.jsonc` (core & MCPs)<br>`~/.config/opencode/cli.json` (CLI/TUI settings) | `%USERPROFILE%\.config\opencode\opencode.jsonc`<br>`%USERPROFILE%\.config\opencode\cli.json` | Schemas: `https://opencode.ai/config.json` and `https://opencode.ai/v2/cli.json`. Ignore `~/.local/state/opencode/` (recent models, prompt history, tabs). |
| **Antigravity** | `~/.gemini/config/mcp_config.json` (`mcpServers`)<br>`~/.gemini/config/config.json`<br>`~/.gemini/antigravity-cli/settings.json`<br>**T3 Code profiles:** `~/.t3/userdata/providers/antigravity/*/config/mcp_config.json` & `config/config.json` | `%USERPROFILE%\.gemini\config\mcp_config.json`<br>`%USERPROFILE%\.gemini\config\config.json`<br>`%USERPROFILE%\.gemini\antigravity-cli\settings.json`<br>**T3 Code profiles:** `%USERPROFILE%\.t3\userdata\providers\antigravity\*\config\` | T3 Code runs Antigravity with an isolated `GEMINI_HOME` (one `<hash>` dir per profile), so it never reads `~/.gemini`. Treat every T3 profile's `config/` dir as another Antigravity global config: sync `mcp_config.json` and `config.json` there too. Never touch auth/state in T3 profiles (`config/.migrated`, `antigravity-acp/`, `t3-runtime-modes.json`). Antigravity uses `~/.gemini/antigravity-cli/settings.json`, **not** the Gemini CLI's `~/.gemini/settings.json`. |

## Official Documentation

Check the official docs whenever you're unsure about a file path, schema, or field name. Don't guess.

- **Claude Code:** MCP: `https://code.claude.com/docs/en/mcp` · Settings: `https://code.claude.com/docs/en/settings`
- **OpenCode:** MCP: `https://opencode.ai/docs/mcp-servers/` · Config: `https://opencode.ai/docs/config/` · Schemas: `https://opencode.ai/config.json`, `https://opencode.ai/v2/cli.json`
- **Antigravity:** MCP: `https://antigravity.google/docs/mcp.md` · Plugins: `https://antigravity.google/docs/plugins` · Permissions: `https://antigravity.google/docs/permissions`

## Documentation Format (`files/ai/HARNESSES.md`)

Keep `HARNESSES.md` clean, readable, and consistent across updates:

- **Structure:** Keep `## Global MCP Servers` first, followed by one `## <Harness>` section per harness (`Claude Code`, `OpenCode`, `Antigravity`).
- **Global MCPs:** Keep all global MCPs in the single canonical JSON block under `## Global MCP Servers` (`command`/`args`/`env` for local, `url`/`headers` for remote). Do not duplicate `mcp` / `mcpServers` inside per-harness sections, and do not add per-MCP subheadings or `Harnesses:` tags.
- **Notes:** Add a one-line bullet below the MCP JSON block only when a server needs a prerequisite/binary or a harness-specific option (e.g. OpenCode's `pool: true`).
- **What to include:** Only intentional global settings and global MCPs. If a harness has no custom settings yet, leave `_No custom settings yet._`.
- **What to exclude:** Harness defaults/boilerplate (e.g. `disabled: false`, `protocol: "auto"`), project-scoped configs, caches, session history, telemetry/device IDs, and all secrets/credentials.

## MCP Schema Mapping

Every server under **Global MCP Servers** in `HARNESSES.md` applies to **all** installed harnesses. Map the canonical MCP object to each harness's native format:

- **OpenCode (`mcp.servers.<name>`):** local servers use `"type": "local"`, `"command": [cmd, ...args]`, and `"environment"` (not `"env"`); remote servers use `"type": "remote"` and `"url"`. Refer to `https://opencode.ai/config.json` if unsure.
- **Claude Code (`~/.claude.json` -> `mcpServers.<name>`):** local servers use `"type": "stdio"`, `"command"`, `"args"`, `"env"`; remote servers use `"type": "http"` (or `"sse"`) and `"url"`.
- **Antigravity (`mcp_config.json` -> `mcpServers.<name>`, in `~/.gemini/config/` and every T3 profile's `config/`):** local servers use `"command"` (absolute path; expand `~`), `"args"`, `"env"`, optional `"cwd"`; remote servers use `"serverUrl"` (Streamable HTTP only, no SSE/`httpUrl`) plus optional `"headers"`. `mcp_config.json` must contain **only** `mcpServers`. Put other settings (e.g. `plugins`) in `config.json`. An empty or invalid `mcp_config.json` silently loads no servers, so always write a valid JSON object.

## Rules

1. **Never save secrets:** Never write API keys, OAuth tokens, passwords, or auth headers into `HARNESSES.md`. Replace any secret value with `${ENV_VAR}` and note it in the summary.
2. **Portable paths:** Always store home-relative paths as `~` in `HARNESSES.md`. On `apply`, expand `~` to the current OS home directory (`/home/<user>`, `/Users/<user>`, or `C:\Users\<user>`) wherever an absolute path is expected.
3. **Minimal surgical edits:** Only add, update, or remove the specific keys that changed. Never wipe unrelated state (especially in `~/.claude.json`) or rewrite unchanged sections of `HARNESSES.md`.
4. **Skip uninstalled harnesses:** If a harness is not installed and has no config directory on this machine, skip it and mention it in the summary.
5. **Validate & never auto-commit:** Ensure edited JSON/JSONC files remain valid. Never run `git commit` or `git push`.

## Modes

### `apply` (repo -> harnesses)

1. Read `files/ai/HARNESSES.md`.
2. Detect the current OS and home directory.
3. For each installed harness:
   - Sync its global MCP map to match **Global MCP Servers** exactly (add missing, update changed, remove global MCPs not listed in `HARNESSES.md`).
   - Apply all documented settings for that harness, overriding conflicting values while preserving unrelated keys. Write each JSON block only to the file named in the label above it in `HARNESSES.md`.
   - **Antigravity:** do this for the standalone `~/.gemini/config/` **and** every `~/.t3/userdata/providers/antigravity/*/config/` profile that exists. Create a missing or empty `mcp_config.json`. In existing `config.json` files, merge keys and keep `auth`.
4. Re-read every file you edited and confirm it parses as JSON/JSONC and contains the expected MCP entries.
5. Note any missing local binary/prerequisite referenced by an MCP (e.g. `~/.bun/bin/browse`) and summarize what changed.

### `pull` (harnesses -> repo)

1. Read the global config files for each installed harness (including `~/.t3/userdata/providers/antigravity/*/config/` for Antigravity, ignoring `auth` and state keys).
2. Normalize the current OS home directory back to `~`.
3. Update `files/ai/HARNESSES.md` with any added, changed, or removed global MCPs and settings:
   - If a global MCP was added or updated in one harness (e.g. via a 3rd-party installer), capture it in **Global MCP Servers** and note if other harnesses don't have it yet.
   - Only remove an MCP from `HARNESSES.md` if it is absent from all installed harnesses.
   - Record any necessary harness-specific option or prerequisite as a short note under the JSON block.
4. Summarize what changed in `files/ai/HARNESSES.md`.

### `check` (dry-run / read-only)

1. Read `files/ai/HARNESSES.md` and the local global config files for each installed harness.
2. Compare documented global MCPs and settings against local configs (accounting for OS home-path expansion and native MCP schema differences). Include the T3 Code Antigravity profiles, and flag empty or invalid config files as out of sync.
3. Do **not** modify any file.
4. Report whether everything is in sync, or list each difference per harness (missing, extra, or mismatched MCPs/settings).

### Ad-hoc requests (direct add / remove / edit)

When the user directly asks to add, update, or remove a global MCP or harness setting, update **both** `files/ai/HARNESSES.md` and the affected local harness config file(s) in the same turn.
