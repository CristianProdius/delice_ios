# Overnight iOS UX Full-Stack Loop Design

## Goal

Run an autonomous, multi-worker loop that makes the Délice iOS app feel premium, distinctive, and conversion-ready across the existing learning, catalog, shop, AI, auth, and profile surfaces. If an app feature needs backend support, implement the backend/API contract in the Délice platform repo and connect the iOS client to it.

## Repositories

- iOS app worktree: `/private/tmp/delice-ios-loop`
- Délice platform/backend worktree: `/private/tmp/delice-backend-loop`
- Orchestrator: `/private/tmp/athena-loops`

Both app worktrees are isolated from the user’s original dirty checkouts. The iOS worktree is seeded from the current dirty iOS checkout so the loop builds on the latest local UI work without committing it in the original repo.

## Product Lanes

### Lane A: Premium Polish

Improve the existing screens first. This lane owns layout, hierarchy, brand consistency, loading/empty/error states, accessibility, dark mode, Dynamic Type, safe areas, and motion. The worker must use `DeliceColors`, `DeliceTypography`, `DeliceSpacing`, `DeliceRadius`, `DeliceButtonStyle`, `DeliceCard`, `PageHeader`, `HeaderIconButton`, `ProgressRing`, and the local Délice skill rules instead of raw values or generic styling.

Target surfaces:

- Welcome, login, register, Google/Apple auth entry points.
- Learning dashboard, continue-learning, enrolled course rows, stats, notifications.
- Catalog grid, filters, course detail hero, curriculum and lesson entry points.
- Lesson screen, video/quiz flow, next lesson affordance, locked lesson state.
- Shop grid, product cards, product detail, cart, checkout handoff.
- AI assistant card and chat surface.
- Profile, language/appearance controls, account/support/legal sections.

### Lane B: Signature Features

Add a small number of high-impact features that are real enough to ship and not fake UI. Prefer features with a clear mobile advantage and staged backend support:

- Taste Profile: a short preference capture flow used to personalize product/course suggestions.
- Chef/Tutor context: improve the AI assistant with suggested prompts from the current lesson/course/shop context.
- Practice Portfolio foundation: a native mobile surface for saved practice work, backed by API contracts if upload/storage already exists or by a backend slice if needed.
- Deep-link ready destinations: exact lesson, product, course, and cart paths exposed through app state and backend URLs where relevant.

Do not add unsupported “pretend” purchase/enrollment flows. Digital course purchase remains gated until StoreKit entitlement work exists. Physical product checkout can continue to hand off to `delice.academy/checkout`.

### Lane C: Conversion Flow

Reduce dead ends and clarify the user journey:

- Logged-out: welcome -> sign in/register -> value preview without broken CTAs.
- Learning: dashboard -> course detail -> lesson -> progress/quiz -> next lesson.
- Catalog: filters/search -> course detail -> clear next action based on enrollment.
- Shop: product discovery -> detail -> cart -> web checkout handoff.
- AI: assistant entry points should help users choose courses, troubleshoot techniques, and discover relevant products without feeling bolted on.

## Backend/API Policy

When an iOS feature needs unsupported data:

1. Inspect existing API routes in `/private/tmp/delice-backend-loop/apps/product/src/app/api/mobile`.
2. Inspect shared contracts in `/private/tmp/delice-backend-loop/packages/contracts/src`.
3. Extend contracts first when a new DTO or request/response shape is needed.
4. Add or update route handlers under `apps/product/src/app/api/mobile`.
5. Add Vitest coverage for route behavior and serialization.
6. Update iOS `Networking` endpoint/model code.
7. Add iOS tests for encoding/decoding/client behavior.

Backend changes must follow feature-first boundaries and existing Next.js App Router patterns. Controllers/routes must validate inputs, return consistent status codes, and avoid leaking internal errors.

## Automation Shape

Use Athena Loops as an orchestrator-worker-reviewer harness. The loop should decompose the work into parallel subgoals, fan them out to Codex CLI workers, aggregate changes, run the verification script, review against this spec and the Délice skills, then continue until the goal is complete or the iteration budget is exhausted.

The loop must prefer incremental, shippable slices over a giant rewrite. Each iteration should leave the worktrees in a buildable state or make the failure explicit in the run log.

## Verification Gates

The loop must run:

- `/private/tmp/delice-ios-loop/scripts/verify-loop.sh`
- Additional focused tests for any newly added backend route or iOS model/view model.
- A final git status and diff review before deployment.

The verifier checks iOS Swift package tests plus backend type/tests for mobile API surfaces. If the backend dependency install is missing, the verifier may run `pnpm install --frozen-lockfile` once inside the backend worktree.

## Deployment Policy

The user requested an automatic loop with no manual production approval. The deploy path is still conditional:

- Only deploy backend/product changes after local verification passes.
- Use the repository’s existing production deploy path. The documented production deploy is `.github/workflows/deploy.yml`, triggered by a push to `main`.
- Never force-push. Never overwrite `main`. If production deployment is performed, it must be through a normal fast-forward or merge path that preserves `origin/main`.
- After deploy, smoke-check production health endpoints and any changed mobile routes.

If credentials, branch protection, or sandbox restrictions prevent production deployment, the loop must stop with a clear blocked status and preserve all commits/patches in the worktrees.

## Non-Goals

- No broad design-language replacement.
- No fake paid digital course checkout.
- No UIKit rewrite, storyboard work, SnapKit, or raw CSS-like styling in SwiftUI.
- No unreviewed destructive server action, database reset, or force push.
- No hidden removal of user work from the original checkouts.
