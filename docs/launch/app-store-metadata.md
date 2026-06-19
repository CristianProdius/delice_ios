# Délice — App Store Metadata (ASO draft)

Draft copy for App Store Connect. Voice follows the design-system brand: warm, artisanal, clear — no exclamation marks, no emoji, sentence case in body. Character limits noted; counts are approximate (verify in ASC).

## Core listing (English — primary)

**App name** (≤30 chars)
> `Délice: Pastry & Chocolate`  (26)

**Subtitle** (≤30 chars)
> `Master desserts at home`  (23)
- Alternates: `Learn pastry & chocolate` (24) · `Courses, recipes & shop` (23)

**Keywords** (≤100 chars, comma-separated, NO spaces, no repeats of name/subtitle words)
> `baking,dessert,patisserie,recipe,confectionery,bonbon,cake,cooking,class,course,lesson,artisan,chef`
- (99 chars) Don't include "pastry"/"chocolate" — already in name/subtitle, which ASO indexes.

**Promotional text** (≤170 chars, editable without review)
> `New courses added monthly — from tempering chocolate to plated desserts. Follow guided video lessons at your own pace and shop the ingredients you need.`

**Description** (≤4000 chars)
```
Délice is a chocolate and pastry academy in your pocket. Learn from structured video courses, follow along lesson by lesson, and build real skills — from your first ganache to showpiece desserts.

LEARN BY DOING
• Guided courses for every level, from beginner to advanced
• Short video lessons you can follow at your own pace
• Track your progress and pick up exactly where you left off
• Quizzes to check what you have learned

A GROWING LIBRARY
• Chocolate work, classic patisserie, modern plated desserts, and more
• New courses and lessons added regularly
• A blog with techniques, recipes, and stories from the kitchen

SHOP THE CRAFT
• Browse artisan chocolate and baking products
• Find the tools and ingredients featured in the lessons

MADE FOR FOCUS
• A calm, distraction-free reader and player
• Light and dark appearance
• Available in English, Romanian, and Russian

Sign in with Apple or email and start learning today. Whether you bake for family on the weekend or dream of your own patisserie, Délice helps you get there one lesson at a time.
```

**What's New** (1.0.0)
> `Welcome to Délice 1.0. Browse courses, follow video lessons, track your progress, read the blog, and shop artisan products — all in one place. Thank you for baking with us.`

## Categorisation

- **Primary category:** Education
- **Secondary category:** Food & Drink
- **Age rating:** 4+ (no objectionable content)

## URLs (required/optional)

- **Privacy Policy URL** (required): `https://delice.academy/privacy`  — confirm this page exists before submitting.
- **Support URL** (required): `https://delice.academy/support` (or a contact/help page)
- **Marketing URL** (optional): `https://delice.academy`

## Localizations to provide (match in-app languages)

The app ships `Localizable.xcstrings` in **en / ro / ru** — provide store metadata for each:
- **Romanian (ro):** translate name/subtitle/keywords/description.
- **Russian (ru):** translate name/subtitle/keywords/description.
- Keep keywords localized (don't reuse English keywords for ro/ru — research per locale).

## App Review notes (paste into "Notes")

> Most content requires an account. Demo credentials: <EMAIL> / <PASSWORD>.
> Sign in with Apple is supported. The shop hands off to web checkout for fulfilment of <physical products / courses> at delice.academy.

> ⚠️ Fill in real demo credentials and clarify what the shop sells before submitting — see the IAP policy note in `submission-checklist.md`.
