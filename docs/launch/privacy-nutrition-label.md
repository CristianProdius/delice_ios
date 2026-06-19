# Délice — App Privacy ("Nutrition Label") answers

Use these answers in App Store Connect → App Privacy. They are kept **consistent with `App/Delice/PrivacyInfo.xcprivacy`** — if you change one, change the other, or App Review will flag the mismatch.

## Tracking

- **Do you or your partners use data for tracking?** → **No.**
  (Matches `NSPrivacyTracking = false`. No ATT prompt; no `NSPrivacyTrackingDomains`.)

## Data collected

Declare the following, all **linked to the user's identity**, used for **App Functionality** only, **not** used for tracking:

| Data type (ASC) | Category | Linked to user | Used for tracking | Purpose |
| --- | --- | --- | --- | --- |
| Email Address | Contact Info | Yes | No | App Functionality (account/auth) |
| Name | Contact Info | Yes | No | App Functionality (profile/personalisation) |
| User ID | Identifiers | Yes | No | App Functionality (account) |

Everything else: **Not Collected** — including precise/coarse location, contacts, photos, health, financial info, browsing history, search history, purchases, usage data, diagnostics, and device identifiers for advertising.

## Notes on edge cases (so you answer correctly)

- **Authentication tokens** are stored in the Keychain on-device; Keychain is not a declarable "collected data type" and not a required-reason API.
- **UserDefaults** (locale, appearance, session metadata) is on-device only → declared as required-reason API `CA92.1` in the manifest; it is not "data collection" for the nutrition label.
- **Sign in with Apple**: if the user uses Apple's private-relay email, you still collect an email address (the relay address) → "Email Address" stays Yes.
- **Shop / purchases**: payment and checkout happen on the web (`delice.academy`), not in the app. The app does not collect payment or purchase data → "Purchases"/"Financial Info" = Not Collected. (If you later add in-app payment or analytics, update both this file and the manifest.)
- **No crash/analytics SDK** today → "Diagnostics"/"Usage Data" = Not Collected.

## If you add anything later

Adding analytics, ads, crash reporting, a payment SDK, or any third-party SDK that collects data means:
1. Update `PrivacyInfo.xcprivacy` (collected types, possibly tracking + tracking domains, and any new required-reason APIs).
2. Update these nutrition-label answers to match.
3. Re-check whether an ATT prompt is now required.
