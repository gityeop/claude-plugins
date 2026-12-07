#!/usr/bin/env bash
# Package a Claude plugin directory into a zip that claude.ai's "Upload plugin" accepts.
# Usage: package.sh <plugin-dir> [output-dir]
# Prints the zip path on the last line.
set -euo pipefail

die() { printf 'ERROR: %b\n' "$*" >&2; exit 1; }

dir="${1:-}"; [ -n "$dir" ] || die "usage: package.sh <plugin-dir> [output-dir]"
[ -d "$dir" ] || die "not a directory: $dir"
dir="$(cd "$dir" && pwd)"
manifest="$dir/.claude-plugin/plugin.json"
[ -f "$manifest" ] || die "missing .claude-plugin/plugin.json in $dir (is this a marketplace root? pass the plugin folder, e.g. ./my-plugin)"

field() {
  if command -v python3 >/dev/null 2>&1; then
    python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get(sys.argv[2],""))' "$manifest" "$1"
  else
    sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$manifest" | head -1
  fi
}
name="$(field name)"; version="$(field version)"
[ -n "$name" ] || die "plugin.json has no \"name\""
echo "$name" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$' || die "name \"$name\" must be kebab-case"
[ -n "$version" ] || echo "WARN: plugin.json has no \"version\"" >&2
[ -n "$(field description)" ] || echo "WARN: plugin.json has no \"description\"" >&2
[ -n "$(field displayName)" ] || echo "WARN: no \"displayName\" (claude.ai shows the raw name)" >&2

# Nested plugin manifests make the upload ambiguous.
extra="$(find "$dir" -path "$dir/.git" -prune -o -path '*/.claude-plugin/plugin.json' -print | grep -v "^$manifest$" || true)"
[ -z "$extra" ] || die "more than one plugin.json inside the folder:\n$extra"

# Everyone who installs gets these files: refuse obvious secrets.
secrets="$(find "$dir" -path "$dir/.git" -prune -o -type f \( -name '.env' -o -name '.env.*' -o -name '*.pem' -o -name '*.key' -o -name 'credentials*.json' \) -print || true)"
[ -z "$secrets" ] || die "files that look like secrets would be uploaded:\n$secrets"
if grep -rIlE '(sk-ant-[A-Za-z0-9_-]{10,}|sk-[A-Za-z0-9]{32,}|ghp_[A-Za-z0-9]{30,}|AKIA[0-9A-Z]{16}|xox[bp]-[A-Za-z0-9-]{10,})' \
     --exclude-dir=.git --exclude-dir=node_modules "$dir" >/dev/null 2>&1; then
  die "a file contains what looks like an API key/token:\n$(grep -rIlE '(sk-ant-|ghp_|AKIA|xox[bp]-)' --exclude-dir=.git "$dir")"
fi

if command -v claude >/dev/null 2>&1; then
  claude plugin validate "$dir" || die "claude plugin validate failed"
else
  echo "WARN: claude CLI not found, skipping 'claude plugin validate'" >&2
fi

out="${2:-$(dirname "$dir")/dist}"
mkdir -p "$out"; out="$(cd "$out" && pwd)"
zip_path="$out/${name}${version:+-$version}.zip"
rm -f "$zip_path"
( cd "$dir" && zip -qr "$zip_path" . \
    -x '.git/*' '*/.git/*' '.DS_Store' '*/.DS_Store' 'node_modules/*' '*/node_modules/*' 'dist/*' '*.zip' )

unzip -l "$zip_path" | tail -n +2
echo "$zip_path"
