---
name: testing
description: Generic test rules - kinds of test, where each lives, API tests against the test environment, browser specs, budgets, selection, test data. Load whenever you write, move, review or run any test, with the app's testing area file.
---

# Tests

Also load the stack skills the setup file (`.claude/rules/project-setup.md`)
names (`nextjs`, `supabase`): their `references/testing.md` hold the stack's
rules. Then read the app's testing area file the setup file names (in hotel-app:
`.claude/app-rules/testing.md`). It holds every path, name, command, cap and
fixture this skill leaves open. When a value is missing there, ask.

This skill owns the test folder structure. The backend skill owns the source
tree, the UI skill owns components; CLAUDE.md, the setup file and READMEs link
here instead of repeating it.

## Where each kind of test lives

| Kind       | Where (layout standard)                       | Proves                                               |
| ---------- | --------------------------------------------- | ---------------------------------------------------- |
| Unit       | `__tests__/` beside the code it tests         | one unit's behaviour, with mocks                     |
| API        | the app root's `api-tests/<module>/`          | real route handlers on the test environment, signed in as a role, nothing mocked |
| Database   | with the scripts that run them                | what the database allows and computes, each case rolled back |
| Browser    | the app root's `e2e/<area>/`                  | one user flow through the real app, as the role that does it |
| Tooling    | beside the scripts (gate code, locks)         | the repo's own tools, with the script runtime's test runner |
| Harness    | the API harness's selftest folder             | the harness itself: no database, hand-written fakes, no mocking library |

Names and commands for each: the area file.

- A file that helps tests but is not one stays next to them and has no `.test.`
  in its name: unit fixtures, the API harness, browser support, screen helpers
  and an area's shared steps.
- Only unit tests count toward the diff-coverage bar. API, database and browser
  tests and their harnesses sit outside the source tree, so they are
  type-checked and linted but not coverage-gated.

## Unit tests

- Every unit test sits in a `__tests__/` folder beside the code; the runner's
  include globs collect nothing else.
- One test file per unit (one for a route, one for a hook). Several units of
  one kind in one folder: `<what>-<kind>.test`.
- Focused and skipped tests are lint errors: they silently drop tests from
  every run. Use the runner's todo for a test not written yet.
- Mocking rules for workspace packages are in the backend skill. Code that logs
  mocks the logger module and asserts the calls.

## API tests

A test imports the real route module and calls its handler as one request.
Only the framework's request plumbing is swapped (the stack file names it);
the service, repository, access rules, triggers and database are real.
Mocking, spying and stubbing globals or env are lint errors in `api-tests/`.
Catalogue, role tests, known bugs, how to add one and the rules:
`references/api-tests.md`.

## Database checks

A script runs a SQL file against the test environment, guarded so it refuses
any other URL. Each case that writes runs inside a transaction that rolls
back, acts as a user where access matters, and prints one `PASS`/`FAIL` line.
Any failure exits non-zero. How on the database: the stack file.

## Browser tests

The browser runner clicks through the real app on a local dev server against
the test environment, one flow per spec, as the role that does it. One command
runs everything with no agent: one line per test, a non-zero exit on any
failure, and a screenshot and trace per failure. Rules:
`references/browser-tests.md`.

## The test budget

API tests check what the app does. Roles are tested once each, apart from the
features: m role tests + n feature tests, not m × n.

- Parts: role tests (one per actor), business tests (each as the one actor it
  needs), known-bug tests (one per open bug card), catalogue completeness and
  browser tests. Counts and the cap: the area file.
- The budget command counts every API and browser test in list mode (no setup,
  no sign-in, the test environment never touched), prints the parts and fails
  above the cap. The gate runs it when a test file changes; the weekly run
  starts with it.
- No role loop in a feature test: a loop or table over actor keys fails a
  selftest. The area file names the exceptions.
- No generated checks: no per-route sign-in, other-org, foreign-id, input or
  role-matrix tests. Another org is refused at the area level, by the role
  tests.

## What runs when

| When                              | What                                                           |
| --------------------------------- | -------------------------------------------------------------- |
| While working                     | the core set plus what the uncommitted diff reaches, capped    |
| Before a PR (`verify-change`)     | the core set plus what the branch reaches since main, capped   |
| By hand                           | all API tests; the harness selftests alone                     |
| Weekly, and by hand               | the budget, then every API test                                |
| Any time (no database)            | the budget count                                               |

- The weekly run uses a fresh checkout of main: the budget first (over the cap,
  the tests don't run), then every API test. It writes a dated report and
  notifies.
- The gate and the Stop hook never run API or browser tests: they take minutes
  and need the test environment. They do run the budget count. `verify-change`
  runs the branch's API tests once, before the PR, when the diff touches the
  data path. A migration must be on the test environment before its API tests
  can pass.

Which files a change runs (the first line of a run prints the choice and why;
a list flag prints it without running):

- Always the core set: the money, stock and completeness checks that must never
  break. Other money and stock files run when a change reaches them, and weekly.
- A changed app or package file adds the test files whose imports reach it. A
  package file reaches a test only through the names it actually uses, so one
  service does not reach every test through a registry.
- A migration adds the tests of each schema its SQL names, and the role tests.
- A harness file adds what it reaches when that is small; a broader one runs
  the core set only and the weekly run covers the rest.
- A run-wide file (setup, selector, counter, config, manifest, lockfile,
  selftests) adds nothing beyond the core set.
- **A cap per run.** The runner counts each chosen file's tests in list mode,
  keeps the core set, then adds reached files smallest first while the total
  fits. It prints the fit and the files left out. More than the cap ran is a
  failure. A change that leaves out its own new test file runs it by hand once.

## Runs and the testbed

- Only one browser or API run on the machine at a time: runs clash on ports,
  memory and shared test users. Both run under the testbed lock; a second run
  waits for the first.
- The test environment down, its env file missing or a non-test URL: the run
  fails with the reason. Never skip.
- A real bug the suite finds gets its own card; its test is an expected failure
  titled `[bug #NN]` until the fix ships.
