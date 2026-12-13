# Supabase testing

Read with `testing`. Project names, paths and commands: the app's testing area
file.

## SQL / RPC checks

- Plain Node + `psql` against the test project. A `<name>.test.mjs` runs
  `<name>.sql` through a shared runner that first asserts the URL is the test
  project's, and exits 1 on any failure.
- Each case that writes runs inside `BEGIN … ROLLBACK`. A case acts as a user
  by setting `request.jwt.claims`. One `PASS`/`FAIL` line per case.

## RLS and column guards

To check what the database itself allows, call the Data API with a client
signed in as the actor, then read back with the service-role client to show
nothing changed.

## Auth sessions

- Supabase allows about 30 sign-ins per 5 minutes per IP, shared by every run
  on the machine. Save logins and reuse them; keep the machine's rate guard
  below that limit.
- A browser starts signed in from a saved login written as `@supabase/ssr`'s
  auth cookies (cookie name, `base64-` value, chunks).
- Test actors are kept auth users; a run resets their memberships, not their
  accounts.

## Test data

- The service role and a super admin see the whole test project: never assert
  a global count.
- Teardown deletes in FK order, auth users last, and deletes the run's Storage
  uploads (org, entity and user folders).
- A table whose triggers refuse deletes (an append-only ledger) is cleared for
  the run only with triggers off, on the test project only, through `psql`.
  Never delete its rows anywhere else.
- A migration must be pushed to the test project before its tests can pass.
