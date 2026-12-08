# gityeop-plugins

Personal Claude Code plugin marketplace.

## Plugins

| Plugin | What it does |
|---|---|
| `release-notes` | Writes release notes people actually read: benefit-first, grouped by what users do, scannable in 30 seconds. |
| `plugin-upload` | Packages a plugin and walks it through uploading to your claude.ai account, then verifies it synced. |
| `socratic-tutor` | Strict Socratic tutoring ("teach me X"): diagnostic, skill map, one question at a time, spaced review. Unmodified copy of [Jane Street's skill](https://github.com/janestreet/agent_skills) (MIT). |

## Install everywhere (recommended)

Upload the plugin zip at https://claude.ai/customize/plugins → Add → Upload plugin. Account uploads sync to claude.ai, local Claude Code and cloud sessions. Build zips with:

```
bash plugin-upload/skills/plugin-upload/scripts/package.sh <plugin-dir>
```

## Install (this machine only)

```
/plugin marketplace add gityeop/claude-plugins
/plugin install release-notes@gityeop-plugins
```

Or add to `~/.claude/settings.json` (this machine only; cloud sessions need the account upload above):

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
