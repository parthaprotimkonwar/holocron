#!/bin/sh
# bin/link.sh against a throwaway HOME.
. "$(dirname "$0")/lib.sh"
LINK="$REPO/bin/link.sh"
TODAY=$(date +%F)

# A fresh HOME: everything gets linked.
H=$(new_home)
HOME=$H sh "$LINK" >"$TMP/out" 2>&1
check "links into a fresh HOME" [ $? = 0 ]
check "agent file is a link into holocron" [ "$(readlink "$H/.claude/agents/coding-agent.md")" = "$REPO/agents/coding-agent.md" ]
check "helper agent linked" [ -L "$H/.claude/agents/browser-walker.md" ]
check "gate-file folder is one link" [ "$(readlink "$H/.claude/coding-agent")" = "$REPO/agents/coding-agent" ]
check "skill folder linked" [ "$(readlink "$H/.claude/skills/card-workflow")" = "$REPO/skills/card-workflow" ]
check "gate files readable by their old path" [ -f "$H/.claude/coding-agent/gate1-plan.md" ]

# A re-run changes nothing.
HOME=$H sh "$LINK" >"$TMP/out2" 2>&1
check "re-run exits 0" [ $? = 0 ]
check "re-run only reports ok" sh -c "! grep -qv '^ok ' '$TMP/out2'"

# The read rules land in a new settings file: each linked folder, and holocron.
S="$H/.claude/settings.json"
check "settings file created" [ -f "$S" ]
check "read rule for the gate files" jq -e '.permissions.allow | index("Read(~/.claude/coding-agent/**)")' "$S"
check "read rule for the skills" jq -e '.permissions.allow | index("Read(~/.claude/skills/**)")' "$S"
check "read rule for holocron" jq -e --arg r "Read(/$REPO/**)" '.permissions.allow | index($r)' "$S"
check "re-run adds no duplicate rule" jq -e '.permissions.allow | length == (unique | length)' "$S"

# --status names every item as linked and the rules as allowed.
HOME=$H sh "$LINK" --status >"$TMP/status"
check "status lists linked items" grep -q "^linked .*coding-agent.md" "$TMP/status"
check "status lists the read rules" grep -q "^allowed .*settings.json (read rules)" "$TMP/status"
check "status has nothing unlinked" sh -c "! grep -qv '^linked \|^allowed ' '$TMP/status'"

# An existing settings file keeps its keys and rules; the read rules are added once.
H=$(new_home)
mkdir -p "$H/.claude"
echo '{"model":"opus","permissions":{"allow":["Bash(ls)","Read(~/.claude/skills/**)"],"deny":["WebFetch"]}}' >"$H/.claude/settings.json"
HOME=$H sh "$LINK" >"$TMP/out" 2>&1
S="$H/.claude/settings.json"
check "merge: other keys kept" jq -e '.model == "opus" and .permissions.deny == ["WebFetch"]' "$S"
check "merge: own rules kept first" jq -e '.permissions.allow[0:2] == ["Bash(ls)","Read(~/.claude/skills/**)"]' "$S"
check "merge: missing rules added once" jq -e '(.permissions.allow | length) == 5' "$S"
check "merge: reported" grep -q "^placed .*settings.json (read rules)" "$TMP/out"

# A broken settings file is left alone.
H=$(new_home)
mkdir -p "$H/.claude"
echo '{ not json' >"$H/.claude/settings.json"
HOME=$H sh "$LINK" >"$TMP/out" 2>&1
check "broken settings: exits 1" [ $? = 1 ]
check "broken settings: untouched" [ "$(cat "$H/.claude/settings.json")" = '{ not json' ]

# An allow that isn't a list is left alone too, with no temp file behind.
H=$(new_home)
mkdir -p "$H/.claude"
echo '{"permissions":{"allow":"Bash(ls)"}}' >"$H/.claude/settings.json"
HOME=$H sh "$LINK" >"$TMP/out" 2>&1
check "allow not a list: exits 1" [ $? = 1 ]
check "allow not a list: says why" grep -q "permissions.allow list" "$TMP/out"
check "allow not a list: untouched" [ "$(cat "$H/.claude/settings.json")" = '{"permissions":{"allow":"Bash(ls)"}}' ]
check "allow not a list: no temp file" [ ! -e "$H/.claude/settings.json.link-tmp" ]
HOME=$H sh "$LINK" --status >"$TMP/status"
check "allow not a list: status says invalid" grep -q "^invalid .*settings.json (read rules)" "$TMP/status"

# An empty settings file gets the rules.
H=$(new_home)
mkdir -p "$H/.claude"
: >"$H/.claude/settings.json"
HOME=$H sh "$LINK" >"$TMP/out" 2>&1
check "empty settings: exits 0" [ $? = 0 ]
check "empty settings: rules written" jq -e '.permissions.allow | index("Read(~/.claude/skills/**)")' "$H/.claude/settings.json"

# A linked settings file stays a link; the rules go into its target.
H=$(new_home)
mkdir -p "$H/.claude" "$H/dotfiles"
echo '{"model":"opus"}' >"$H/dotfiles/settings.json"
ln -s "$H/dotfiles/settings.json" "$H/.claude/settings.json"
HOME=$H sh "$LINK" >"$TMP/out" 2>&1
check "linked settings: still a link" [ "$(readlink "$H/.claude/settings.json")" = "$H/dotfiles/settings.json" ]
check "linked settings: target has the rules" jq -e '.model == "opus" and (.permissions.allow | index("Read(~/.claude/skills/**)"))' "$H/dotfiles/settings.json"

# A broken link in the way: shown, refused, then replaced by --force.
H=$(new_home)
mkdir -p "$H/.claude/skills"
ln -s /moved/holocron/skills/testing "$H/.claude/skills/testing"
HOME=$H sh "$LINK" --status >"$TMP/status"
check "broken link: status says dangling" grep -q "^dangling .*skills/testing" "$TMP/status"
HOME=$H sh "$LINK" >"$TMP/out" 2>&1
check "broken link: refuses without --force" [ $? = 1 ]
HOME=$H sh "$LINK" --force >"$TMP/out" 2>&1
check "broken link: --force links it" [ "$(readlink "$H/.claude/skills/testing")" = "$REPO/skills/testing" ]
check "broken link: old link backed up" [ -L "$H/.claude/backups/$TODAY/skills/testing" ]

# A plain file in the way: refuse and change nothing.
H=$(new_home)
mkdir -p "$H/.claude/agents"
echo mine >"$H/.claude/agents/coding-agent.md"
HOME=$H sh "$LINK" >"$TMP/out" 2>&1
check "plain file refuses without --force" [ $? = 1 ]
check "refusal names the file" grep -q "agents/coding-agent.md" "$TMP/out"
check "plain file untouched" [ "$(cat "$H/.claude/agents/coding-agent.md")" = mine ]
check "nothing else linked on refusal" [ ! -e "$H/.claude/skills/card-workflow" ]

# --force backs it up, then links.
HOME=$H sh "$LINK" --force >"$TMP/out" 2>&1
check "--force exits 0" [ $? = 0 ]
check "--force backs up the plain file" [ "$(cat "$H/.claude/backups/$TODAY/agents/coding-agent.md")" = mine ]
check "--force links in its place" [ -L "$H/.claude/agents/coding-agent.md" ]

# A link pointing elsewhere is left alone and reported.
H=$(new_home)
mkdir -p "$H/.claude/agents" "$H/elsewhere"
echo mine >"$H/elsewhere/task-creator.md"
ln -s "$H/elsewhere/task-creator.md" "$H/.claude/agents/task-creator.md"
HOME=$H sh "$LINK" >"$TMP/out" 2>&1
check "other link: exits 0" [ $? = 0 ]
check "other link: left in place" [ "$(readlink "$H/.claude/agents/task-creator.md")" = "$H/elsewhere/task-creator.md" ]
check "other link: reported" grep -q "^left .*task-creator.md" "$TMP/out"

# --unlink removes only holocron's links and restores plain copies.
HOME=$H sh "$LINK" --unlink >"$TMP/out" 2>&1
check "--unlink exits 0" [ $? = 0 ]
check "--unlink restores a plain agent file" sh -c "[ ! -L '$H/.claude/agents/coding-agent.md' ] && cmp -s '$H/.claude/agents/coding-agent.md' '$REPO/agents/coding-agent.md'"
check "--unlink restores the gate-file folder" sh -c "[ ! -L '$H/.claude/coding-agent' ] && [ -f '$H/.claude/coding-agent/gate1-plan.md' ]"
check "--unlink restores a skill folder" sh -c "[ ! -L '$H/.claude/skills/card-workflow' ] && [ -f '$H/.claude/skills/card-workflow/SKILL.md' ]"
check "--unlink leaves another link" [ "$(readlink "$H/.claude/agents/task-creator.md")" = "$H/elsewhere/task-creator.md" ]
HOME=$H sh "$LINK" --unlink >"$TMP/out" 2>&1
check "second --unlink does nothing" [ ! -s "$TMP/out" ]

# Bad options.
HOME=$H sh "$LINK" --harness nope >/dev/null 2>&1
check "unknown harness exits 2" [ $? = 2 ]
HOME=$H sh "$LINK" --harness "$REPO/harnesses/claude.json" --status >/dev/null 2>&1
check "harness by path works" [ $? = 0 ]
HOME=$H sh "$LINK" --bogus >/dev/null 2>&1
check "unknown option exits 2" [ $? = 2 ]

done_tests
