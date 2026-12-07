---
name: plugin-upload
description: Package a Claude plugin and upload it to the user's claude.ai account (Customize > Plugins > Upload plugin) so it shows as "직접 만듦"/created by you and syncs to claude.ai, local Claude Code and cloud sessions — instead of a machine-only `claude plugin install`. Use when the user says "claude.ai에 플러그인 올려줘", "계정에 업로드", "pstack처럼 어디서나 쓰게", "plugin upload", "sync this plugin to my account", or asks to update an already-uploaded plugin after editing it.
---

# Upload a plugin to the claude.ai account

**Why this exists:** `claude plugin install` / `/plugin install` only installs on the current machine ("로컬에 설치됨"). It is not added to the claude.ai account and is not available in cloud sessions. A plugin **uploaded to the account** ("직접 만듦", listed under *My Uploads*) syncs everywhere the user is signed in: claude.ai, Cowork, local Claude Code (as `<name>@synced`) and cloud sessions.

**Honest limit:** there is no documented CLI or API for uploading. The upload click happens in the claude.ai UI. Do everything around it automatically (validate → version → zip → open the page → reveal the file → verify sync), and make the user's part a single drag-and-drop.

Scripts live next to this file: `scripts/package.sh` and `scripts/check-synced.sh` (run them with the absolute path of this skill's directory).

## Workflow

### 1. Find the plugin folder
- The folder that directly contains `.claude-plugin/plugin.json`. In a marketplace repo, that's the plugin entry's `source` path (e.g. `./release-notes`), not the repo root.
- No plugin yet (just a loose skill or a `SKILL.md`)? Create the minimal layout first:
  ```
  <name>/
  ├── .claude-plugin/plugin.json   # name (kebab-case, permanent), displayName, version, description, author, license
  ├── LICENSE
  └── skills/<skill-name>/SKILL.md
  ```
  Agents go in `agents/`, hooks in `hooks/hooks.json`, MCP servers in `.mcp.json` — only if the plugin actually has them.

### 2. Bump the version (updates only)
If this plugin was uploaded before, raise `version` in `plugin.json` (patch for fixes, minor for new behavior). Note: claude.ai keeps its own revision counter (`0001`, `0002`, …) — the `plugin.json` version is for humans and the zip name.

### 3. Package
```bash
bash <skill-dir>/scripts/package.sh <plugin-dir> [output-dir]
```
It checks: one `plugin.json`, kebab-case name, required fields, no secret files or API-key-looking strings (everyone who installs gets every file), and runs `claude plugin validate`. Then it writes `<output-dir or ../dist>/<name>-<version>.zip` with `.claude-plugin/` at the zip root and prints the path last. Fix any `ERROR:` before continuing; never bypass the secret check — move the secret out instead.

If the plugin folder is in a git repo, make sure `dist/` and `*.zip` are git-ignored, and commit/push the source changes.

### 4. Hand the upload to the user
Where the session runs decides what you can do:

- **On the user's Mac (local Claude Code):**
  ```bash
  open "https://claude.ai/customize/plugins"
  open -R "<zip-path>"     # reveals the zip in Finder for drag-and-drop
  ```
  If a browser-control tool for the user's own logged-in browser is available, you may navigate to the page and open the Add menu for them, but the file chooser still needs the user (or drag the revealed file). Do not type credentials or sign in on their behalf.
- **In a cloud session:** you can't open their browser. Send the zip with the file-sending tool (attach), and give the link.

Then tell the user, in their language, exactly:
1. Open https://claude.ai/customize/plugins (desktop app: sidebar → Plugins).
2. **Add → Upload plugin**, choose the zip (or drag it in).
3. Updating an existing upload: upload the new zip the same way; if the UI asks, choose replace/update. If it instead creates a duplicate, delete the old one from its "…" menu.

### 5. Remove conflicting local copies
If the same plugin name is installed locally (marketplace/CLI install), the local copy wins and the synced copy is **not loaded**. Check and offer to remove (ask before uninstalling):
```bash
claude plugin list 2>&1 | grep -A3 "<name>@"
claude plugin uninstall <name>@<marketplace>
```
Also check `.claude/settings.json` in the current project for `enabledPlugins` entries with that name.

### 6. Verify the sync
After the user says it's uploaded:
```bash
bash <skill-dir>/scripts/check-synced.sh <name>
```
- `SYNCED … source=My Uploads (account_uploads)` with a fresh `updatedAt` → done.
- `NOT_SYNCED` → sync happens when Claude Code starts. Locally: ask the user to restart Claude Code (or run `/reload-plugins`) and re-check. A cloud session only syncs at session start: tell the user to open a new session from the app and ask there.
- `"<name>@synced" … not loaded` → a local copy with the same name is shadowing it; go back to step 5.

Report the result plainly: uploaded and synced / uploaded but not yet synced here (why, what to do) / not uploaded.

## Pitfalls
- Zipping the marketplace repo root instead of the plugin folder → upload error (no `plugin.json` at root) or the wrong plugin.
- Extra top-level files beside the plugin folder in the zip → upload error. Zip the folder's *contents* (the script does).
- Renaming `name` after upload creates a different plugin; keep it permanent.
- Team/Enterprise orgs may disable personal uploads; if the Upload option is missing, say so instead of guessing.
