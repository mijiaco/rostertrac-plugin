#!/usr/bin/env bash
# Build the ZIP for OpenAI's plugin submission portal (ChatGPT + Codex).
#
# Layout (one plugin root, no sibling files):
#   rostertrac/plugin.json   <- packaging/openai/plugin.json
#   rostertrac/mcp.json      <- packaging/openai/mcp.json
#   rostertrac/skills/...    <- skills/
#   rostertrac/assets/...    <- assets/
#
# Usage: scripts/build-openai-zip.sh [output.zip]
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
out="${1:-$repo/dist/rostertrac-openai.zip}"
case "$out" in /*) ;; *) out="$PWD/$out" ;; esac

if grep -q 'REPLACE_WITH_DEMO_VIDEO_URL' "$repo/packaging/openai/plugin.json"; then
  echo "error: set review.demo_recording_url in packaging/openai/plugin.json first" >&2
  exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
root="$work/rostertrac"
mkdir -p "$root"
cp "$repo/packaging/openai/plugin.json" "$repo/packaging/openai/mcp.json" "$root/"
cp -R "$repo/skills" "$repo/assets" "$root/"

mkdir -p "$(dirname "$out")"
rm -f "$out"
(cd "$work" && zip -qrX "$out" rostertrac)
echo "wrote $out"
