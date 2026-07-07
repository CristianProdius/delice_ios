---
name: delice-ios-conventions
description: Use whenever building or modifying any SwiftUI screen, navigation, tab, sheet, list, or control in the Délice iOS app — for platform correctness rather than brand look. Covers Apple HIG essentials adapted to this app's pure-SwiftUI stack: touch targets, safe areas, Dynamic Type, Dark Mode, VoiceOver/accessibility, reduce-motion, and navigation patterns (NavigationStack, the custom FlatTabBar, system back gesture). Pair with delice-design-system, which owns the brand palette/type/components — this skill owns "is it correct iOS"; that one owns "does it look like Délice."
---

# Délice iOS Conventions

Platform-correctness rules for the Délice app. Distilled from the Apple HIG (via MiniMax-AI's `ios-application-dev`, MIT) and **pruned to this app's reality**: Délice is **pure SwiftUI** in SPM packages — there is **no UIKit, no SnapKit, no Storyboards, no Metal**. Ignore any generic iOS advice that reaches for `UICollectionViewCompositionalLayout`, `DiffableDataSource`, SnapKit constraints, or `CAShapeLayer`; the SwiftUI equivalent is always the right call here.

**Division of labor:** this skill = *correct iOS behavior* (sizing, accessibility, navigation, adaptivity). `delice-design-system` = *brand* (colors, Playfair/Inter type, components, voice). When a rule here mentions a color or font, defer to `delice-design-system` tokens for the actual value.

## Layout & sizing

- **Touch targets ≥ 44×44pt.** Any tappable control needs a 44pt hit area even if the glyph is smaller — use `.frame(minWidth: 44, minHeight: 44)` or `.contentShape(Rectangle())` to extend it. ⚠️ Known debt: `HeaderIconButton` renders a 34pt circle; keep its *visual* size but ensure the tappable area is padded to 44pt when you touch it.
- **Respect safe areas.** Never hard-code status-bar/home-indicator insets. For bottom-pinned chrome use `.safeAreaInset(.bottom)` — this is how `FlatTabBar` attaches (see `App/Delice/Tabs/`). Do **not** reintroduce fixed-height `Color` spacers to fake the inset.
- **8pt spacing grid.** Use `DeliceSpacing` rungs (4/8/12/16/24/32); don't sprinkle literal paddings.
- **Adapt across devices.** Must look right iPhone SE → Pro Max. Prefer flexible stacks, `ViewThatFits`, and `GeometryReader` only when necessary; avoid fixed widths that clip on small screens.

## Typography & Dynamic Type

- The brand fonts already scale: `DeliceTypography` builds every `Font.custom(...)` with `relativeTo:`, so text honors the user's Dynamic Type setting. **Keep using the `DeliceTypography` accessors** — never `.font(.system(size:))`, which sidesteps the brand and the scale.
- **Don't defeat scaling with rigid layouts.** A `lineLimit(1)` title (e.g. `PageHeader`) truncates at large accessibility sizes — allow wrapping, or add `.minimumScaleFactor(0.8)`, where space is tight. Test at the largest accessibility text size before calling a screen done.
- Minimum readable size ~11pt (the eyebrow rung) — don't go below it.

## Color & Dark Mode

- Délice ships **light and dark**. Use the adaptive semantic tokens from `delice-design-system` (`background`, `cardSurface`, `foreground`, `secondaryFG`, `brandPrimaryText`) so both modes work for free. **Never** hard-code a hex/`Color.black`/`Color(white:)` that only reads in one mode — this is the most common Délice bug.
- **Contrast:** aim for 4.5:1 on body text, 3:1 on large text. Caramel `brandAccent` on a light surface fails as body text — use it for fills/borders, not small text; use `brandPrimaryText` for readable brand text.

## Accessibility

- **Label every non-text control.** Icon-only buttons need `.accessibilityLabel` (as `PageHeader`/`HeaderIconButton`/`DefaultAvatar` already do). Decorative images get `.accessibilityHidden(true)`.
- **Logical reading order & grouping.** Combine a card's pieces with `.accessibilityElement(children: .combine)` so VoiceOver reads it as one item, not a dozen fragments.
- **Honor Reduce Motion.** Read `@Environment(\.accessibilityReduceMotion)` and drop shimmer/large transitions when it's on — the pattern already exists in `CourseCardSkeleton` and `EnrolledCourseRowSkeleton`; copy it for any new animated/skeleton view.
- **State, not just color.** Don't signal availability/selection/skill-level by color alone (color-blind + Dark Mode) — pair it with a label, icon, or weight.
- Support Bold Text and don't trap focus; standard SwiftUI controls handle most of this if you don't override it.

## Navigation

- **`NavigationStack`, not `NavigationView`.** The app is already 100% `NavigationStack` — keep it that way; prefer value-based `navigationDestination(for:)` for pushes.
- **Tabs: 3–5, flat.** The app uses a **custom `FlatTabBar`** (catalog · learning · shop · profile) attached via `safeAreaInset`. Add a tab only if it's a true top-level section; **never a hamburger menu.**
- **Preserve per-tab state** across switches (don't reset scroll/selection when the user returns to a tab).
- **Don't break the system back-swipe.** Avoid full-screen gesture overlays that swallow the edge-swipe; use `.sheet`/`.fullScreenCover` for modal flows and let users dismiss them the standard way.
- Use the right modal weight: `.sheet` (with detents for partial height) for secondary tasks, `.fullScreenCover` only for self-contained flows (e.g. a lesson player), `.alert`/`.confirmationDialog` for decisions and destructive confirmations.

## Quick checklist (before calling a screen done)

- [ ] Every tappable control has a ≥44pt hit area and an accessibility label if icon-only.
- [ ] Looks correct in **light and dark**; no hard-coded one-mode colors.
- [ ] Readable at the **largest Dynamic Type** size — nothing critical truncated.
- [ ] Animations gate on **Reduce Motion**.
- [ ] Spacing/typography/radii come from `DeliceSpacing` / `DeliceTypography` / `DeliceRadius`, not literals.
- [ ] Navigation uses `NavigationStack`; modals use the right `.sheet`/`.fullScreenCover`/`.alert`; system back-swipe still works.
- [ ] Safe areas respected via `.safeAreaInset`, no fixed spacers.
