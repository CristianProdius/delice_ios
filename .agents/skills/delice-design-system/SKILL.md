---
name: delice-design-system
description: Use whenever building, designing, or modifying any Délice user-facing surface in the iOS app — tabs, screens, cards, buttons, headers, sheets, lesson/course/shop/blog views, auth, onboarding, empty states, or any SwiftUI view meant to feel like Délice. Provides the canonical brand context, colors, typography (Playfair Display + Inter), spacing, radii, the soft-shadow rule, component contracts, motion, iconography, and voice so output looks like a premium patisserie academy instead of generic AI-styled SaaS.
---

# Délice Design System

Délice is a **premium chocolate & pastry academy** ("Délice — Chocolate & Berries"). The product is a SwiftUI iOS app where people browse courses, watch lessons, read the blog, and shop artisan products. The feeling to hit: **warm, editorial, appetizing, tactile** — a fine-chocolate boutique and a good cookbook, not an ed-tech dashboard.

There is **one surface** (the iOS app), but it renders in **two appearances**: **light** and **dark**. The brand is expressed through *adaptive* semantic tokens, so a screen must look intentional in both. Hard-coding a brown that only works in light mode is the single most common bug.

## Before you start

1. **Never hard-code values.** Use the `DesignSystem` package tokens, never raw hex / point sizes / corner radii. `DeliceColors.brandPrimary` not `Color(red: 0.27…)`. `DeliceRadius.xl` not `14`. `DeliceTypography.displayBold(size: 20)` not `.system(size: 20)`.
2. **Pick the right brand token for the job** (this is the #1 trap):
   - `DeliceColors.brandPrimary` (`#451C15`) is a **surface** color — button fills, hero bands, ring strokes. Do **not** color text with it directly.
   - `DeliceColors.brandPrimaryText` is **adaptive** (warm chocolate in light, warm cream in dark) — use it for **any** brand-colored text: titles, eyebrows, tab tints, icon glyphs.
3. **Reach for an existing component before building one.** The canonical set (`DeliceButton` styles, `DeliceCard`, `PageHeader` + `HeaderIconButton`, `ProgressRing`, `DefaultAvatar`, `DeliceLogo`) already encodes the brand. Compose these; don't re-roll a card or a header.
4. Source of truth lives in `Packages/DesignSystem/Sources/DesignSystem/` — `Tokens/` (Colors, Typography, Spacing, Motion) and `Components/`. This skill is the canon; the Swift files are the implementation.

## Quick reference — the only colors you should reach for

All in `DeliceColors` (`Tokens/Colors.swift`).

**Brand:**
- `brandPrimary` `#451C15` — warm dark **chocolate**. Surfaces only: primary button fill, hero bands, progress-ring stroke.
- `brandPrimaryText` — **adaptive** chocolate→cream. All brand-colored **text and glyphs**.
- `brandAccent` `#D4A574` — **caramel / tan / gold**. Accent fills (20% opacity for secondary buttons), hairline borders, chip tints, decorative strokes.

**Neutrals — use the adaptive semantic tokens, not literal grays:**
- `background` — page background (`systemBackground`).
- `cardSurface` — card / tile / header-button fill (`secondarySystemBackground`).
- `foreground` — primary text (`label`). `secondaryFG` — secondary text (`secondaryLabel`). `mutedFG` — captions/disabled (`tertiaryLabel`).
- `separator` — dividers, hairlines.

**Status / signaling:**
- `destructive` `#D93333` — destructive actions, error text, badge dots.
- `skillLevelBeginner` (green) / `skillLevelIntermediate` (amber) / `skillLevelAdvanced` (red) — course difficulty only.
- `amberGradientStart → amberGradientEnd` (amber 400→500) — reserved highlight gradient for special moments (e.g. featured/AI). Use sparingly; the brand is otherwise flat-filled.

**Never:** purple/blue SaaS primaries, pure `#000` or `Color.black` for text or borders, literal grays (`Color(white:)`), glassmorphism, neon, or full-bleed gradients beyond the single amber accent.

## Typography

Two families, registered via `DeliceFonts.registerOnce()` (called inside every `DeliceTypography` accessor — you never call it yourself).

- **Display — Playfair Display** (serif). `DeliceTypography.display(size:)` / `displayBold(size:)`. This editorial serif **is** the patisserie feel — use it for screen titles, section titles, card titles with weight, numbers in a ring, and brand moments.
- **Body / UI — Inter**. `body(size:)` / `bodyMedium(size:)` / `bodySemibold(size:)`. Everything functional: paragraphs, labels, buttons, metadata, form fields.

### The type scale (use these rungs — do not invent new sizes)

The app historically drifted to ~20 ad-hoc sizes. Snap to this scale; if a design needs a size that isn't here, round to the nearest rung.

| Role | Call | Notes |
| --- | --- | --- |
| Hero / display | `displayBold(size: 30)` | Big brand moments, onboarding, empty-state hero |
| Screen title | `displayBold(size: 24)` | Top of a screen / large section |
| Section title | `displayBold(size: 20)` | Group headings within a screen |
| Card title | `bodySemibold(size: 16)` | Strong UI titles; serif `displayBold(size: 17)` only for `PageHeader` |
| Body | `body(size: 15)` | Default reading size |
| Secondary / subhead | `body(size: 13)` | Supporting copy, list subtitles |
| Caption / metadata | `body(size: 12)` | Timestamps, counts, helper text |
| Eyebrow / micro-label | `bodySemibold(size: 11)` | UPPERCASE + `.tracking(1–2)` for category/section labels |

Casing: **Title Case** for serif headings. **Sentence case** for body and inline metadata. **ALL CAPS** only for eyebrow/category labels, always with letter-spacing (`.tracking`). Percent sign immediately after the number, no space (`72%`).

## Layout, spacing, radii, shadow

- **Spacing** (`DeliceSpacing`): `xs 4 · sm 8 · md 12 · lg 16 · xl 24 · xxl 32`. Screen horizontal padding = `lg`. Card interior padding = `lg`. Inter-card gaps = `lg`/`xl`.
- **Radii** (`DeliceRadius`): `sm 6 · md 8 · lg 10 · xl 14`. Buttons = `lg`. Cards/tiles = `xl`. Chips/pills = `Capsule()`. Avatars / icon buttons = `Circle()`.
- **Shadow** — **soft only.** Apply `.deliceCardShadow()` (black @ 6%, radius 8, y +2). The brand is soft and warm: **no hard/offset/neobrutal shadows, no heavy borders.** Card edges are a 1px `foreground` @ 8% hairline, not a black outline.

## Components (the canonical contracts)

Compose these; match their behavior if you must extend.

- **`DeliceButtonStyle`** — `.primary` (chocolate `brandPrimary` fill, white label), `.secondary` (`brandAccent` @20% fill, `brandPrimaryText` label, 0.4 accent border), `.ghost` (clear, 0.15 hairline), `.destructive` (red fill, white label). All: `bodySemibold`, radius `lg`, full-width, press feedback = scale `0.98` + opacity `0.92` over `120ms`. Apply with `.buttonStyle(DeliceButtonStyle.primary)`.
- **`DeliceCard { … }`** — `cardSurface` fill, radius `xl`, 8% hairline border, soft shadow, `lg` padding (override via `padding:`). The default container for any grouped content.
- **`PageHeader(title:subtitle:avatarInitials:avatarImageURL:) { trailing }`** — the standard top-of-tab header: 34pt avatar + serif title (`displayBold 17`, `brandPrimaryText`) + caption subtitle (`body 11`, `secondaryFG`) + trailing slot of circular actions. **Every primary tab uses this** — do not hand-roll per-screen headers.
- **`HeaderIconButton(systemName:badgeCount:accessibilityLabel:action:)`** — the only header action button: 34pt circle, `cardSurface` fill, accent @18% border, SF Symbol @14pt medium in `brandPrimaryText`, destructive count badge.
- **`ProgressRing(progress:lineWidth:size:)`** — `brandPrimary` @12% track + solid `brandPrimary` round-cap arc, centered `%` label, animates `0.4s`. Course/lesson completion.
- **`DefaultAvatar(size:imageURL:initials:)`** — user avatar with initials fallback (Apple sign-in returns no avatar URL — initials are the norm). **`DeliceLogo(height:)`** — wordmark with serif "DÉLICE" + italic "Chocolate & Berries" fallback.

## Motion

`DeliceMotion`: `standard` (easeOut 200ms — most state changes), `fast` (easeOut 120ms — press/focus), `screen` (easeOut 250ms — top-level screen transitions). Easing is always **easeOut, no bounce/spring overshoot.** Press affordance is the button's scale-down + slight fade, nothing flashier.

## Iconography

**SF Symbols**, medium weight, sized to context (14pt inside header buttons). Keep stroke weight consistent across a screen. Tint with `brandPrimaryText` for brand glyphs, `secondaryFG` for quiet/utility glyphs. No mixing of filled and outline variants in the same control group without reason.

## Voice

- Warm, inviting, a little artisanal — but **clear and unfussy**. You're talking to home bakers and aspiring chocolatiers.
- Short, direct CTAs: `Start lesson`, `Continue`, `Add to cart`, `Enroll`. Sentence case in body and buttons; Title Case only for serif headings.
- Empty states are warm and declarative, not apologetic: `No saved lessons yet`.
- **No corporate filler** ("Unlock the power of…"), **no exclamation-mark CTAs**, emoji effectively never in product UI. Let the serif type and warm palette carry the personality.

## What a generic AI gets wrong about this brand

Trained on generic SaaS, you will default to: blue/purple primaries, sans-serif headings, pure-black text and borders, gradients and glassmorphism everywhere, literal grays that break in dark mode. **None of that is Délice.** Specifically:

- The primary is **warm chocolate `#451C15`**, not blue/purple. The accent is **caramel `#D4A574`**, not teal.
- Headings are a **serif (Playfair Display)** — the editorial feel is the brand. Body is Inter.
- Color **text** with `brandPrimaryText` (adaptive), not `brandPrimary` — and **never** with `Color.black`/literal grays. Use the semantic neutrals so dark mode just works.
- Shadows are **soft** (`.deliceCardShadow()`); card edges are 8% hairlines, not black outlines. No neobrutal offset shadows (that's a different brand).
- Snap type to the scale above instead of inventing per-view point sizes.

When in doubt, open `Packages/DesignSystem/Sources/DesignSystem/Components/` for the canonical implementations and copy their patterns.
