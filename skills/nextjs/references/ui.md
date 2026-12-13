# Next.js UI

For a Next.js App Router + Tailwind + shadcn/ui app. Read with `frontend-core`
and the app's UI area file.

## Code style

- TypeScript strict. Modern React and Next.js: Server Components, async/await,
  no legacy APIs.
- An `_`-prefixed folder under `app/` is route-private (Next never routes it).

## shadcn building blocks

- shadcn primitives live in `src/components/ui/`, managed by the shadcn CLI.
  They are building blocks for the wrappers only.
- Reuse step 2 is the [shadcn library](https://ui.shadcn.com/docs/components):
  `npx shadcn@latest add <component>`, then a wrapper in
  `src/components/<component>/`.
- Wrapper-first means reading the shadcn docs for each sub-pattern (Skeleton →
  SkeletonForm / SkeletonTable / SkeletonCard).
- Native patterns map to shadcn: confirm → **AlertDialog**; date input →
  **DatePicker** (Popover + Calendar); alert → **toast** (sonner) or
  **Alert**; prompt → **Dialog** with a form input; loading → **Skeleton**;
  drawer → **Sheet**.
- Radix (under shadcn) forbids `''` as a Select item value, so an "All …" /
  "Any …" option is a sentinel mapped to `undefined`.
- A link-form Button renders `next/link`.

## Tailwind and theme

- No Tailwind palette classes in app code (`text-red-600`, `bg-green-500`,
  `bg-amber-50`) and no arbitrary sizes (`text-[11px]`).
- Theme tokens are CSS variables in `src/app/globals.css`, exposed as
  utilities through `@theme inline` (`text-destructive`, `bg-success`).
- Opacity modifiers on tokens are fine: `bg-destructive/10`,
  `border-warning/30`, `text-link/80`.
- `src/components/ui/` may use raw values; app code may not.
- Load fonts with `next/font/google` in the root `layout.tsx`.

## Forms

- shadcn forms use **react-hook-form** with `zodResolver` from
  `@hookform/resolvers/zod`.
- Use `Controller` for controlled components (Checkbox, Select).

## Storybook

- Stories are CSF3: `satisfies Meta<typeof Component>`.
- Import `Meta` / `StoryObj` from `@storybook/nextjs-vite`, not
  `@storybook/react` (lint: `storybook/no-renderer-packages`).
- Name an exploration variant file `flow.tsx`, never `page.tsx` (Next would
  route it).
