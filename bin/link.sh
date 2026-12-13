#!/bin/sh
# Links holocron's agents, gate files and skills into a harness's user folder
# (~/.claude for Claude). Which files go where comes from harnesses/<name>.json.
#
#   bin/link.sh                 link everything (idempotent)
#   bin/link.sh --status        show each item's state, change nothing
#   bin/link.sh --force         back up a plain file or broken link in the way, then link
#   bin/link.sh --unlink        remove holocron's links, put plain copies back
#   bin/link.sh --harness <name|path>   default: claude
#
# Linking also adds Read allow rules for the linked folders to the harness's
# user settings: a headless or ACP session can't ask, and a skill's references
# sit outside the project. --unlink leaves them.
set -eu

REPO=$(cd "$(dirname "$0")/.." && pwd -P)
HARNESS=claude
ACTION=link
FORCE=0

usage() {
  sed -n '2,14s/^# \{0,1\}//p' "$0"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --harness) HARNESS=${2:?--harness needs a name}; shift 2 ;;
    --unlink) ACTION=unlink; shift ;;
    --status) ACTION=status; shift ;;
    --force) FORCE=1; shift ;;
    -h | --help) usage; exit 0 ;;
    *) echo "link.sh: unknown option $1" >&2; usage >&2; exit 2 ;;
  esac
done

command -v jq >/dev/null 2>&1 || { echo "link.sh: needs jq" >&2; exit 1; }

case "$HARNESS" in
  */*) HFILE=$HARNESS ;;
  *) HFILE="$REPO/harnesses/$HARNESS.json" ;;
esac
[ -f "$HFILE" ] || { echo "link.sh: no harness file $HFILE" >&2; exit 2; }

ROOT="$HOME/$(jq -r '.user.root' "$HFILE")"
MODE=$(jq -r '.user.mode // "link"' "$HFILE")

# One "src|dest" line per item the harness places.
pairs() {
  jq -r '.user.items[] | "\(.src)|\(.glob // "")|\(.dest)"' "$HFILE" |
    while IFS='|' read -r src glob dest; do
      if [ -z "$glob" ]; then
        echo "$REPO/$src|$ROOT/$dest"
      else
        for p in "$REPO/$src"/$glob; do
          if [ -e "$p" ]; then echo "$p|$ROOT/$dest/$(basename "$p")"; fi
        done
      fi
    done
}

# linked | copied | missing | plain | other-link | dangling
state() {
  if [ -L "$2" ]; then
    if [ "$(readlink "$2")" = "$1" ]; then echo linked
    elif [ -e "$2" ]; then echo other-link
    else echo dangling; fi
  elif [ -e "$2" ]; then
    if [ "$MODE" = copy ] && diff -rq "$1" "$2" >/dev/null 2>&1; then echo copied; else echo plain; fi
  else
    echo missing
  fi
}

backup() {
  dir="$ROOT/backups/$(date +%F)"
  to="$dir/${1#"$ROOT"/}"
  n=1
  while [ -e "$to" ] || [ -L "$to" ]; do to="$dir/${1#"$ROOT"/}.$n"; n=$((n + 1)); done
  mkdir -p "$(dirname "$to")"
  mv "$1" "$to"
  echo "$to"
}

place() {
  mkdir -p "$(dirname "$2")"
  if [ "$MODE" = copy ]; then cp -R "$1" "$2"; else ln -s "$1" "$2"; fi
}

PAIRS=$(pairs)
[ -n "$PAIRS" ] || { echo "link.sh: the harness file places nothing" >&2; exit 1; }

# The Read rules: each linked folder by its user path, and holocron itself
# (a link's target is checked too).
SETTINGS=""
RULES="[]"
if [ "$(jq -r '.user.settings // empty' "$HFILE")" != "" ]; then
  SETTINGS="$ROOT/$(jq -r '.user.settings.file' "$HFILE")"
  RULES=$(jq -c --arg root "~/$(jq -r '.user.root' "$HFILE")" --arg repo "$REPO" \
    '[.user.settings.read[] | "Read(\($root)/\(.)/**)"] + ["Read(/\($repo)/**)"]' "$HFILE")
fi

# allowed | partial | missing | invalid (not a JSON object with an allow list)
rules_state() {
  if [ ! -s "$SETTINGS" ]; then echo missing; return; fi
  if ! jq -e 'type == "object" and ((.permissions.allow // []) | type == "array")' "$SETTINGS" >/dev/null 2>&1; then
    echo invalid
    return
  fi
  if jq -e --argjson r "$RULES" '($r - (.permissions.allow // [])) | length == 0' "$SETTINGS" >/dev/null 2>&1; then
    echo allowed
  else
    echo partial
  fi
}

allow_reads() {
  [ -n "$SETTINGS" ] || return 0
  case $(rules_state) in
    allowed) echo "ok         $SETTINGS (read rules)" ;;
    missing)
      mkdir -p "$(dirname "$SETTINGS")"
      jq -n --argjson r "$RULES" '{permissions: {allow: $r}}' >"$SETTINGS"
      echo "placed     $SETTINGS (read rules)"
      ;;
    invalid)
      echo "link.sh: $SETTINGS isn't a JSON object with a permissions.allow list; read rules not added" >&2
      return 1
      ;;
    partial)
      # Write through the file, not over it: a linked settings file stays a link
      # and keeps its mode.
      tmp="$SETTINGS.link-tmp"
      if ! jq --indent 2 --argjson r "$RULES" \
        '.permissions.allow = ((.permissions.allow // []) + ($r - (.permissions.allow // [])))' \
        "$SETTINGS" >"$tmp"; then
        rm -f "$tmp"
        echo "link.sh: couldn't merge read rules into $SETTINGS" >&2
        return 1
      fi
      cat "$tmp" >"$SETTINGS"
      rm "$tmp"
      echo "placed     $SETTINGS (read rules)"
      ;;
  esac
}

case "$ACTION" in
  status)
    echo "$PAIRS" | while IFS='|' read -r src dest; do
      printf '%-10s %s\n' "$(state "$src" "$dest")" "$dest"
    done
    if [ -n "$SETTINGS" ]; then printf '%-10s %s\n' "$(rules_state)" "$SETTINGS (read rules)"; fi
    ;;

  link)
    # Stop before changing anything when a plain file is in the way.
    blocked=$(echo "$PAIRS" | while IFS='|' read -r src dest; do
      st=$(state "$src" "$dest")
      if [ "$st" = plain ] || [ "$st" = dangling ]; then echo "$dest"; fi
    done)
    if [ -n "$blocked" ] && [ "$FORCE" = 0 ]; then
      echo "link.sh: a plain file or folder, or a broken link, is in the way; nothing changed." >&2
      echo "$blocked" | sed 's/^/  /' >&2
      echo "Rerun with --force to move them to $ROOT/backups/$(date +%F)/ first." >&2
      exit 1
    fi
    echo "$PAIRS" | while IFS='|' read -r src dest; do
      case $(state "$src" "$dest") in
        linked | copied) echo "ok         $dest" ;;
        other-link) echo "left       $dest -> $(readlink "$dest") (not holocron's)" ;;
        missing) place "$src" "$dest"; echo "placed     $dest" ;;
        plain | dangling) to=$(backup "$dest"); place "$src" "$dest"; echo "placed     $dest (old one in $to)" ;;
      esac
    done
    allow_reads
    ;;

  unlink)
    echo "$PAIRS" | while IFS='|' read -r src dest; do
      if [ "$(state "$src" "$dest")" = linked ]; then
        rm "$dest"
        cp -R "$src" "$dest"
        echo "restored   $dest (plain copy)"
      fi
    done
    ;;
esac
