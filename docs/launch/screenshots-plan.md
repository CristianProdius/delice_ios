# Délice — App Store Screenshots Plan

## Required sizes (iPhone)

App Store Connect (current): a **6.9" iPhone** set is required; other sizes scale from it.
- **6.9"** — iPhone 16/17 Pro Max → **1320 × 2868** px (portrait). Required.
- **6.5"** — iPhone 11 Pro Max/XS Max → 1242 × 2688 px. Optional; include if you want pixel-perfect on older layouts.
- If the app is offered on **iPad** (orientations are enabled in the project), add **13"** iPad screenshots (2064 × 2752). Confirm `TARGETED_DEVICE_FAMILY` before committing to iPad listing.

Up to 10 screenshots per device size; the first 2–3 matter most (shown in search). Portrait throughout.

## Shot list (6–7 screenshots, in order)

Each pairs a real screen with a short caption (sentence case, brand voice — no exclamation marks/emoji). Captions go in the framed marketing image, not the raw capture.

1. **Catalog / course list** — "Learn from a growing library of courses"
2. **Course detail** (hero + chapters/lessons + what you'll learn) — "Structured lessons, beginner to advanced"
3. **Lesson player** (video + progress) — "Follow along at your own pace"
4. **Learning dashboard** (enrolled courses + progress rings) — "Track your progress, pick up where you left off"
5. **Shop** (product grid) — "Shop the chocolate and tools you'll use"
6. **Blog reader** — "Techniques, recipes, and stories from the kitchen"
7. *(optional)* **AI assistant** — "Ask for tips and substitutions any time"

## How to capture (no ASC credentials needed for capture)

Build is already verified for the simulator. Capture cleanly:

```
# boot a 6.9" device
xcrun simctl boot "iPhone 17 Pro Max"
# install the built app (Release recommended for final shots)
xcrun simctl install booted /tmp/delice-dd/Build/Products/Debug-iphonesimulator/Delice.app
xcrun simctl launch booted com.prodius.delice
# ...navigate to each screen, then:
xcrun simctl status_bar booted override --time "9:41" --batteryState charged --batteryLevel 100
xcrun simctl io booted screenshot ~/Desktop/delice-01-catalog.png
```

For a repeatable pipeline, drive navigation with **`fastlane snapshot`** (UI-test based) so all locales/sizes regenerate on demand — this is what the repo's `asc-shots-pipeline` skill automates, and it can also frame + upload once you wire ASC credentials.

## Tips

- Use a **demo account with realistic content** (real course titles, some progress) — empty states make weak screenshots.
- Override the status bar to 9:41, full battery/signal (shown above).
- Capture **light mode** for the primary set; optionally a dark-mode shot to show adaptivity.
- Localize captions for **ro** and **ru** to match the store localizations.
- Keep text in the framed image short and high-contrast; the warm chocolate brand color (`BrandPrimary`) makes a good caption background.
