# AI Harnesses Configuration

Canonical global configuration and global MCP servers for AI coding harnesses.
Paths use `~` for the user's home directory; expand `~` to the current OS home path when applying.
Never store API keys, OAuth tokens, or secrets in this file — use `${ENV_VAR}` placeholders instead.

## Global MCP Servers

All servers listed here apply to **every** harness (Claude Code, OpenCode, Antigravity).
Translate each entry to the target harness's native MCP schema when applying.

```json
{
  "browse": {
    "command": "~/.bun/bin/browse",
    "args": ["mcp"],
    "env": {
      "OPENCODE_BROWSER_RUNTIME": "auto-update"
    }
  },
  "shadcn": {
    "command": "bunx",
    "args": ["shadcn@latest", "mcp"]
  }
}
```

- `browse`: requires `@opencode/browse` (installed via `scripts/bun-globals.txt`); on OpenCode, also set `"cwd": "~"` and `"pool": true`.

## Claude Code

- **Settings:** `~/.claude/settings.json`
- **Global MCPs:** `~/.claude.json` (top-level `mcpServers` only)

```json
{
  "enableArtifact": false,
  "enabledPlugins": {},
  "extraKnownMarketplaces": {},
  "inputNeededNotifEnabled": true,
  "agentPushNotifEnabled": true
}
```

## OpenCode

- **Config:** `~/.config/opencode/opencode.jsonc`
- **Schema:** `https://opencode.ai/config.json`

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "plugins": [],
  "permissions": [
    {
      "action": "webfetch",
      "resource": "*",
      "effect": "allow"
    }
  ]
}
```

## Antigravity

- **Global MCPs (standalone CLI):** `~/.gemini/config/mcp_config.json` (`mcpServers`)
- **Settings (standalone CLI):** `~/.gemini/config/config.json`, `~/.gemini/antigravity-cli/settings.json`

_No custom settings yet._
