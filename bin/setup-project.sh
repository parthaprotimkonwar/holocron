#!/bin/sh
# Sets up one app for holocron, as harnesses/<name>.json says:
#   1. copies the setup template into the app, if it has none;
#   2. wires holocron's hooks into the app's settings file (never the user's);
#   3. installs each listed skill the app lacks, at its pinned commit.
# The skill list is skills.json, or only the names in the app's config file
# (.claude/coder.json, {"skills": [...]}) when it exists.
#
#   bin/setup-project.sh <app path> [--harness <name|path>]   default: claude
set -eu

REPO=$(cd "$(dirname "$0")/.." && pwd -P)
HARNESS=claude
APP=""
SKILLS_JSON=${HOLOCRON_SKILLS_JSON:-$REPO/skills.json}

usage() {
  sed -n '2,9s/^# \{0,1\}//p' "$0"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --harness) HARNESS=${2:?--harness needs a name}; shift 2 ;;
    -h | --help) usage; exit 0 ;;
    -*) echo "setup-project.sh: unknown option $1" >&2; usage >&2; exit 2 ;;
    *) APP=$1; shift ;;
  esac
done

[ -n "$APP" ] || { usage >&2; exit 2; }
[ -d "$APP" ] || { echo "setup-project.sh: no folder $APP" >&2; exit 2; }
APP=$(cd "$APP" && pwd -P)
command -v jq >/dev/null 2>&1 || { echo "setup-project.sh: needs jq" >&2; exit 1; }

case "$HARNESS" in
  */*) HFILE=$HARNESS ;;
  *) HFILE="$REPO/harnesses/$HARNESS.json" ;;
esac
[ -f "$HFILE" ] || { echo "setup-project.sh: no harness file $HFILE" >&2; exit 2; }
h() { jq -r "$1" "$HFILE"; }

# 1. The setup file ----------------------------------------------------------

dest="$APP/$(h .project.setup.dest)"
if [ -e "$dest" ]; then
  echo "setup file   kept $dest"
else
  mkdir -p "$(dirname "$dest")"
  cp "$REPO/$(h .project.setup.src)" "$dest"
  echo "setup file   copied to $dest; fill in its blanks"
fi

# 2. Hooks -------------------------------------------------------------------

if [ "$(jq '.project.hooks | length' "$HFILE")" -gt 0 ]; then
  settings="$APP/$(h .project.settings)"
  # Under $HOME, write the path as $HOME/... so the committed file suits any user.
  case "$REPO" in
    "$HOME"/*) base="\$HOME${REPO#"$HOME"}/hooks" ;;
    *) base="$REPO/hooks" ;;
  esac
  [ -f "$settings" ] || { mkdir -p "$(dirname "$settings")"; echo '{}' >"$settings"; }
  new=$(mktemp)
  jq --arg base "$base" --slurpfile harness "$HFILE" '
    reduce ($harness[0].project.hooks | to_entries[]) as $event (.;
      reduce $event.value[] as $hook (.;
        ($base + "/" + $hook.script) as $cmd
        | if ([.hooks[$event.key][]?.hooks[]?.command] | index($cmd)) then .
          else .hooks[$event.key] = ((.hooks[$event.key] // []) + [
            (if $hook.matcher then {matcher: $hook.matcher} else {} end)
            + {hooks: [{type: "command", command: $cmd}
                       + (if $hook.timeout then {timeout: $hook.timeout} else {} end)]}
          ])
          end))' "$settings" >"$new"
  if [ "$(jq -S . "$settings")" = "$(jq -S . "$new")" ]; then
    rm "$new"
    echo "hooks        already wired in $settings"
  else
    mv "$new" "$settings"
    echo "hooks        wired into $settings"
  fi
fi

# 3. Skills ------------------------------------------------------------------

skills_dir="$APP/$(h .project.skills)"
config="$APP/$(h .project.config)"
if [ -f "$config" ] && jq -e '.skills' "$config" >/dev/null 2>&1; then
  names=$(jq -r '.skills[]' "$config")
else
  names=$(jq -r '.skills[].name' "$SKILLS_JSON")
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Prints the folder holding <repo> at <commit>, or fails.
fetch() {
  case "$1" in
    *://* | /*) url=$1 ;;
    *) url="https://github.com/$1.git" ;;
  esac
  dir="$work/$(printf '%s@%s' "$url" "$2" | shasum | cut -c1-12)"
  if [ ! -d "$dir" ]; then
    git clone --quiet --no-checkout --filter=blob:none "$url" "$dir" >>"$work/log" 2>&1 || return 1
  fi
  echo "$dir"
}

for name in $names; do
  if [ -e "$skills_dir/$name" ]; then
    echo "skill        have $name"
    continue
  fi
  entry=$(jq -c --arg n "$name" '.skills[] | select(.name == $n)' "$SKILLS_JSON")
  if [ -z "$entry" ]; then
    echo "skill        skipped $name (not in skills.json)"
    continue
  fi
  repo=$(echo "$entry" | jq -r .repo)
  path=$(echo "$entry" | jq -r .path)
  commit=$(echo "$entry" | jq -r .commit)
  short=$(echo "$commit" | cut -c1-7)
  if dir=$(fetch "$repo" "$commit") &&
    git -C "$dir" checkout --quiet "$commit" -- "$path" >>"$work/log" 2>&1 &&
    [ -d "$dir/$path" ]; then
    mkdir -p "$skills_dir"
    cp -R "$dir/$path" "$skills_dir/$name"
    echo "skill        installed $name ($repo@$short)"
  else
    echo "skill        skipped $name (could not fetch $repo@$short)"
  fi
done
