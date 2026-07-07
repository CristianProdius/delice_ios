# Athena Loop Success Criteria

The loop is successful only if all of the following are true:

- The iOS app has visible improvements in all three lanes: premium polish, signature mobile features, and conversion flow.
- The implementation follows the Délice design system and iOS conventions skills.
- No fake backend-dependent feature is shipped; unsupported data is backed by real API work or deferred with an honest UI state.
- Any backend/API changes include contracts, route implementation, and tests.
- Any Swift networking/model changes include tests.
- `/private/tmp/delice-ios-loop/scripts/verify-loop.sh` exits `0`.
- The worktrees contain reviewable commits or reviewable diffs with clear file boundaries.
- Backend deployment is attempted only after verification passes and only through non-force normal Git/GitHub deployment paths.
- If deployment cannot complete due permissions, credentials, branch protection, or sandbox limits, the run reports that exact blocker and leaves the work preserved.
