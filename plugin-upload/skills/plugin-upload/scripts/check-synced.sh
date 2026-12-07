#!/usr/bin/env bash
# Report whether a plugin uploaded to claude.ai has synced to this machine.
# Usage: check-synced.sh <plugin-name>
set -uo pipefail
name="${1:?usage: check-synced.sh <plugin-name>}"
base="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/plugins/synced"

found=0
for m in "$base"/*/manifest.json; do
  [ -f "$m" ] || continue
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$m" "$name" <<'PY' && found=1
import json, sys
d = json.load(open(sys.argv[1]))
hits = [p for p in d.get("plugins", []) if p.get("name") == sys.argv[2]]
for p in hits:
    print(f"SYNCED  name={p['name']}  source={p.get('marketplaceName')} ({p.get('marketplaceKind')})  "
          f"server_version={p.get('version')}  updatedAt={p.get('updatedAt')}")
sys.exit(0 if hits else 1)
PY
  else
    grep -q "\"name\": *\"$name\"" "$m" && { echo "SYNCED  $name (in $m)"; found=1; }
  fi
done
[ "$found" = 1 ] || echo "NOT_SYNCED  $name is not in $base/*/manifest.json (sync runs when Claude Code starts; restart and re-check)"

if command -v claude >/dev/null 2>&1; then
  claude plugin list 2>&1 | grep -E -A3 "(^| )${name}@|\"${name}@synced\"" || true
fi
