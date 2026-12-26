#!/usr/bin/env bash
# S3xPloit installer. Symlinks skills into an agent's directory and records every
# path it created so uninstall can be exact.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS="$REPO/skills"
LEDGER_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/s3xploit"
LEDGER="$LEDGER_DIR/installed.json"

TARGET=""; PROJECT=""; MODE="symlink"; DRY=0; FORCE=0; VERIFY=0; LIST=0

usage() {
  cat <<'EOF'
usage: install.sh --target <agent|all> [options]

agents: claude codex opencode gemini agents cursor windsurf cline all

options:
  --target <t>     agent to install for (required, or --list)
  --project <dir>  install into a project instead of the user scope
  --copy           copy instead of symlink
  --force          overwrite existing entries
  --dry-run        print actions, change nothing
  --verify         report resolved paths and counts
  --list           show the target matrix
  -h, --help
EOF
}

log() { printf '%s\n' "$*"; }
# shellcheck disable=SC2294
run() { if [ "$DRY" = 1 ]; then log "  + $*"; else eval "$@"; fi; }

user_path() {
  case "$1" in
    claude)   echo "$HOME/.claude/skills" ;;
    codex)    echo "$HOME/.agents/skills" ;;
    agents)   echo "$HOME/.agents/skills" ;;
    opencode) echo "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skill" ;;
    gemini)   echo "$HOME/.gemini/extensions/s3xploit/skills" ;;
    cursor)   echo "$HOME/.cursor/rules" ;;
    windsurf) echo "$HOME/.codeium/windsurf/rules" ;;
    cline)    echo "" ;;
  esac
}

project_path() {
  case "$1" in
    claude)   echo ".claude/skills" ;;
    codex)    echo ".agents/skills" ;;
    agents)   echo ".agents/skills" ;;
    opencode) echo ".opencode/skill" ;;
    gemini)   echo "" ;;
    cursor)   echo ".cursor/rules" ;;
    windsurf) echo ".windsurf/rules" ;;
    cline)    echo ".clinerules" ;;
  esac
}

record() { # record <path>
  [ "$DRY" = 1 ] && return 0
  mkdir -p "$LEDGER_DIR"
  [ -f "$LEDGER" ] || echo '{"paths":[]}' > "$LEDGER"
  python3 - "$LEDGER" "$1" <<'PY'
import json, sys
ledger, path = sys.argv[1], sys.argv[2]
d = json.load(open(ledger))
if path not in d["paths"]:
    d["paths"].append(path)
    json.dump(d, open(ledger, "w"), indent=2)
PY
}

install_one() { # install_one <agent> <dir>
  local agent="$1" dir="$2"
  [ -n "$dir" ] || { log "  ! $agent has no directory for this scope, skipping"; return 0; }
  log "[$agent] -> $dir"
  run "mkdir -p '$dir'"
  local n=0
  for src in "$SKILLS"/*/; do
    local name; name="$(basename "$src")"
    local dst="$dir/$name"
    if [ -e "$dst" ] || [ -L "$dst" ]; then
      if [ "$FORCE" = 1 ]; then run "rm -rf '$dst'"; else continue; fi
    fi
    if [ "$MODE" = "copy" ]; then
      run "cp -r '$src' '$dst'"
    else
      run "ln -s '${src%/}' '$dst'"
    fi
    record "$dst"
    n=$((n+1))
  done
  log "  $n skill(s) $MODE"
  case "$agent" in
    gemini)
      local ext="$HOME/.gemini/extensions/s3xploit"
      run "mkdir -p '$ext'"
      run "cp '$REPO/adapters/gemini/gemini-extension.json' '$ext/'"
      run "cp '$REPO/adapters/gemini/GEMINI.md' '$ext/'"
      record "$ext/gemini-extension.json"; record "$ext/GEMINI.md"; record "$ext"
      ;;
    cursor|windsurf|cline)
      local rules
      rules="$(project_path "$agent")"; [ -n "$rules" ] || rules="$(user_path "$agent")"
      run "mkdir -p '$rules'"
      case "$agent" in
        cursor) run "cp '$REPO/adapters/cursor/rules.mdc' '$rules/s3xploit.mdc'"; record "$rules/s3xploit.mdc" ;;
        windsurf) run "cp '$REPO/adapters/cursor/rules.mdc' '$rules/s3xploit.md'"; record "$rules/s3xploit.md" ;;
        cline) run "cp '$REPO/adapters/cursor/rules.mdc' '$rules/s3xploit.md'"; record "$rules/s3xploit.md" ;;
      esac
      ;;
  esac
}

verify_one() { # verify_one <agent> <dir>
  local agent="$1" dir="$2"
  if [ -z "$dir" ]; then log "[$agent] n/a"; return; fi
  local count=0
  if [ -d "$dir" ]; then count=$(find -L "$dir" -maxdepth 2 -name SKILL.md 2>/dev/null | wc -l); fi
  log "[$agent] $dir -> $count skill(s)"
}

do_list() {
  cat <<'EOF'
agent      user scope                                 project scope
claude     ~/.claude/skills                           .claude/skills
codex      ~/.agents/skills                           .agents/skills
opencode   ~/.config/opencode/skill                   .opencode/skill
gemini     ~/.gemini/extensions/s3xploit/skills       (user only)
cursor     ~/.cursor/rules                            .cursor/rules
windsurf   ~/.codeium/windsurf/rules                  .windsurf/rules
cline      (project only)                             .clinerules
all        every agent above
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --target) TARGET="${2:?}"; shift 2 ;;
    --project) PROJECT="${2:?}"; shift 2 ;;
    --copy) MODE="copy"; shift ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY=1; shift ;;
    --verify) VERIFY=1; shift ;;
    --list) LIST=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage; exit 2 ;;
  esac
done

[ "$LIST" = 1 ] && { do_list; exit 0; }
[ -n "$TARGET" ] || { usage; exit 2; }
[ -d "$SKILLS" ] || { echo "skills/ not found in $REPO" >&2; exit 1; }

agents="$TARGET"
[ "$TARGET" = "all" ] && agents="claude codex opencode gemini"

if [ -n "$PROJECT" ]; then
  mkdir -p "$PROJECT"; PROJECT="$(cd "$PROJECT" && pwd)"
fi

for a in $agents; do
  if [ -n "$PROJECT" ]; then p="$PROJECT/$(project_path "$a")"; p="${p%/}"; else p="$(user_path "$a")"; fi
  if [ "$VERIFY" = 1 ]; then verify_one "$a" "$p"; else install_one "$a" "$p"; fi
done

if [ "$VERIFY" = 1 ]; then
  echo; echo "ledger: $LEDGER"; exit 0
fi
echo
echo "done. restart your agent, then ask: \"what S3xPloit skills do you have?\""
[ "$MODE" = "copy" ] && echo "note: --copy installs need re-running after git pull"
