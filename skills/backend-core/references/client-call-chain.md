# Client call chain

Read with `backend-core`. Paths and file names: the app's backend area file.

Client components never call `fetch()` directly:

```text
hook (use-{domain}) → call function ({domain} api) → endpoint constant
```

- **Endpoint constants**: an `ApiEndpoint` shape `{ path, method, retries, staleTime }`; an `ApiError` class mirroring the server envelope `{ error: { code, message, details? } }`; one named const per endpoint (`CREATE_HOTEL`); path params as `:paramName`.
- **Call functions**: one async function per endpoint; path and method from the constant; request/response types from the contracts; data cleaning (strip empty strings for optional validators); throw `ApiError` on non-OK.
- **Query hooks** (TanStack Query): a query-key factory (`keys.all`, `keys.lists()`, `keys.detail(id)`); queries read `staleTime`/`retries` from the constant; mutations invalidate on success and declare the event they log in `meta`; the error type is `ApiError`.
- A new API domain gets all three files.
- Form components are pure presentation (`onSubmit` + validation). Page or container components run mutations through hooks and handle navigation and errors. Prefer `mutation.mutate(data, { onSuccess, onError })`.
- Use query hooks for interactive views (dashboards, search, live availability), polling, and optimistic updates. Query keys encode the entity id, date range and status. Validate response data with its schema before trusting it in a complex client flow.
