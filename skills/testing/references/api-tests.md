# API tests

Paths, helper names, actors and fixtures: the area file.

## The harness

Shared setup sits in the harness folder, with its own selftests. Global setup
runs: guard (test environment only, fail closed) → health check → sweep →
pool → create the run's world → keep signed in → teardown. List mode swaps it
for a stand-in with placeholder ids, no sign-in and no database, so tests can
be counted. Fixtures keep a ledger of every created id; teardown deletes in FK
order, users last.

## The catalogue and the role tests

Every route handler has one entry in the catalogue. A completeness test fails
when a handler has none, an entry names a handler that is gone, or one handler
has two. An entry says:

- its access: what the code checks, read from the route and its service, never
  from the docs comment;
- its scope, the statically imported route module, method, route and response
  schema (none for files, images and 204s);
- `build(make)`: a request an allowed caller gets a 2xx for, on the first org's
  entity. It runs again for every call, so a write makes fresh rows each time;
  a read may share rows through a once-per-key helper; a write to a row every
  file shares sends back the values it already has; a route that would break
  the shared world builds on a fresh entity of its own; user and role routes
  change only throwaway users, never an actor.

A role area groups catalogue areas that share permissions and names one probe
entry, a read route: the role test checks who may read each area, not every
write in it. Each actor's one test calls the probe of every role area on its
side and compares each answer with the expected verdict: a super admin is
allowed; an entity's member is allowed when the access grants their role, else
`forbidden` (exactly 403); another org, another outlet of the same org and an
outsider are `refused` (403 or 404). It checks every area before it fails and
lists each wrong one. A selftest fails when a probe is not a real entry of its
own area and side, or a catalogue area belongs to no role area (or two) on a
side.

A new route: add its entry to its area's catalogue file (the completeness test
names the missing handler), and add request builders if it needs new rows. A
new catalogue area goes in one role area per side. A new route adds no test; a
new feature adds its business tests.

## Known bugs

A known bug gets one test in its area's bugs file. It looks the entry up when
the file loads (a wrong name fails the file rather than passing an expected
failure), builds the call with the entry's builder (or by hand when a malformed
path id is the point, so no rows are made), changes what shows the bug, sends
it and asserts the right answer as an expected failure titled `[bug #NN]`. The
fix turns it into a plain test, or moves it to a business test that checks
more. A leak bug, where a caller who should be refused gets 200 and an empty
list, is the exception: an expected failure would also pass if rows leaked, so
its test is a plain test asserting today's answer, titled
`[bug #NN: today's behaviour]`; the fix flips it to assert the refusal. The
entry's `BUG #NN` comment says which test pins it.

## Add an API test

1. Pick the folder of the route's module. A flow across modules lives with the
   route it starts from.
2. Name it per the area file. If it rewrites rows another file reads, give it
   the serial name (see Rules).
3. Import the route module statically, so the selector can trace a changed file
   to this test.
4. Read ids from the run's world and call the handler as an actor.
5. Assert with the harness's status, error and contract helpers (against the
   shared response schema); their failures name the route, the caller, the
   expected and the actual result. For a request schema's 400, read the
   field's messages through the harness.
6. Need another role? Add it to the actors list; its pool user is made on the
   next run and kept after it.
7. Checking what the database itself allows (an access policy, a column guard)?
   Call it directly as the actor, and read back as admin to show nothing
   changed. How: the stack file.

## Rules

- A test creates what it needs inside this run's organizations, never touches
  other rows, and never asserts a global count (a super admin sees the whole
  test environment): filter lists to the run's ids.
- Files run in parallel up to a set capacity. A file that deletes or rewrites
  rows other files read must not overlap them: give it the serial name. Serial
  files run after every other API test, one at a time. Prefer rows of its own;
  serial is for shared fixtures it can't avoid.
- A test whose writes would move what another file counts (an invoice counter,
  a day's sales) uses the second org's entities and actors. The first org's
  counters are never still, so a test that counts them there is serial.
- Everything a run creates is tagged: entity names and throwaway users carry
  the run id, and the run id starts with the suite. The sweeper deletes only
  tagged rows older than a set age, so parallel runs from other worktrees and
  suites are safe.
- The actors are pool users, kept across runs and shared by both suites: never
  in a ledger, never swept. Each run resets one to a blank state and adds its
  own memberships; teardown removes them with the run's entities. Two runs at
  once would share them, which the testbed lock prevents. A test that changes a
  user's account (password, email, deletion) uses a throwaway user.
- The harness's env guard and fixtures are shared with the browser tests: keep
  them free of test-runner imports. The env guard is the one place app test
  code imports the repo scripts' project guard; don't copy it.
- Logins are saved outside git and reused across runs and suites: a run renews
  a saved login, and signs in only when none works, through the machine's rate
  guard (it waits rather than fails). The run's first lines say how many were
  reused, renewed and signed in. Never sign in inside a test: take the token
  from the harness.
- Leftovers from crashed runs can break creates. Count them first (read-only),
  tear them down with the suite's teardown, then rerun. Don't spend reruns or
  rewrite tests while they're there.
