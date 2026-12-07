# gityeop-plugins

Personal Claude Code plugin marketplace.

## Plugins

| Plugin | What it does |
|---|---|
| `release-notes` | Writes release notes people actually read: benefit-first, grouped by what users do, scannable in 30 seconds. |

## Install (local Claude Code)

```
/plugin marketplace add gityeop/claude-plugins
/plugin install release-notes@gityeop-plugins
```

Or add to `~/.claude/settings.json` so every session (local and cloud) gets it:

```json
{
  "extraKnownMarketplaces": {
    "gityeop-plugins": { "source": { "source": "github", "repo": "gityeop/claude-plugins" } }
  },
  "enabledPlugins": { "release-notes@gityeop-plugins": true }
}
```

## Use

Ask naturally ("v1.4 릴리즈 노트 써줘", "write release notes since the last tag") or invoke `/release-notes:release-notes`.
