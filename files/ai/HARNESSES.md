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
  "spinnerTipsEnabled": false,
  "promptSuggestionEnabled": false,
  "autoCompactEnabled": false,
  "remoteControlAtStartup": false,
  "inputNeededNotifEnabled": true,
  "agentPushNotifEnabled": true,
  "pluginConfigs": {
    "cc-plugin-agents-md@builtin": {
      "options": {
        "instructionFiles": "claude-md-or-agents-md"
      }
    }
  }
}
```

## OpenCode

- **Core & MCPs:** `~/.config/opencode/opencode.jsonc` (schema: `https://opencode.ai/config.json`)
- **CLI/TUI settings:** `~/.config/opencode/cli.json` (schema: `https://opencode.ai/v2/cli.json`)

`~/.config/opencode/opencode.jsonc`:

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

`~/.config/opencode/cli.json`:

```json
{
  "$schema": "https://opencode.ai/v2/cli.json",
  "session": {
    "thinking": "show"
  },
  "tabs": {
    "mode": "auto"
  },
  "attention": {
    "sound": true,
    "volume": 0.4
  }
}
```

## Antigravity

- **Global MCPs:** `~/.gemini/config/mcp_config.json` (`mcpServers` only)
- **Settings:** `~/.gemini/config/config.json`, `~/.gemini/antigravity-cli/settings.json`
- **T3 Code:** also apply `mcp_config.json` and `config.json` to every `~/.t3/userdata/providers/antigravity/*/config/` profile (isolated `GEMINI_HOME`).

`~/.gemini/config/config.json`:

```json
{
  "plugins": {
    "swarm": {
      "enabled": true
    }
  }
}
```

`~/.gemini/antigravity-cli/settings.json`:

```json
{
  "enableTerminalSandbox": true,
  "trustedWorkspaces": [
    "~/dotfiles"
  ]
}
```
