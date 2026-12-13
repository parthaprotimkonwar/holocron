# holocron

The shared base for app work with coding agents: the agents, their gate files,
the generic skills, hooks and setup template. Every app links to it; an edit
here is one commit, live in the next chat of every app.

## What lives where

| Path                       | Holds                                                              |
| -------------------------- | ------------------------------------------------------------------ |
| `agents/*.md`              | coding-agent, task-creator and the helper agents                   |
| `agents/coding-agent/*.md` | The coding-agent's gate files, read by path                        |
| `skills/<name>/`           | Generic skills: card-workflow, core skills, stack skills           |
| `templates/`               | The layout standard and the project setup file template            |
| `harnesses/<name>.json`    | Where each kind of file goes for one harness, and its hooks        |
| `hooks/`                   | Generic hook scripts, wired per app by the harness file (none yet) |
| `skills.json`              | Marketplace skills an app installs, at the latest commit of a ref  |
| `bin/`                     | `link.sh` (this machine) and `setup-project.sh` (one app)          |
| `tests/*.sh`               | Plain `sh` tests for the scripts, against a temporary `HOME`       |

An app keeps only its own values: `.claude/rules/project-setup.md` (the filled
template), its card skill (`card-flow` in hotel-app) and app-only hooks.

## Commands

All scripts need `jq`. Run them from anywhere; they find holocron themselves.

| Task                                   | Command                                                               |
| -------------------------------------- | --------------------------------------------------------------------- |
| A new machine                          | `git clone <holocron> ~/workplace/holocron`, then `bin/link.sh`       |
| A new app                              | `bin/setup-project.sh <app path>`, then fill its `project-setup.md`   |
| See what is linked                     | `bin/link.sh --status`                                                |
| A plain file or broken link in the way | `bin/link.sh --force` (moves it to `~/.claude/backups/<date>/` first) |
| Undo the links                         | `bin/link.sh --unlink` (plain copies go back in their place)          |
| Run the script tests                   | `sh tests/run.sh`                                                     |

### What `link.sh` changes

- One link per agent file, one for the gate-file folder (`~/.claude/coding-agent`)
  and one per skill folder. A rerun changes nothing.
- Read allow rules in `~/.claude/settings.json` for those folders and for
  holocron itself. A headless or ACP session (`claude -p`, kirocrew) can't ask
  for permission, and without them it can't read a gate file or a skill's
  references. Other keys and rules are kept; `--unlink` leaves the rules.

### Edit and publish

Edit the files here, never through the links. Run `sh tests/run.sh` when a
script changes, commit, and push. The next chat in every app on this machine
reads the change; another machine gets it with `git pull`.

### Add an agent or a skill

- Agent: add `agents/<name>.md`, then rerun `bin/link.sh`.
- Generic skill: add `skills/<name>/SKILL.md` (and its `references/`), then
  rerun `bin/link.sh`. App-only values go in the app's area file, not here.
- Marketplace skill: add it to `skills.json` with a `ref` (branch, tag or
  commit; default the repo's default branch). Each app gets it, and later the
  newest commit of that ref, on its next `bin/setup-project.sh`. Only skills
  holocron installed are updated (they carry `.holocron.json`); `--replace`
  also takes over a same-named folder the app copied in itself.

Same names: a linked (personal) skill beats an app's project skill of the same
name, so an app can't override a holocron skill by copying it; put the app's
values in its area file instead. Agents go the other way: an app's own
`.claude/agents/<name>.md` beats the linked one.
