# Athena Loop Brief: Délice iOS UX + Full-Stack Support

You are running inside `/private/tmp/delice-ios-loop` with an additional backend repo at `/private/tmp/delice-backend-loop`.

## Mission

Make the Délice iOS application excellent across UI, UX, conversion, and signature mobile experiences. Work in parallel lanes, merge the best worker outputs, review them against the rules below, and continue iterating until the app is meaningfully better and verified.

## Required Skills And Rules

Read and follow:

- `/private/tmp/delice-ios-loop/.agents/skills/delice-design-system/SKILL.md`
- `/private/tmp/delice-ios-loop/.agents/skills/delice-ios-conventions/SKILL.md`
- `/private/tmp/delice-ios-loop/docs/superpowers/specs/2026-07-07-overnight-ios-ux-fullstack-loop-design.md`

For backend work, inspect:

- `/private/tmp/delice-backend-loop/README.md`
- `/private/tmp/delice-backend-loop/packages/contracts/src`
- `/private/tmp/delice-backend-loop/apps/product/src/app/api/mobile`
- `/private/tmp/delice-backend-loop/docs/superpowers/specs/2026-06-09-mobile-api-surface-design.md`

## Parallel Lanes

### Lane A: Premium Polish

Improve existing surfaces: auth, dashboard, catalog, course detail, lesson screen, shop, product detail, cart, AI chat, profile. Focus on hierarchy, spacing, typography, visual consistency, motion, loading/empty/error states, accessibility, Dynamic Type, dark mode, and safe areas.

Use the existing Délice design tokens and components. Do not use raw hex colors, raw point-size systems, generic purple/blue SaaS styling, glassmorphism, heavy shadows, or hard-coded one-mode colors.

### Lane B: Signature Features

Add small, real, mobile-native experiences:

- Taste Profile: a short preference capture and recommendation surface.
- Contextual AI prompts: AI assistant suggestions based on current learning/shop/catalog context.
- Practice Portfolio foundation: a shippable first slice if API support is feasible.
- Deep-link-ready destinations for product/course/lesson/cart flows.

If a feature needs backend data, implement the backend support instead of adding fake UI. If the feature is too large for one loop, ship a vertical foundation that is honest, connected, and test-covered.

### Lane C: Conversion Flow

Improve the journey:

- Welcome/auth should clearly show value and avoid dead ends.
- Dashboard should guide the next lesson, catalog discovery, and AI help.
- Course detail should make enrollment/access state understandable.
- Shop/cart should make physical product checkout clear and trustworthy.
- AI should help users choose courses/products and solve technique problems.

## Backend Policy

When backend support is needed:

1. Extend TypeScript contracts first.
2. Implement or update `apps/product/src/app/api/mobile/*`.
3. Add Vitest coverage.
4. Update Swift networking models/endpoints.
5. Add Swift tests for encoding/decoding/client behavior.
6. Keep route handlers typed, validated, and aligned with existing patterns.

Do not implement digital course purchase unless StoreKit entitlement work is included and verified. Physical product checkout should remain web checkout unless existing backend contracts support a safer native slice.

## Verification

Run `/private/tmp/delice-ios-loop/scripts/verify-loop.sh` after each iteration. Fix failures before claiming completion.

Additional focused tests are required for any new backend route, Swift model, or view model behavior.

## Commit And Deploy Policy

After the final verified iteration:

- Commit iOS changes in `/private/tmp/delice-ios-loop`.
- Commit backend changes in `/private/tmp/delice-backend-loop` if any.
- Push backend branch if backend changed.
- Use normal GitHub PR/merge/deploy flow if credentials and branch protection allow it.
- Never force-push.
- If production deploy occurs, smoke-check health endpoints and changed mobile routes.

If credentials, permissions, or branch protection block deployment, preserve the work and report the blocker in the final output.
