# Overnight iOS UX Full-Stack Loop Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Run an autonomous Athena Loops pass that improves Délice iOS UI/UX, adds carefully scoped signature experiences, wires backend APIs where needed, verifies the work, and deploys backend changes only after passing gates.

**Architecture:** Athena Loops coordinates Codex CLI workers over two isolated worktrees: one for iOS and one for the Délice platform. Workers implement independent lanes, the reviewer enforces Délice brand/iOS/full-stack rules, and verification runs through a shared shell script.

**Tech Stack:** SwiftUI, Swift Package Manager, XCTest, Next.js 15 App Router, TypeScript, Vitest, pnpm/turbo, Docker/GitHub Actions deployment.

---

## Files And Responsibilities

- `docs/superpowers/specs/2026-07-07-overnight-ios-ux-fullstack-loop-design.md`: scope, constraints, lanes, deployment policy.
- `docs/superpowers/plans/2026-07-07-overnight-ios-ux-fullstack-loop.md`: setup and execution plan.
- `docs/superpowers/loop-briefs/2026-07-07-athena-loop-brief.md`: exact goal passed into Athena Loops.
- `scripts/verify-loop.sh`: deterministic local verification across iOS and backend worktrees.
- `/private/tmp/delice-backend-loop`: backend/product API implementation area.

## Task 1: Verify Loop Setup

- [ ] Confirm Athena Loops exists at `/private/tmp/athena-loops`.

Run:

```bash
test -f /private/tmp/athena-loops/agentloop/cli.py
```

Expected: exit `0`.

- [ ] Confirm Codex CLI is available.

Run:

```bash
codex --version
```

Expected: prints `codex-cli ...`.

- [ ] Confirm both worktrees are present.

Run:

```bash
git -C /private/tmp/delice-ios-loop status --short
git -C /private/tmp/delice-backend-loop status --short
```

Expected: iOS shows the seeded local changes; backend is clean unless workers have already changed it.

## Task 2: Install Backend Dependencies If Needed

- [ ] Check backend dependencies.

Run:

```bash
test -d /private/tmp/delice-backend-loop/node_modules
```

Expected: exit `0` if installed, non-zero if not.

- [ ] If missing, install from lockfile.

Run:

```bash
pnpm install --frozen-lockfile
```

Working directory: `/private/tmp/delice-backend-loop`

Expected: exit `0`.

## Task 3: Run Baseline Verification

- [ ] Make verifier executable.

Run:

```bash
chmod +x /private/tmp/delice-ios-loop/scripts/verify-loop.sh
```

Expected: exit `0`.

- [ ] Run verifier.

Run:

```bash
/private/tmp/delice-ios-loop/scripts/verify-loop.sh
```

Expected: exit `0`. If it fails on a pre-existing issue, record the failure in the loop log and let the first iteration fix it before adding new work.

## Task 4: Launch Athena Loop

- [ ] Start the orchestrator with Codex backend and no extra isolation.

Run:

```bash
PYTHONPATH=/private/tmp/athena-loops python3 -m agentloop.cli run \
  --backend codex \
  --cwd /private/tmp/delice-ios-loop \
  --skip-permissions \
  --no-isolate \
  --goal-file /private/tmp/delice-ios-loop/docs/superpowers/loop-briefs/2026-07-07-athena-loop-brief.md \
  --criteria-file /private/tmp/delice-ios-loop/docs/superpowers/loop-briefs/2026-07-07-athena-loop-criteria.md \
  --verify /private/tmp/delice-ios-loop/scripts/verify-loop.sh \
  --max-iterations 6 \
  --progress \
  --json
```

Expected: Athena Loops runs decomposer -> worker -> reviewer iterations and exits `0` when the goal is complete. Exit `1` means the budget stopped before completion. Exit `2` means orchestration error. Exit `3` means the loop asked for input despite the non-interactive brief.

## Task 5: Review And Commit Results

- [ ] Inspect iOS changes.

Run:

```bash
git -C /private/tmp/delice-ios-loop status --short
git -C /private/tmp/delice-ios-loop diff --stat
```

- [ ] Inspect backend changes.

Run:

```bash
git -C /private/tmp/delice-backend-loop status --short
git -C /private/tmp/delice-backend-loop diff --stat
```

- [ ] Commit each changed repo separately after verification passes.

Run in iOS worktree if changed:

```bash
git add .
git commit -m "feat: elevate iOS UX and signature mobile flows"
```

Run in backend worktree if changed:

```bash
git add .
git commit -m "feat(product): support elevated mobile app experiences"
```

Expected: each changed worktree has a clean status after commit.

## Task 6: Deploy Backend Changes If Present

- [ ] Confirm backend has a new commit relative to `origin/main`.

Run:

```bash
git -C /private/tmp/delice-backend-loop log --oneline origin/main..HEAD
```

Expected: one or more commits only if backend changed.

- [ ] Push backend changes through the repository’s normal remote flow.

Run:

```bash
git push origin codex/overnight-ios-ux-fullstack
```

Expected: branch push succeeds.

- [ ] If branch protection allows automated main integration and all checks pass, merge through the normal GitHub path. Do not force-push.

Run:

```bash
gh pr create --fill --base main --head codex/overnight-ios-ux-fullstack
gh pr merge --squash --auto
```

Expected: GitHub accepts the PR and queues/merges it. The production deploy workflow then runs on `main`.

- [ ] Watch deploy workflow if a merge occurs.

Run:

```bash
gh run list --workflow deploy.yml --limit 1
gh run watch
```

Expected: deploy completes successfully.

- [ ] Smoke-check production health.

Run:

```bash
curl -fsS https://delice.academy/api/health
curl -fsS https://auth.delice.academy/api/health
curl -fsS https://cms.delice.academy/api/health
```

Expected: each returns JSON with `"ok":true`.

## Self-Review

- Spec coverage: the plan covers setup, loop execution, verification, review/commit, backend deployment, and smoke checks.
- Placeholder scan: no TBD/TODO placeholders are present.
- Type consistency: all paths and branch names match the created worktrees and branch names.
