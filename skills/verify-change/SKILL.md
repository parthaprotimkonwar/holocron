---
name: verify-change
description: Run the verification battery once, just before the PR: review agents plus a code-review pass (one round), browser evidence, the tests the branch reaches, and the run report the PR hook checks. Use before a PR or when the hook denies it.
---

# Verify a change

Read the app's verify area file first; the setup file names it (in hotel-app:
`.claude/app-rules/verify.md`). It holds the values this skill points to.

Produces a run report in a dated run folder. The PR hook allows `gh pr create` only
when a report is green AND its tree equals `HEAD^{tree}`, the checkout is clean and no
unnumbered migration is left. The Stop hook does not read reports; it runs the fast
checks (the setup file's verify command) itself.

**Run it once, when the code is done**, not after every edit. Each step below happens
once per change. Review fixes are re-checked by the deterministic checks, not by
another review round.

## 1. Establish the run

See what the branch changes against main, then run the verify command. Create the run
folder; its slug describes the change in 2-4 kebab-case words.

## 2. Dispatch the three review agents — once, in parallel, one message

Send `conventions-reviewer`, `reuse-reviewer` and `test-quality-reviewer` in a single
message. Give each the branch diff (committed plus
uncommitted work) and the changed file list.

**Exclude exploration stories** (paths: the verify file) from what you send. If the
diff holds ONLY those, skip the agents. Don't start any other subagent while the
reviewers run.

## 2b. Code-review pass — once, after all three return

Send one `general-purpose` agent the same diff and file list (exploration still
excluded). It loads the `code-reviewer` skill and reviews the diff against its three
checklists: `code_review_checklist.md`, `coding_standards.md`,
`common_antipatterns.md`. It reports blocking findings (bugs, security, broken error
handling) and advice, each with file and line. One round; its findings go into step 3.

The checklists are general practice. Where one disagrees with a rule in `CLAUDE.md`, a
skill or a spec, the repo rule wins and the finding becomes advice.

## 3. Reconcile conflicts — exactly one pass

Two blocking findings conflict when they target overlapping lines and prescribe
incompatible actions. Apply this precedence ONCE. Never re-dispatch an agent to
reconcile; never run a second pass:

1. A deterministic check (the verify file lists them) beats any agent finding: demote
   the agent's to advice.
2. A blocking finding beats an advisory one.
3. A more specific cited source beats a general one: a feature spec outranks a
   general principle in `CLAUDE.md`.

**If a conflict survives all three, STOP.** Record it in the report's conflicts,
awaiting the user, end your turn, and present: the file and lines, each position with
the document and rule it cites, what each would have you do, and your recommendation.
Implement neither side. Do not retry.

When the user rules, write the decision into its source of truth (`CLAUDE.md`, the
skill, the feature spec or the area file), never into memory, so the conflict
cannot recur.

## 3b. Fix the findings — no second review round

Fix every blocking finding (or explain why one does not apply). Run the verify command
again. **Do not re-dispatch the reviewers for the fixes**: list each in the report's
review fixes (finding, file, what changed). Re-dispatch only if a fix grew into new
behaviour the reviewers never saw, and then only that area's reviewer, on the new diff.

## 4. Browser evidence — test build only

Required when the diff touches UI. **Never a production build. Never the production
project.** The walk makes real writes, so the wrong project corrupts live data.

**A passing browser spec is the evidence when one covers the flow.** If the change adds
or updates a spec for the flow it touches, its run in 4c is the evidence: record it in
the report's browser section and skip the walk.

Otherwise walk it with the UI walker the setup file names. It has its own context, so
snapshots and screenshots never enter yours. Don't drive the browser from the main
thread.

Pre-flight, by you, before dispatching. Abort on any failure (exact names: the verify
file):

1. Confirm the runtime is not in production mode.
2. Read the app's database URL from the env file; extract the project ref.
3. Read the test, prod and retired refs from the same file (never hardcoded). Abort if
   the test or prod ref is missing, or the URL's ref is the prod or a retired ref.
   Abort on any ref but the test ref: fail closed. An unfamiliar ref is a reason to
   stop.
4. Start the walk dev server under the testbed lock, in the background. It waits while
   another worktree runs tests; watch for the boot banner. It must name the test
   environment with that ref. A mismatch: abort.

Dispatch the walker with: the base URL, the test ref, the login (test accounts: the
verify file), the flow as numbered steps with expected results, and the run folder. It
writes its evidence files there (`browser-walker.md`) and replies with a verdict. Any
failed step, console error or 4xx/5xx request is a finding. Stop the dev server after:
that frees the testbed lock.

## 4b. The API tests the branch reaches

Required when the diff touches the data path (paths: the verify file; unit tests alone
don't count). Run the setup file's branch API command. When it leaves out a test file
this branch added or changed, run that file once by hand and record it. Run it in the
background and read only the summary. Save the output in the run folder and record the
counts. Any failure is a finding: fix it, or, for a real bug outside this change, give
it its own card and mark the test known-failing (the testing skill).

**One test run on the machine at a time.** The test commands take the testbed lock
themselves and wait while another worktree runs. Run them in the background; the wait
costs nothing.

## 4c. The browser specs the change reaches

Required when the diff touches UI or a flow a spec covers:

- Run the spec folders for the areas the diff touches **once**. Run the whole suite
  only when shared code changed (both lists: the verify file).
- Run each spec file this change **adds or edits** a second time. New tests are where
  flakiness gets in.
- Run them in the background and read only the summary. Save it in the run folder.

## 5. Write the report

Fields: the verify file. `verdict` is `pass` only when every blocking finding is fixed
or explained, no conflict awaits the user, the browser evidence (when required) had no
failed step, console error or HTTP error, and the API and browser tests (when
required) had no failures.

`tree` is the tree command's output: the working directory's tree, which equals
`HEAD^{tree}` once exactly these changes are committed (the run folder is git-ignored).
Take it after the last edit. Any later edit (a spec or doc included) makes the report
stale: re-run the verify command, then update `tree` and `commit`. Not a new review
round.

## 6. Report to the user

State plainly what was verified, what the agents found (advice included: it does not
block but is worth knowing), and which flow was walked or which specs ran. If a test
file was modified, say so and why. Summaries for the Doc and PR body: `card-workflow`.

## Prune old runs

Delete run folders older than 14 days.
