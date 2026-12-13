# Next.js testing

Read with `testing`. Paths and commands: the app's testing area file.

## Vitest

- Unit tests run in Vitest with jsdom. The `include` globs collect only
  `src/**/__tests__/**/*.test.ts(x)`.
- `it.only`, `describe.only`, `it.skip` (and the `test.` forms) are ESLint
  errors. Use `it.todo('…')`.
- API tests have their own Vitest config: node environment; projects `api` and
  `api-serial` (the test environment) and `selftest` (no database). A list-mode
  env var swaps global setup for a stand-in, so counting touches nothing.
- Serial files (`*.serial.api.test.ts`) are the `api-serial` project: it runs
  after the others (`sequence.groupOrder`), one file at a time
  (`fileParallelism: false`). The config caps files and tests in flight.

## Route handlers

- Import the route module statically
  (`import * as route from '@/app/api/v1/…/route'`) and call its handler as
  one request.
- Swap only Next's request plumbing: `next/headers` (a stand-in giving one
  `Headers` per call) and `server-only`. A harness selftest pins the list.
- `vi.mock`, `vi.spyOn`, `vi.stubGlobal` and `vi.stubEnv` are lint errors
  under `api-tests/`.
- Harness code shared with Playwright never imports Vitest.

## Playwright

- `webServer` starts `next dev` on a fixed port; never reuse a server found on
  it. Projects per device (a phone, a desktop) and a `setup` project that
  warms up screens signed in.
- `forbidOnly` is on, retries are 0.
- Playwright loads TypeScript as CommonJS: nothing it imports may use
  `import.meta`.
- Import from `playwright/test` (the installed `playwright` package). Adding
  `@playwright/test` makes pnpm keep a second copy of `next`, which breaks
  `tsc` on `NextRequest`.
- Locators: `getByRole` with the name, then `getByLabel`, then `getByText`;
  `getByPlaceholder` only as the commented fallback. No bare `.first()`.
- Never `waitForTimeout`. Use web-first assertions (`toBeVisible`,
  `toHaveURL`, `toHaveCount`).
- Another role: `test.use({ role: '<role>' })` in a `test.describe` named for
  it. Steps: `test.step('…')`. Known bug: `test.fail()`. Notes:
  `test.info().annotations`, never `console.*`.
- Run a new spec with `--repeat-each=2`. Count with `playwright test --list`
  (no server, no setup). Watch with `--ui`; read failures with
  `playwright show-report` (traces).
