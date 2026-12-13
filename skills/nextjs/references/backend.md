# Next.js: backend

Read with `backend-core`. Paths and package names: the app's backend area file.

## Data access

- App Router, TypeScript strict; Route Handlers and Server Actions.
- Prefer Server Components and Server Actions for data access and primary loads. Client components only for interactive or real-time UI.
- Server Components call services directly, with no API layer. Client components go through the client call chain.
- The query provider wraps the app in the root layout.

## Route handlers

- One `route.ts` per API path; it imports its request/response schemas from the contracts.
- Shape: `try` → entity auth → `await req.json()` → `safeParse` (400 `BAD_REQUEST` with the flattened issues on failure) → service call with a typed result → `NextResponse.json(result, { status })`; `catch (e) { return handleError(e) }`. Use the app's names for the auth helper and error handler.
- Read a JSON body with a plain `await req.json()` inside the route's `try`, so a body that is not JSON (`SyntaxError`) reaches the handler as a 400.
- Read a form body through the app's form reader, never a bare `req.formData()`, so a body that is not a form is a 400.
- Dynamic params arrive as a promise: `{ params }: { params: Promise<{ id: string }> }`, then `await params`.
- OpenAPI JSDoc (`@tag`, `@security`, `@response`) on each handler lets the generator scan `app/api/**/route.ts` and emit the spec.

## Server-only modules

- A package's server entry carries the `server-only` marker. It pulls in the Supabase SSR client and `next/headers`, so only the Next.js app may import it.
- Every workspace package the app imports is listed in `next.config.ts` `transpilePackages`.
