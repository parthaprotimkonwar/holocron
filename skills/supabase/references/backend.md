# Supabase: backend

Read with `backend-core`. Schemas, buckets, commands and file paths: the app's
backend area file.

## Clients and auth

- All queries go through the Data API (PostgREST via `@supabase/supabase-js`). Schema lives in `supabase/migrations/*.sql`.
- Auth uses cookie sessions via `@supabase/ssr`. Storage holds the app's files.
- Repositories create the server client per method call. Client factories sit on their own subpath so tests can mock them alone.
- The service-role (admin) client bypasses RLS. Use it only in named methods (suffix them, e.g. `…AsServiceRole`) and only after the service has run its own permission checks.

## Schema qualification

- Every call names its schema. There is no `public.*` fallback; `public` is for Supabase internals.
  - Reads: `supabase.schema('<module>').from('<table>').select(...)`
  - RPCs: `supabase.schema('<module>').rpc('<fn>', ...)`
  - Types: `Database['<module>']['Tables']['<table>']['Row']`, `Database['<module>']['Functions']['<fn>']`
  - **Never** `.from(...)` or `.rpc(...)` without `.schema('X')`.
- Database functions reference tables by module schema (`<module>.<table>`), never `public.*`.
- Every module schema is listed under "Exposed schemas" (Dashboard → Settings → API). Add a new schema there before app code calls into it.
- PostgREST embeds across schemas are unreliable. For data from two schemas, use the two-query pattern: fetch the parent rows, batch-fetch related rows by id, merge in TypeScript.

## Repository mechanics

- Unwrap `{ data, error }`; throw the repository error with `error.code`, `error.message`, `error.details`.
- `.single()` with no row returns `PGRST116`: return `null` for a get-by-id.
- Pagination: `.select('*', { count: 'exact' })` (or `.rpc(fn, args, { count: 'exact' })`), a stable order, `.range(from, to)`. A range past the last row answers **416 / `PGRST103`**: handle it (return `null`, let the service clamp the page).
- Postgres `22P02` (a value that can't be cast, e.g. a non-uuid id) and `22003` (numeric overflow) are caller errors: the error handler maps them to 400 and logs a warning.

## Migrations and types

- Migrations are forward-only SQL under `supabase/migrations/`. Apply them only through the app's wrapper, never bare `supabase db push`.
- Generated types come from `supabase gen types typescript`. Update them after every schema change (the area file says whether to regenerate or hand-edit).
- RLS policies handle row-level isolation.

## Storage

- A column that points at a file in a public bucket stores the bucket-relative object path (with its `?v=` cache-buster), never a URL with the project host.
- The repository that owns the table maps reads to URLs and writes back to paths. Services write paths and hand the Storage API the object path.
