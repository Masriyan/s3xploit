#!/usr/bin/env bash
# Remove S3xPloit installs recorded in the ledger. Never touches a path it did not
# create itself.
set -euo pipefail

LEDGER_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/s3xploit"
LEDGER="$LEDGER_DIR/installed.json"
DRY=0

usage() { echo "usage: uninstall.sh [--dry-run] [--force] [--all]"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1; shift ;;
    --force|--all) shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage; exit 2 ;;
  esac
done

[ -f "$LEDGER" ] || { echo "no ledger at $LEDGER — nothing recorded"; exit 0; }

mapfile -t PATHS < <(python3 - "$LEDGER" <<'PY'
import json, sys
for p in json.load(open(sys.argv[1])).get("paths", []):
    print(p)
PY
)

echo "${#PATHS[@]} recorded path(s)"

remove() {
  local p="$1"
  if [ -e "$p" ] || [ -L "$p" ]; then
    if [ "$DRY" = 1 ]; then echo "  - $p"; else rm -rf "$p"; echo "  removed $p"; fi
  fi
}

for p in "${PATHS[@]}"; do remove "$p"; done

# prune emptied parent directories we own
if [ "$DRY" = 0 ]; then
  for d in "$HOME/.claude/skills" "$HOME/.agents/skills" \
           "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skill" \
           "$HOME/.gemini/extensions/s3xploit"; do
    [ -d "$d" ] || continue
    if [ -z "$(ls -A "$d" 2>/dev/null)" ]; then rmdir "$d" 2>/dev/null || true; fi
  done
  echo '{"paths":[]}' > "$LEDGER"
fi

echo "done."
