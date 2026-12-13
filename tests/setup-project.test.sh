#!/bin/sh
# bin/setup-project.sh against a throwaway HOME, app folder and skill source.
. "$(dirname "$0")/lib.sh"
SETUP="$REPO/bin/setup-project.sh"
g() { git -c user.name=test -c user.email=test@example.com "$@"; }

# A local skill source repo with two commits: the pin is the first.
SRC="$TMP/src"
mkdir -p "$SRC/skills/foo" "$SRC/skills/old"
echo v1 >"$SRC/skills/foo/SKILL.md"
echo v1 >"$SRC/skills/old/SKILL.md"
g -C "$TMP" init --quiet src
g -C "$SRC" add -A
g -C "$SRC" commit --quiet -m v1
PIN=$(git -C "$SRC" rev-parse HEAD)
echo v2 >"$SRC/skills/foo/SKILL.md"
echo v2 >"$SRC/skills/old/SKILL.md"
g -C "$SRC" commit --quiet -am v2

cat >"$TMP/skills.json" <<EOF
{ "skills": [
  { "name": "foo", "repo": "$SRC", "path": "skills/foo" },
  { "name": "old", "repo": "$SRC", "path": "skills/old", "ref": "$PIN" },
  { "name": "baz", "repo": "$SRC", "path": "skills/foo", "ref": "main" },
  { "name": "gone", "repo": "$TMP/no-such-repo", "path": "skills/gone", "commit": "$PIN" }
] }
EOF

# A harness with hooks, so wiring can be tested before the real one has any.
jq '.project.hooks = {
  "PreToolUse": [{ "matcher": "Bash", "script": "git-guard.sh" }],
  "Stop": [{ "script": "verify-reminder.sh", "timeout": 30 }]
}' "$REPO/harnesses/claude.json" >"$TMP/harness.json"

H=$(new_home)
mkdir -p "$H/.claude"
echo '{"theme":"dark"}' >"$H/.claude/settings.json"
cp "$H/.claude/settings.json" "$TMP/user-settings.before"

APP="$TMP/app"
mkdir -p "$APP/.claude/skills/baz"
echo mine >"$APP/.claude/skills/baz/SKILL.md"
cat >"$APP/.claude/settings.json" <<'EOF'
{ "hooks": { "PreToolUse": [ { "matcher": "Edit", "hooks": [ { "type": "command", "command": "app-own.sh" } ] } ] } }
EOF

run() { HOME=$H HOLOCRON_SKILLS_JSON="$TMP/skills.json" sh "$SETUP" "$@"; }

run "$APP" --harness "$TMP/harness.json" >"$TMP/out" 2>&1
check "first run exits 0" [ $? = 0 ]
check "setup file copied from the template" cmp -s "$APP/.claude/rules/project-setup.md" "$REPO/templates/project-setup.md"
check "missing skill installed at the latest commit" [ "$(cat "$APP/.claude/skills/foo/SKILL.md")" = v2 ]
check "installed skill marked with its commit" [ "$(jq -r .commit "$APP/.claude/skills/foo/.holocron.json")" = "$(git -C "$SRC" rev-parse HEAD)" ]
check "a commit ref installs that commit" [ "$(cat "$APP/.claude/skills/old/SKILL.md")" = v1 ]
check "existing skill left alone" [ "$(cat "$APP/.claude/skills/baz/SKILL.md")" = mine ]
check "existing skill reported" grep -q "have baz" "$TMP/out"
check "failed fetch skipped and named" grep -q "skipped gone" "$TMP/out"
check "failed fetch leaves no folder" [ ! -e "$APP/.claude/skills/gone" ]
check "app's own hook kept" [ "$(jq -r '.hooks.PreToolUse[0].hooks[0].command' "$APP/.claude/settings.json")" = app-own.sh ]
check "PreToolUse hook wired with its matcher" [ "$(jq -r '.hooks.PreToolUse[1].matcher' "$APP/.claude/settings.json")" = Bash ]
check "hook path is under holocron" sh -c "jq -r '.hooks.PreToolUse[1].hooks[0].command' '$APP/.claude/settings.json' | grep -q '/hooks/git-guard.sh\$'"
check "Stop hook wired with its timeout" [ "$(jq -r '.hooks.Stop[0].hooks[0].timeout' "$APP/.claude/settings.json")" = 30 ]
check "user settings untouched" cmp -s "$H/.claude/settings.json" "$TMP/user-settings.before"

# A re-run changes nothing and keeps an edited setup file.
echo "filled in" >"$APP/.claude/rules/project-setup.md"
cp "$APP/.claude/settings.json" "$TMP/app-settings.before"
run "$APP" --harness "$TMP/harness.json" >"$TMP/out" 2>&1
check "re-run exits 0" [ $? = 0 ]
check "re-run keeps the setup file" [ "$(cat "$APP/.claude/rules/project-setup.md")" = "filled in" ]
check "re-run wires no hook twice" cmp -s "$APP/.claude/settings.json" "$TMP/app-settings.before"
check "re-run reports hooks already wired" grep -q "already wired" "$TMP/out"
check "re-run reports the skill current" grep -q "current foo" "$TMP/out"

# A new upstream commit updates the skills holocron installed, and only those.
echo v3 >"$SRC/skills/foo/SKILL.md"
g -C "$SRC" commit --quiet -am v3
run "$APP" --harness "$TMP/harness.json" >"$TMP/out" 2>&1
check "new upstream commit: skill updated" [ "$(cat "$APP/.claude/skills/foo/SKILL.md")" = v3 ]
check "new upstream commit: update reported" grep -q "updated foo" "$TMP/out"
check "new upstream commit: commit ref stays put" [ "$(cat "$APP/.claude/skills/old/SKILL.md")" = v1 ]
check "new upstream commit: app's own skill still left alone" [ "$(cat "$APP/.claude/skills/baz/SKILL.md")" = mine ]
check "no temp folder left" [ ! -e "$APP/.claude/skills/.foo.new" ]

# --replace takes over an app's own copy.
run "$APP" --harness "$TMP/harness.json" --replace >"$TMP/out" 2>&1
check "--replace: app's copy replaced" [ "$(cat "$APP/.claude/skills/baz/SKILL.md")" = v3 ]
check "--replace: now marked" [ -f "$APP/.claude/skills/baz/.holocron.json" ]

# The app's config file limits the list.
APP2="$TMP/app2"
mkdir -p "$APP2/.claude"
echo '{"skills":["foo"]}' >"$APP2/.claude/coder.json"
run "$APP2" >"$TMP/out" 2>&1
check "config: listed skill installed" [ -f "$APP2/.claude/skills/foo/SKILL.md" ]
check "config: unlisted skill not tried" sh -c "! grep -q 'gone' '$TMP/out'"
check "no hooks in the harness: settings file not created" [ ! -e "$APP2/.claude/settings.json" ]

# Bad input.
run "$TMP/no-such-app" >/dev/null 2>&1
check "missing app folder exits 2" [ $? = 2 ]
run >/dev/null 2>&1
check "no app exits 2" [ $? = 2 ]
run "$APP" --harness nope >/dev/null 2>&1
check "unknown harness exits 2" [ $? = 2 ]
run "$APP" --harness claude >/dev/null 2>&1
check "harness by name works" [ $? = 0 ]

done_tests
