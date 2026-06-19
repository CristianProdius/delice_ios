# Délice — App Store Submission Readiness

Status as of the 1.0.0 launch prep pass. ✅ = done & verified in-repo · ⚠️ = needs your action (App Store Connect / external) · 💡 = recommended polish.

## In-repo technical readiness

- ✅ **Privacy manifest** — `App/Delice/PrivacyInfo.xcprivacy` added and wired into the app target's Resources build phase. Declares: no tracking; collected data Email / Name / User ID (linked, app-functionality, not tracking); required-reason API `NSPrivacyAccessedAPICategoryUserDefaults` → `CA92.1`. Verified copied into the built `.app`.
- ✅ **Version** — `MARKETING_VERSION` 0.1.0 → **1.0.0**, `CURRENT_PROJECT_VERSION` (build) = 1. Verified in built Info.plist.
- ✅ **Display name** — home-screen name set to **Délice** (was "Delice").
- ✅ **App icon** — 1024×1024, no alpha channel (App Store compliant), single-size universal set.
- ✅ **Sign in with Apple** — `Delice.entitlements` has `com.apple.developer.applesignin` (Default). This is also a **requirement** because the app offers a third-party/email login: Apple mandates Sign in with Apple be offered, which it is.
- ✅ **Production backend default** — `Container.swift` uses `AppEnvironment.production` (`useMockAPI = false`) in both DEBUG and release. No mock/test data ships.
- ✅ **App Transport Security** — all traffic is HTTPS to `delice.academy`; no ATS exceptions needed.
- ✅ **No tracking SDKs** — no analytics/ad SDK in the app target; consistent with the privacy manifest's `NSPrivacyTracking = false`.
- ✅ **Full app builds** for the iOS Simulator (`xcodebuild ... -scheme Delice` → BUILD SUCCEEDED).
- ✅ **Google Sign-In hidden** — gated behind `AuthViewModel.isGoogleSignInAvailable` (false) until the backend ships the route, so no dead button that 404s at review.
- ✅ **Non-functional "Enroll" CTA hidden** — gated behind `CourseDetailView.isCourseEnrollmentAvailable` (false); the priced course-enroll button was a no-op stub (Guideline 2.1 rejection). See the 3.1.1 analysis below. CatalogFeature builds clean.
- ✅ **"Forgot password?" link removed** — it surfaced a "coming soon / backend not finished" alert in the login flow (Guideline 2.1 risk; bad signal to a reviewer). Removed for 1.0; no backend reset endpoint exists yet. Restore the `trailingLink:` in `LoginView` once a reset flow ships. Email users can still use Sign in with Apple; password recovery returns in a later release.
- ✅ **Stub sweep** — grepped for `Phase 2`/`TODO`/`coming soon`/empty button actions. Remaining "coming soon" strings belong to the **hidden** Google path (unreachable dead code, button not shown) — not reviewer-visible. No other live non-functional CTAs found.

## Recommended polish (not blockers)

- 💡 **Branded launch screen** — currently the blank auto-generated launch screen (`INFOPLIST_KEY_UILaunchScreen_Generation = YES`). For a premium first impression, add a branded one. Cleanest path: add an explicit `Info.plist` (or a `LaunchScreen` storyboard) with a `UILaunchScreen` dict using a `BrandPrimary` background color and the `Logo` image. Left undone deliberately — doing it via build-setting hacks on the generated Info.plist is fragile, and it is not a submission blocker.
- 💡 **Bump build number per upload** — App Store Connect requires a unique build number for every TestFlight/submission upload. Increment `CURRENT_PROJECT_VERSION` on each archive (or automate via `agvtool`/Xcode Cloud).
- 💡 **Crash reporting** — none integrated. Optional, but consider adding before/just after launch (would require a privacy-manifest update if it collects crash data).

## Needs your action — App Store Connect / external (cannot be done from the repo)

- ⚠️ **App record** in App Store Connect: bundle ID `com.prodius.delice`, primary language, categories (see `app-store-metadata.md`).
- ⚠️ **App Privacy ("nutrition label")** answers — fill from `privacy-nutrition-label.md` (kept consistent with the manifest).
- ⚠️ **Metadata & localizations** — title/subtitle/keywords/description from `app-store-metadata.md`. The app localizes en/ro/ru (`Localizable.xcstrings`); provide store localizations to match.
- ⚠️ **Screenshots** — capture per `screenshots-plan.md` (6.9" and 6.5" iPhone required at minimum).
- ⚠️ **Pricing & availability** — free vs paid; territories. See the IAP analysis below — for 1.0 the app is submittable as **free** (no in-app purchase surfaces active).
- ⚠️ **Privacy Policy URL** (required) + Support URL + optional Marketing URL.
- ⚠️ **Age rating** questionnaire → expected 4+.
- ⚠️ **Demo account** for App Review (email + password) since most content is behind login.
- ⚠️ **Export compliance** — uses only standard HTTPS encryption; answer the encryption question accordingly (typically exempt).
- ⚠️ **Signing for distribution** — Automatic signing + team `37LM4S5FPP`; ensure a Distribution certificate + App Store provisioning profile exist, then Archive → upload.

## Purchases & Guideline 3.1.1 — analysis (grounded in the code)

I traced the actual purchase flows. The picture is **good for a 1.0**, with one fix applied:

- **Shop = physical goods.** `ProductSummary` carries `weightGrams` and `allergens` → physical chocolate/baking products. These hand off to `delice.academy/checkout` via `SFSafariViewController`. This is **compliant and correct** — IAP is *not allowed* for physical goods; web/standard checkout is the required path. No change needed.
- **Courses = digital.** The course detail "Enroll" button was a **non-functional stub** (`// Phase 2 — StoreKit IAP`) showing a EUR price but doing nothing on tap. Two problems: (1) a priced CTA that does nothing is an App Review rejection (Guideline 2.1, non-functional feature); (2) digital course access must go through **StoreKit IAP**, never an external/web checkout.
  - ✅ **Fix applied:** the priced "Enroll" bar is now gated behind `CourseDetailView.isCourseEnrollmentAvailable` (currently `false`), mirroring the `isGoogleSignInAvailable` pattern. With it off, unenrolled course pages show content with no dead CTA, and **users who enrolled elsewhere can still access their courses** (reader-style, compliant). The app is submittable as **free**.

### Decision for you: how to sell courses

- **A — Launch now (recommended):** ship 1.0 free with the Enroll CTA hidden (done). Add course IAP in 1.1. Fastest path to approval; no in-app course sales yet.
- **B — Sell courses at launch:** implement StoreKit 2 IAP for course enrollment (products + entitlement/receipt → set `isEnrolled`/unlock), create the IAP products in App Store Connect, then flip `isCourseEnrollmentAvailable = true`. More work and needs ASC product setup I can't do from here. Do **not** wire Enroll to web checkout — that's the 3.1.1 rejection.
