> **TÀI LIỆU LƯU TRỮ: thiết kế kính mờ đã bị bỏ ở bản 1; nền đặc hiện hành xem
> `docs/ui-ux/UI_UX_GUIDELINES.md` và `lib/style/glass.dart`.**
> Nội dung bên dưới giữ nguyên để tham khảo, không phải quy chuẩn đang áp dụng.

# iOS 27 "Liquid Glass" design spec for a Flutter app

Research date: **2026-11-29**. Every number below is either (a) quoted from Apple's
Human Interface Guidelines JSON API, (b) read out of Flutter `stable` source, or
(c) read from pub.dev / GitHub APIs. Unverified items are flagged **[UNVERIFIED]**.

---

## 0. Executive answer to "iPhone 18 style"

**There is no iPhone 18.** Apple's HIG device list (fetched today) tops out at:

```
iPhone 15, 15 Plus, 15 Pro, 15 Pro Max, 16, 16e, 16 Plus, 16 Pro, 16 Pro Max,
iPhone 17, 17 Pro, 17 Pro Max, iPhone Air
```

`"iPhone 18"` does not appear anywhere in the HIG. What the user means by
"iPhone 18 style" is **the current 2026 Apple look = iOS 27 + Liquid Glass**.

| Fact | Value | Source |
| --- | --- | --- |
| Current shipping iOS | **iOS 27.2.1** (build 24B91034 / 24B156) | [Apple Developer Releases](https://developer.apple.com/news/releases/) |
| Current beta | iOS 27.3 beta 2 (24C5049f) | same |
| Marketing page | "iOS 27 with all-new Siri AI", mentions Liquid Glass | [apple.com/ios](https://www.apple.com/ios/) |
| Named material system | **Liquid Glass** (introduced WWDC 2025 / iOS 26, carried into iOS 27) | [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials) |
| Current Flutter stable | **3.50.1**, Dart 3.14.0, released 2026-11-20 | `releases_windows.json` |

So: the design language is **still Liquid Glass**. It was not renamed in iOS 27.
Apple's Materials page change log ends at *September 9, 2025* ("Updated guidance
for Liquid Glass"), and the Color/Typography pages were last revised
*December 16, 2025*. The newest HIG edits are App Icons (**2026-10-28**) and
Layout (**2026-09-09**).

### HIG change-log dates (freshness evidence)

```
app-icons    2026-10-28     tab-bars   2026-06-08
layout       2026-09-09     sheets     2026-03-24
color        2025-12-16     typography 2025-12-16
toolbars     2025-12-16     buttons    2025-12-16
materials    2025-09-09
```

---

## 1. What Apple actually calls things now

Direct quotes from [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials):

> "Apple platforms feature two types of materials: **Liquid Glass**, and
> **standard materials**."

> "Liquid Glass forms a distinct **functional layer** for controls and navigation
> elements — like tab bars and sidebars — that floats above the **content layer**."

**The rules that matter (these are the ones reviewers and users notice):**

1. **"Don't use Liquid Glass in the content layer."** It is for controls and
   navigation only. Cards, list rows and app backgrounds use *standard materials*.
   Exception: a transient interactive element (slider, toggle) may take on glass
   *while being manipulated*.
2. **"Use Liquid Glass effects sparingly."** Apple explicitly warns that
   overusing it on custom controls "can provide a subpar user experience by
   distracting from that content."
3. **Two variants only: `regular` and `clear`.**
   - `regular` — "blurs and adjusts the luminosity of background content to
     maintain legibility." Use when background could hurt legibility, or the
     component has lots of text (alerts, sidebars, popovers). **Most system
     components use this.**
   - `clear` — "highly translucent", for components floating over photos/video.
4. **Clear-variant dimming — the one published number:**
   > "If the underlying content is bright, consider adding a **dark dimming layer
   > of 35% opacity**."
5. **Scroll edge effect** replaces solid bars: "Instead of applying a solid or
   semi-opaque background color beneath controls, use a scroll edge effect to
   visually elevate controls above content." (HIG Layout)
6. **Concentric corners** (HIG Toolbars): "standard buttons, text fields, headers,
   and footers have corner radii that are **concentric with bar corners**. If you
   need to create a custom component, ensure that its corner radius is also
   concentric with the bar's corners."

### Standard materials (the content layer)

iOS/iPadOS keeps **four** thicknesses: `ultraThin`, `thin`, `regular` (default),
`thick`. Vibrancy levels that pair with them:

- Labels: `label`, `secondaryLabel`, `tertiaryLabel`, `quaternaryLabel`
  — *"avoid using quaternary on top of the thin and ultraThin materials, because
  the contrast is too low."*
- Fills: `fill`, `secondaryFill`, `tertiaryFill`
- Separator: one level only

### Native API names (for reference / if you ever go platform-view)

| Layer | SwiftUI | UIKit |
| --- | --- | --- |
| Glass surface | `glassEffect(_:in:)` | `UIGlassEffect` |
| Button style | `.glass`, `.glassProminent` | `.glass()`, `.prominentGlass()`, `.clearGlass()`, `.prominentClearGlass()` |
| Concentric shape | `ConcentricRectangle`, `rect(corners:isUniform:)` | `UICornerConfiguration` |
| Scroll edge | `safeAreaBar(edge:...)` | `UIScrollEdgeElementContainerInteraction` |
| Edge bleed | `backgroundExtensionEffect()` | `UIBackgroundExtensionView` |

Source: [Adopting Liquid Glass](https://developer.apple.com/documentation/TechnologyOverviews/adopting-liquid-glass).

---

## 2. Concrete numeric tokens

### 2.1 Typography — iOS/iPadOS Dynamic Type (exact, from HIG)

**Large (default)** — this is the ramp to build against. Default body size 17 pt,
absolute minimum legible size 11 pt.

| Style | Weight | Size (pt) | Leading (pt) | Emphasized |
| --- | --- | --- | --- | --- |
| Large Title | Regular | **34** | **41** | Bold |
| Title 1 | Regular | **28** | **34** | Bold |
| Title 2 | Regular | **22** | **28** | Bold |
| Title 3 | Regular | **20** | **25** | Semibold |
| Headline | **Semibold** | **17** | **22** | Semibold |
| Body | Regular | **17** | **22** | Semibold |
| Callout | Regular | **16** | **21** | Semibold |
| Subhead | Regular | **15** | **20** | Semibold |
| Footnote | Regular | **13** | **18** | Semibold |
| Caption 1 | Regular | **12** | **16** | Semibold |
| Caption 2 | Regular | **11** | **13** | Semibold |

Other Dynamic Type steps (size/leading), same style order
(LargeTitle, T1, T2, T3, Headline, Body, Callout, Subhead, Footnote, C1, C2):

| Step | Large Title | Title1 | Title2 | Title3 | Headline | Body | Callout | Subhead | Footnote | Cap1 | Cap2 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| xSmall | 31/38 | 25/31 | 19/24 | 17/22 | 14/19 | 14/19 | 13/18 | 12/16 | 12/16 | 11/13 | 11/13 |
| Small | 32/39 | 26/32 | 20/25 | 18/23 | 15/20 | 15/20 | 14/19 | 13/18 | 12/16 | 11/13 | 11/13 |
| Medium | 33/40 | 27/33 | 21/26 | 19/24 | 16/21 | 16/21 | 15/20 | 14/19 | 12/16 | 11/13 | 11/13 |
| **Large** | **34/41** | **28/34** | **22/28** | **20/25** | **17/22** | **17/22** | **16/21** | **15/20** | **13/18** | **12/16** | **11/13** |
| xLarge | 36/43 | 30/37 | 24/30 | 22/28 | 19/24 | 19/24 | 18/23 | 17/22 | 15/20 | 14/19 | 13/18 |
| xxLarge | 38/46 | 32/39 | 26/32 | 24/30 | 21/26 | 21/26 | 20/25 | 19/24 | 17/22 | 16/21 | 15/20 |
| xxxLarge | 40/48 | 34/41 | 28/34 | 26/32 | 23/29 | 23/29 | 22/28 | 21/28 | 19/24 | 18/23 | 17/22 |
| AX1 | 44/52 | 38/46 | 34/41 | 31/38 | 28/34 | 28/34 | 26/32 | 25/31 | 23/29 | 22/28 | 20/25 |
| AX2 | 48/57 | 43/51 | 39/47 | 37/44 | 33/40 | 33/40 | 32/39 | 30/37 | 27/33 | 26/32 | 24/30 |
| AX3 | 52/61 | 48/57 | 44/52 | 43/51 | 40/48 | 40/48 | 38/46 | 36/43 | 33/40 | 32/39 | 29/35 |
| AX4 | 56/66 | 53/62 | 50/59 | 49/58 | 47/56 | 47/56 | 44/52 | 42/50 | 38/46 | 37/44 | 34/41 |
| AX5 | 60/70 | 58/68 | 56/66 | 55/65 | 53/62 | 53/62 | 51/60 | 49/58 | 44/52 | 43/51 | 40/48 |

All 12 steps verified directly from the HIG tab payload. Note that at AX5 Body is
**53 pt** — more than 3× the default 17 pt. Any fixed-height row or button will
break; this is what the 44 pt minimum does *not* protect you from.

**Typeface facts:**
- **SF Pro** is the system font on iOS/iPadOS. **New York (NY)** is the serif
  companion. SF family includes SF Pro, SF Compact, SF Mono, SF Arabic/Armenian/
  Georgian/Hebrew, plus **rounded** variants.
- Apple: *"don't embed system fonts in your app or game"* — use the system font
  API. In Flutter, leaving `fontFamily` unset on iOS gives you San Francisco for
  free. **Do not ship SF Pro TTFs** (license + App Store risk).
- Apple: *"In general, avoid light font weights"* — prefer Regular, Medium,
  Semibold, Bold; avoid Ultralight/Thin/Light.
- Variable fonts with **dynamic optical sizing**; the running system adjusts
  tracking per point size automatically.

Tracking (SF Pro, 1/1000 em → pt) at the sizes you will actually use:

```
11 pt  +6   / +0.06      20 pt  -23  / -0.45
12 pt   0   /  0.00      22 pt  -12  / -0.26
13 pt  -6   / -0.08      28 pt  +14  / +0.38
15 pt  -16  / -0.23      34 pt  +12  / +0.40
17 pt  -26  / -0.43      40 pt  +10  / +0.37
```
Now **verified against the HIG "iOS, iPadOS, visionOS tracking values → SF Pro"
tab** (not the macOS table). Feed the pt column straight into Flutter's
`letterSpacing`, which takes logical pixels ≈ pt.

Note the curve is non-linear and crosses zero twice: tracking is *positive* below
12 pt, *negative* from 13–23 pt (tightest at 19–20 pt, −0.45), then positive
again from 24 pt up. Setting a single `letterSpacing` for all styles is wrong at
both ends of the ramp.

**If you use a rounded variant, the numbers are completely different** — SF Pro
Rounded starts at 6 pt `+87`/`+0.51` versus SF Pro's `+41`/`+0.24`. Don't reuse
the SF Pro column for rounded type.

### 2.2 Corner radii

Apple does **not** publish a numeric radius table. What *is* verifiable:

| Thing | Value | Source |
| --- | --- | --- |
| App icon source art | **1024×1024 px**, square, **layered**, system applies the mask | HIG App Icons |
| App icon variants to supply | default, dark, clear light, clear dark, tinted light, tinted dark | HIG App Icons |
| Icon tool | **Icon Composer** (ships with Xcode) | HIG App Icons |
| Alert/dialog radius | **14.0** (`_kCornerRadius`) | Flutter `cupertino/dialog.dart` |
| Sheet corner smoothing | **0.9** (`_kDeviceCornerRadiusSmoothingFactor`) | Flutter `cupertino/sheet.dart` |
| Nav bar edge padding | **16.0**; bottom padding **8.0** | Flutter `cupertino/nav_bar.dart` |
| Large-title extension | **52.0** | Flutter `cupertino/nav_bar.dart` |
| Search field height | **36.0** | Flutter `cupertino/nav_bar.dart` |
| Dialog edge padding | **20.0**; min button height **45.0** | Flutter `cupertino/dialog.dart` |
| Action sheet | edge pad **8.0**, content pad **16.0 / 13.5**, button min height **57.17** | Flutter `cupertino/dialog.dart` |

Icon corners are *concentric with the device bezel* — Apple says the system mask
"precisely match[es] the curvature of other rounded interface elements
throughout the system and the bezel of the physical device itself."

**Apple's corner shape is a squircle (rounded superellipse), not a circular-arc
rounded rect.** Flutter `stable` ships this natively — all three verified HTTP 200
on api.flutter.dev today:

- `dart:ui` → [`RSuperellipse`](https://api.flutter.dev/flutter/dart-ui/RSuperellipse-class.html) (28 references in `geometry.dart`)
- widgets → [`ClipRSuperellipse`](https://api.flutter.dev/flutter/widgets/ClipRSuperellipse-class.html)
- painting → [`RoundedSuperellipseBorder`](https://api.flutter.dev/flutter/painting/RoundedSuperellipseBorder-class.html)

**Use these instead of `BorderRadius` + `ClipRRect` for anything iOS-shaped.**
This is the single highest-leverage fidelity change available in pure Flutter.

Recommended radius scale (my synthesis, not an Apple table — **[UNVERIFIED]** as
official values, derived from the dialog=14 anchor and concentric guidance):

```
control small   (chips, badges)       8
control         (buttons, fields)     12
card / tile                           16
alert / dialog                        14   ← Apple-exact
sheet / modal                         20
bottom bar / floating toolbar         28   (capsule-ish)
capsule / pill                        height / 2
```
Concentric rule: inner radius = outer radius − inset.

### 2.3 Material / blur specs

Apple publishes **no** sigma, saturation or vibrancy numbers for Liquid Glass —
`UIBlurEffect`/`UIGlassEffect` internals are private. **[UNVERIFIED — and
unverifiable from public Apple sources.]** What is verifiable:

| Token | Value | Source |
| --- | --- | --- |
| Nav bar blur | `ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0)` | Flutter `cupertino/nav_bar.dart` |
| Popup/dialog blur | `CupertinoPopupSurface.defaultBlurSigma = **30.0**` | Flutter `cupertino/dialog.dart` |
| Clear-glass dimming | **35% opacity** dark layer over bright content | HIG Materials |
| Impeller downsample threshold | blurs start downsampling above **~5.8 device pixels**; factor is power-of-two | `liquid_glass_renderer` perf notes |

Practical blur ladder to use (calibrated to the two Apple-derived anchors above):

```
ultraThin   sigma  6    overlay white 0.30 (light) / black 0.18 (dark)
thin        sigma 10    overlay white 0.45 / black 0.28     ← nav bar anchor
regular     sigma 20    overlay white 0.62 / black 0.42
thick       sigma 30    overlay white 0.78 / black 0.58     ← dialog anchor
clear       sigma 10    + 35% black dim when content is bright
```

Border highlight that sells the glass edge (hairline, 0.5–1 px):
`white @ 0.55` top-left → `white @ 0.08` bottom-right in light mode;
`white @ 0.22` → `white @ 0.04` in dark.

### 2.4 Elevation / shadow

Apple has no Material-style elevation scale; Liquid Glass reads as floating via
refraction and the scroll edge effect, not drop shadows. A restrained set that
matches observed iOS chrome:

```
none      -
raised    BoxShadow(color: 0x14000000, blurRadius:  8, offset: (0, 2))
floating  BoxShadow(color: 0x1F000000, blurRadius: 16, offset: (0, 4))
bar       BoxShadow(color: 0x24000000, blurRadius: 20, offset: (0, 6))
modal     BoxShadow(color: 0x33000000, blurRadius: 32, offset: (0, 8))
```
The `0x24000000 / 20 / (0,6)` value is the one used in `liquid_glass_renderer`'s
own README example for a bar. In dark mode cut opacity ~40% and lean on the
border highlight instead.

### 2.5 Spacing and touch targets

| Token | Value | Source |
| --- | --- | --- |
| **Minimum hit target** | **44 × 44 pt** | HIG Buttons: *"a button needs a hit region of at least 44x44 pt"* |
| Regular button height | **44 pt** | HIG Buttons ("Regular (44 pt)") |
| visionOS hit target | 60 × 60 pt | HIG Buttons |
| Screen edge margin | **16 pt** (`_kNavBarEdgePadding`) | Flutter `cupertino/nav_bar.dart` |
| Bar bottom padding | 8 pt | Flutter `cupertino/nav_bar.dart` |
| Dialog edge padding | 20 pt | Flutter `cupertino/dialog.dart` |

Spacing scale (4-pt base, the standard iOS rhythm):
```
xs 4   sm 8   md 12   base 16   lg 20   xl 24   2xl 32   3xl 48
```
Apple's instruction in Adopting Liquid Glass: *"Prefer to use standard spacing
metrics instead of overriding them, and avoid overcrowding or layering Liquid
Glass elements on top of each other."*

### 2.6 System colors — **IMPORTANT: Apple changed these and Flutter has not**

I recovered Apple's exact current RGB values from the HIG swatch image `alt`
attributes (e.g. `alt: "R-0,G-145,B-255"`), which is how Apple encodes them —
the page renders swatches as PNGs, so there is no hex text to scrape.

Apple calls this the **unified** palette (asset names `colors-unified-*`).

| Color | Light | Dark | Contrast light | Contrast dark |
| --- | --- | --- | --- | --- |
| Red | `#FF383C` | `#FF4245` | `#E9152D` | `#FF6165` |
| Orange | `#FF8D28` | `#FF9230` | `#C55300` | `#FFA056` |
| Yellow | `#FFCC00` | `#FFD600` | `#A16A00` | `#FEDF43` |
| Green | `#34C759` | `#30D158` | `#008932` | `#4AD968` |
| Mint | `#00C8B3` | `#00DAC3` | `#008575` | `#54DFCB` |
| Teal | `#00C3D0` | `#00D2E0` | `#008198` | `#3BDDEC` |
| Cyan | `#00C0E8` | `#3CD3FE` | `#007EAE` | `#6DD9FF` |
| **Blue** | **`#0088FF`** | **`#0091FF`** | `#1E6EF4` | `#5CB8FF` |
| **Indigo** | **`#6155F5`** | **`#6D7CFF`** | `#564ADE` | `#A7AAFF` |
| Purple | `#CB30E0` | `#DB34F2` | `#B02FC2` | `#EA8DFF` |
| Pink | `#FF2D55` | `#FF375F` | `#E7124D` | `#FF8AC4` |
| Brown | `#AC7F5E` | `#B78A66` | `#956D51` | `#DBA679` |

> **Divergence warning.** Flutter `stable`'s `CupertinoColors` still ships the
> pre-2025 values: `systemBlue` = `rgb(0,122,255)` / dark `rgb(10,132,255)`
> (Apple now `#0088FF` / `#0091FF`), `systemIndigo` = `rgb(88,86,214)` (Apple now
> `#6155F5`), `systemTeal` = `rgb(90,200,250)` (Apple now `#00C3D0`),
> `systemRed` = `rgb(255,59,48)` (Apple now `#FF383C`).
> **If you want the current look you must define your own palette — do not rely
> on `CupertinoColors` for brand-visible accents.** Verified in
> [flutter/stable colors.dart](https://github.com/flutter/flutter/blob/stable/packages/flutter/lib/src/cupertino/colors.dart).

**System grays** (HIG, iOS/iPadOS):

| Name | Light | Dark | Contrast light | Contrast dark |
| --- | --- | --- | --- | --- |
| systemGray | `#8E8E93` | `#8E8E93` | `#6C6C70` | `#AEAEB2` |
| systemGray2 | `#AEAEB2` | `#636366` | `#8E8E93` | `#7C7C80` |
| systemGray3 | `#C7C7CC` | `#48484A` | `#AEAEB2` | `#545456` |
| systemGray4 | `#D1D1D6` | `#3A3A3C` | `#BCBCC0` | `#444446` |
| systemGray5 | `#E5E5EA` | `#2C2C2E` | `#D8D8DC` | `#363638` |
| systemGray6 | `#F2F2F7` | `#1C1C1E` | `#EBEBF0` | `#242426` |

**Semantic colors** (from Flutter `stable` `colors.dart`, which matches UIKit —
these are alpha-bearing, so they are given as ARGB):

| Token | Light | Dark |
| --- | --- | --- |
| `label` | `#FF000000` | `#FFFFFFFF` |
| `secondaryLabel` | `rgba(60,60,67,0.60)` → `#993C3C43` | `rgba(235,235,245,0.60)` → `#99EBEBF5` |
| `tertiaryLabel` | `rgba(60,60,67,0.30)` → `#4C3C3C43` | `rgba(235,235,245,0.30)` → `#4CEBEBF5` |
| `quaternaryLabel` | `rgba(60,60,67,0.18)` → `#2D3C3C43` | `rgba(235,235,245,0.16)` → `#28EBEBF5` |
| `placeholderText` | `rgba(60,60,67,0.30)` | `rgba(235,235,245,0.30)` |
| `separator` | `rgba(60,60,67,0.29)` → `#493C3C43` | `rgba(84,84,88,0.60)` → `#99545458` |
| `opaqueSeparator` | `#FFC6C6C8` | `#FF38383A` |
| `link` | `#FF007AFF` | `#FF0984FF` |
| `systemBackground` | `#FFFFFFFF` | `#FF000000` (elevated `#FF1C1C1E`) |
| `secondarySystemBackground` | `#FFF2F2F7` | `#FF1C1C1E` (elevated `#FF2C2C2E`) |
| `tertiarySystemBackground` | `#FFFFFFFF` | `#FF2C2C2E` (elevated `#FF3A3A3C`) |
| `systemGroupedBackground` | `#FFF2F2F7` | `#FF000000` (elevated `#FF1C1C1E`) |
| `secondarySystemGroupedBackground` | `#FFFFFFFF` | `#FF1C1C1E` (elevated `#FF2C2C2E`) |
| `tertiarySystemGroupedBackground` | `#FFF2F2F7` | `#FF2C2C2E` (elevated `#FF3A3A3C`) |
| `systemFill` | `rgba(120,120,128,0.20)` | `rgba(120,120,128,0.36)` |
| `secondarySystemFill` | `rgba(120,120,128,0.16)` | `rgba(120,120,128,0.32)` |
| `tertiarySystemFill` | `rgba(118,118,128,0.12)` | `rgba(118,118,128,0.24)` |
| `quaternarySystemFill` | `rgba(116,116,128,0.08)` | `rgba(118,118,128,0.18)` |

Note the dark-mode **elevated** variants — iOS lightens backgrounds for
presented/modal surfaces. Most Flutter apps forget this and look flat in dark mode.

Color management: use **sRGB** for safety; Display P3 at 16 bpc only if you ship
P3 assets. Apple warns P3 gradients "can sometimes appear clipped on sRGB displays."

---

## 3. Packages and repositories

All figures fetched **2026-11-29** from the pub.dev and GitHub APIs.

### 3.1 Liquid Glass implementations

| Package / repo | Version | Stars | Likes | Score | Last push | License | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [liquid_glass_renderer](https://pub.dev/packages/liquid_glass_renderer) · [repo](https://github.com/whynotmake-it/flutter_liquid_glass) | **1.0.0-dev.3** (2026-11-27) | 463 | 910 | 140/160 | 2026-11-27 | Apache-2.0 | **Highest fidelity, NOT production-safe yet** |
| [liquid_glass_widgets](https://pub.dev/packages/liquid_glass_widgets) · [repo](https://github.com/sdegenaar/liquid_glass_widgets) | **1.22.0** (2026-11-27) | 897 | 391 | **160/160** | 2026-11-29 | MIT | Stable release, actively developed; widget kit |
| [liquido](https://github.com/renancaraujo/liquido) | n/a | 199 | — | — | 2026-10-01 | MPL-2.0 | Shader experiment, not a published package |
| [glassmorphism](https://pub.dev/packages/glassmorphism) | 4.0.0 (2026-09-26) | 85 | 536 | **160/160** | 2026-09-26 | Apache-2.0 | Simple frosted panels; *not* Liquid Glass |
| [glass_kit](https://pub.dev/packages/glass_kit) | 4.0.2 (2025-09-30) | 107 | 535 | 150/160 | 2026-02-16 | MIT | Mature, simple, safe; generic glassmorphism |
| [blur](https://pub.dev/packages/blur) | 4.0.2 (2025-04-06) | 39 | — | — | 2025-04-06 | MIT | Thin `BackdropFilter` wrapper; low value |

**`liquid_glass_renderer` — read this before adopting.** It is the only package
doing real refraction, and its own README states the constraints plainly:

- *"iOS 27-style Liquid Glass for Flutter: refraction through a rounded bevel,
  frost, tint, a directional glint... fitted against captures of Apple's own glass."*
- Requires **Flutter 3.47+**.
- Requires **Impeller AND the Flutter GPU API, "which is still in preview"**
  (`--enable-flutter-gpu`, or `FLTEnableFlutterGPU` in `Info.plist`).
- *"**Experimental: not yet battle-tested in production apps.**"*
- *"APIs and rendering may change before 1.0."*
- Hard limits: **max 16 shapes per layer**, one corner radius per shape, child is
  painted on top and never refracted.
- Web renders the `FakeGlass` fallback only.
- `1.0.0-dev` **replaced the entire 0.2.x API with no deprecations.**

That combination — prerelease version, preview GPU dependency, author's own
"not battle-tested" warning — makes it a **poor fit for an app that must pass
review and run offline on a wide device range today**. Good for a flagship
screen behind a feature flag; not for your whole UI.

### 3.2 iOS-fidelity widget libraries

| Package | Version | Stars | Likes | Score | Last push | Verdict |
| --- | --- | --- | --- | --- | --- | --- |
| [flutter_platform_widgets](https://pub.dev/packages/flutter_platform_widgets) | 10.0.1 (2026-01-14) | **1627** | 1312 | 125/160 | 2026-01-14 | Mature, MIT. Adapts Material↔Cupertino. Not Liquid-Glass-aware |
| [adaptive_platform_ui](https://pub.dev/packages/adaptive_platform_ui) | 1.0.2 (2026-10-08) | 279 | 442 | 150/160 | 2026-10-10 | MIT, newer, actively developed, claims Liquid Glass styling |
| [cupertino_native](https://pub.dev/packages/cupertino_native) | 0.1.1 (2025-09-08) | 175 | 347 | 140/160 | 2026-02-05 | **Avoid for production** — see below |

**`cupertino_native` caveats (from its own README):** it hosts real UIKit
controls via **Platform Views**. The authors write: *"Is it a vibe-coded
Frankenstein's monster patched together with duct tape? Also yes,"* and *"This
package is a proof of concept."* It also requires **Xcode 26 beta** with
`xcode-select`, and `macOS ... is untested with Liquid Glass`. Platform views
also carry real scroll/compositing cost. Version is still `0.1.1` and the repo
has not been pushed since 2026-02-05. **Not production-safe.**

### 3.3 Theming / design tokens

| Package | Version | Stars | Likes | Score | Verdict |
| --- | --- | --- | --- | --- | --- |
| [theme_tailor](https://pub.dev/packages/theme_tailor) | 4.0.2 (2026-11-03) | 86 | 228 | **160/160** | Codegen for `ThemeExtension` — kills boilerplate incl. `lerp`/`copyWith` |
| [flex_color_scheme](https://pub.dev/packages/flex_color_scheme) | 9.0.0 (2026-09-15) | 1198 | **3245** | 150/160 | Excellent, but Material-centric; overkill for a Cupertino look |

### 3.4 Screenshot / store tooling

| Tool | Version | Stars/Likes | Verdict |
| --- | --- | --- | --- |
| [fastlane frameit](https://docs.fastlane.tools/actions/frameit/) | — | **42,538★** MIT, pushed 2026-11-28 | Industry standard device framing. Ruby dependency |
| [flutter_native_splash](https://pub.dev/packages/flutter_native_splash) | — | 9820 likes, 150/160 | Splash screens, not screenshots |
| [device_frame](https://pub.dev/packages/device_frame) | — | 165 likes, 140/160 | Pure-Dart frames; usable inside widget tests |
| [device_preview](https://pub.dev/packages/device_preview) | — | 4268 likes, **60/160** | Popular but poorly scored/maintained |
| [screenshots](https://pub.dev/packages/screenshots) | — | 98 likes, **35/160** | Effectively abandoned |

**You already have a better pipeline than any of these**: `tool/screenshots_test.dart`
+ `tool/make_store_shots.py` (per `CLAUDE.md`). Keep it — it is offline,
deterministic and dependency-free. Just update the canvas sizes.

**Required App Store screenshot sizes** (from
[Apple's screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/screenshot-specifications/)):

```
iPhone 6.9"   1290 × 2796  or  1320 × 2868   (portrait)
iPhone 6.5"   1242 × 2688  /  1284 × 2778
iPhone 6.1"   1179 × 2556  /  1206 × 2622
iPad 13"      2064 × 2752  or  2048 × 2732
```

---

## 4. Building a Liquid-Glass surface in pure Flutter

### 4.1 The widget pattern

The recipe is: **squircle clip → backdrop blur → saturation boost → gradient
sheen → hairline border → optional specular highlight**. Note `ClipRSuperellipse`
rather than `ClipRRect` — this is what makes the corners read as Apple's.

```dart
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';

/// One Liquid-Glass-like surface. Costs ONE backdrop copy — budget accordingly.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 28,
    this.sigma = 20,          // 'regular' rung of the ladder
    this.saturation = 1.6,    // vibrancy: pull colour forward
    this.dark = false,
    this.clear = false,       // clear variant over photos/video
  });

  final Widget child;
  final double radius, sigma, saturation;
  final bool dark, clear;

  @override
  Widget build(BuildContext context) {
    // Saturation matrix: boosts chroma, preserves luma (Rec.709 weights).
    const lr = 0.2126, lg = 0.7152, lb = 0.0722;
    final s = saturation;
    final satMatrix = <double>[
      (1 - s) * lr + s, (1 - s) * lg,     (1 - s) * lb,     0, 0,
      (1 - s) * lr,     (1 - s) * lg + s, (1 - s) * lb,     0, 0,
      (1 - s) * lr,     (1 - s) * lg,     (1 - s) * lb + s, 0, 0,
      0,                0,                0,                1, 0,
    ];

    final tint = clear
        ? (dark ? const Color(0x00000000) : const Color(0x59000000)) // 35% dim
        : (dark ? const Color(0x6B1C1C1E) : const Color(0x9EFFFFFF));

    return ClipRSuperellipse(            // Apple squircle, not a circular arc
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.compose(
          outer: ui.ColorFilter.matrix(satMatrix),
          inner: ui.ImageFilter.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            tileMode: TileMode.clamp,    // avoid edge bleed artefacts
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            // Vertical sheen: brighter at the top edge, like real glass.
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? const [Color(0x24FFFFFF), Color(0x05FFFFFF)]
                  : const [Color(0x5CFFFFFF), Color(0x0AFFFFFF)],
            ),
            color: tint,
            border: Border.all(
              color: dark ? const Color(0x38FFFFFF) : const Color(0x8CFFFFFF),
              width: 0.5,                 // hairline; do not exceed 1
            ),
            borderRadius: BorderRadius.circular(radius),
          ),
          child: child,
        ),
      ),
    );
  }
}
```

Two details that matter:

- **`tileMode: TileMode.clamp`** — without it, a blur at a widget edge samples
  transparent black and you get a dark halo.
- **`ImageFilter.compose`** — applies saturation *and* blur in one filter, so you
  pay one backdrop copy instead of nesting two `BackdropFilter`s.

### 4.2 Performance pitfalls — the part that breaks apps

**The unit of cost is the backdrop copy, not the widget.** Every independent
`BackdropFilter` copies the backdrop texture before it can blur it.

Verified guidance:

1. **Budget 1–2 backdrop copies per frame.** Use `BackdropGroup` +
   `BackdropFilter.grouped` (Flutter 3.32+) so sibling blurs share one copy.
   `liquid_glass_renderer` logs a debug warning when a frame makes more than one
   independent copy — a good signal of the intended budget.
2. **Never put a `BackdropFilter` inside a `ListView`/`GridView` item.** Each row
   becomes its own copy; cost scales with row count and you will drop frames.
   Put *one* blurred bar above the list instead.
3. **Blur cost is non-monotonic.** Impeller picks a power-of-two downsample from
   the blur's device-space size and only starts downsampling above
   **~5.8 device pixels**, so *very small blurs can cost more than moderate ones*.
   Don't "optimise" by setting `sigma: 2`.
4. **Keep the blurred area small.** Cost grows with covered area — blur a 56 pt
   bar, not the full screen.
5. **Don't animate blur sigma or blend-group geometry per frame.** Animate
   opacity/position of an already-blurred layer instead.
6. **Impeller vs Skia:** Impeller is the default on iOS and is the only backend
   where these effects are predictable; `liquid_glass_renderer`'s full path
   *requires* Impeller + Flutter GPU. Skia (legacy, `--no-enable-impeller`) has
   shader-jank behaviour you don't want. Flutter web = fallback only.
7. **`saveLayer` is the hidden tax.** Flutter's own
   [performance best practices](https://docs.flutter.dev/perf/best-practices)
   calls `saveLayer()` "an expensive operation" and notes "other widgets or
   packages that you use might call it behind the scenes" — `Opacity`,
   `ShaderMask`, `ColorFilter`, and clipping all can. Prefer
   `AnimatedOpacity`-free designs, `Color.withValues(alpha:)` on paints, and
   `clipBehavior: Clip.hardEdge` over anti-aliased clips with save layers.
8. **Low-power fallback:** a `FakeGlass`-style fallback still pays the copy and
   blur. When the device is thermally throttled or in Low Power Mode, draw an
   **opaque** surface instead.
9. **Respect accessibility:** `MediaQuery.of(context).disableAnimations` and
   `highContrast`; Apple notes Liquid Glass appearance changes when users enable
   *Reduce Transparency* or *Increase Contrast*. Fall back to opaque fills — this
   is also an App Store accessibility win.
10. **Pre-warm shaders.** First glass paint costs extra; `liquid_glass_renderer`
    exposes `LiquidGlass.precache()`. For hand-rolled blur, render one offscreen
    glass surface during the splash.

---

## 5. Theme architecture: `ThemeExtension` vs custom `InheritedWidget`

### The decision

For **many swappable themes added later by configuration**:

> **Use ONE immutable token class, delivered through `ThemeExtension`, with themes
> as *data instances* (loadable from JSON) held in a registry.**

This is the key insight that resolves the question: **`ThemeExtension` is keyed by
runtime `Type`, not by theme.** Adding 50 themes does **not** mean 50 extension
classes — it means one `GlassTokens extends ThemeExtension<GlassTokens>` and 50
*instances*. So the common objection to `ThemeExtension` ("it doesn't scale to
many themes") is simply false.

| Criterion | `ThemeExtension` | Custom `InheritedWidget` |
| --- | --- | --- |
| Themes as runtime data (JSON) | ✅ instances are plain objects | ✅ |
| Animated theme switching | ✅ **free `lerp` via `Theme`** | ❌ hand-rolled |
| Works with stock Cupertino/Material widgets | ✅ same `ThemeData` | ❌ parallel system |
| Boilerplate | moderate (fix with `theme_tailor`) | low |
| Lookup | `Theme.of(context).extension<T>()!` | `AppTokens.of(context)` |
| Rebuild granularity | whole-`Theme` dependents | can use `InheritedModel` for per-aspect |
| Requires a Material/Cupertino ancestor | yes | no |

**Decisive factor: `lerp`.** Switching themes without `ThemeExtension` means
writing interpolation by hand for every token. With it, cross-fades are free and
correct. Use a custom `InheritedWidget` only if you drop `MaterialApp` entirely —
and `rot_day` already has `uses-material-design: true`.

### Recommended skeleton

```dart
// lib/style/tokens.dart
import 'package:flutter/material.dart';

@immutable
class GlassTokens extends ThemeExtension<GlassTokens> {
  const GlassTokens({
    required this.id,
    required this.name,
    required this.blurSigma,
    required this.glassTint,
    required this.glassBorder,
    required this.radiusCard,
    required this.radiusBar,
    required this.accent,
    required this.label,
    required this.labelSecondary,
    required this.background,
  });

  final String id, name;
  final double blurSigma, radiusCard, radiusBar;
  final Color glassTint, glassBorder, accent, label, labelSecondary, background;

  /// Themes arrive as configuration — bundled JSON, so it works offline.
  factory GlassTokens.fromJson(Map<String, dynamic> j) => GlassTokens(
        id: j['id'] as String,
        name: j['name'] as String,
        blurSigma: (j['blurSigma'] as num).toDouble(),
        radiusCard: (j['radiusCard'] as num).toDouble(),
        radiusBar: (j['radiusBar'] as num).toDouble(),
        glassTint: _c(j['glassTint']),
        glassBorder: _c(j['glassBorder']),
        accent: _c(j['accent']),
        label: _c(j['label']),
        labelSecondary: _c(j['labelSecondary']),
        background: _c(j['background']),
      );

  static Color _c(Object? v) => Color(int.parse(v! as String, radix: 16));

  @override
  GlassTokens copyWith({double? blurSigma, Color? accent /* ... */}) =>
      GlassTokens(
        id: id, name: name,
        blurSigma: blurSigma ?? this.blurSigma,
        glassTint: glassTint, glassBorder: glassBorder,
        radiusCard: radiusCard, radiusBar: radiusBar,
        accent: accent ?? this.accent,
        label: label, labelSecondary: labelSecondary, background: background,
      );

  @override
  GlassTokens lerp(GlassTokens? other, double t) {
    if (other == null) return this;
    return GlassTokens(
      id: t < 0.5 ? id : other.id,
      name: t < 0.5 ? name : other.name,
      blurSigma: lerpDouble(blurSigma, other.blurSigma, t)!,
      radiusCard: lerpDouble(radiusCard, other.radiusCard, t)!,
      radiusBar: lerpDouble(radiusBar, other.radiusBar, t)!,
      glassTint: Color.lerp(glassTint, other.glassTint, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      label: Color.lerp(label, other.label, t)!,
      labelSecondary: Color.lerp(labelSecondary, other.labelSecondary, t)!,
      background: Color.lerp(background, other.background, t)!,
    );
  }
}

/// Ergonomic access: `context.glass.radiusCard`
extension GlassTokensX on BuildContext {
  GlassTokens get glass => Theme.of(this).extension<GlassTokens>()!;
}
```

```dart
// lib/style/theme_registry.dart — themes added later by configuration
class ThemeRegistry {
  ThemeRegistry(this._themes);
  final Map<String, GlassTokens> _themes;

  /// Bundled assets => offline-safe. Add a theme by adding a JSON file.
  static Future<ThemeRegistry> load(List<String> assetPaths) async {
    final map = <String, GlassTokens>{};
    for (final p in assetPaths) {
      final t = GlassTokens.fromJson(
          jsonDecode(await rootBundle.loadString(p)) as Map<String, dynamic>);
      map[t.id] = t;
    }
    return ThemeRegistry(map);
  }

  GlassTokens byId(String id) => _themes[id] ?? _themes.values.first;
  Iterable<GlassTokens> get all => _themes.values;
}

ThemeData buildTheme(GlassTokens t, Brightness b) => ThemeData(
      brightness: b,
      scaffoldBackgroundColor: t.background,
      // iOS: leave fontFamily null so SF Pro (San Francisco) is used.
      fontFamily: null,
      extensions: [t],
    );
```

Wire it with `MaterialApp(theme: buildTheme(light, Brightness.light),
darkTheme: buildTheme(dark, Brightness.dark), themeMode: userChoice)`. Theme
changes then cross-fade automatically because `lerp` exists.

If the boilerplate above annoys you, [`theme_tailor` 4.0.2](https://pub.dev/packages/theme_tailor)
(160/160, updated 2026-11-03) generates `copyWith`/`lerp` from an annotated class.

---

## 6. Notes specific to this project (`rot_day`)

Reading `pubspec.yaml`, `CLAUDE.md` and `lib/style/palette.dart`:

1. **SDK bump required.** `pubspec.yaml` has `sdk: ^3.10.0`.
   `liquid_glass_renderer` needs `>=3.13.0`, and Flutter 3.47 → Dart 3.13,
   Flutter 3.50 → Dart 3.14. Move to `sdk: ^3.14.0` on Flutter 3.50.1.
2. **No dark theme exists yet.** `palette.dart` says *"The game has one look on
   purpose, so there is no dark version."* The light+dark requirement contradicts
   that comment — the comment needs updating and a dark palette needs authoring.
3. **Determinism is unaffected.** Theming touches no part of `Prng`,
   `Level.daily`, `dailyNumber`, or the `Drink`/`GlassShape` enum order. The
   "same glass everywhere today" rule in `CLAUDE.md` is safe. **Do not** let a
   theme change the enum order or any generation parameter.
4. **Fonts.** Nunito (400–900) is bundled and covers Vietnamese. Keep it for
   brand/game headings, but for iOS-native chrome set `fontFamily: null` so SF Pro
   renders — Apple says *"don't embed system fonts"*, and SF Pro covers Vietnamese
   diacritics fully. Do **not** add SF Pro TTFs to `assets/`.
5. **Offline.** Everything recommended here is compile-time or bundled-asset
   based. No network calls.
6. **4+ rating.** No change — glass styling carries no content implications. Keep
   `milkTea` as the last `Drink`.
7. **Can't test locally.** Per `CLAUDE.md`, this machine has no Android SDK/Java;
   verification is `flutter analyze`, `flutter test`, `flutter build web` with the
   `D:\WORK\AI\tools` env vars set. **Note: `flutter build web` will NOT show real
   glass** — web falls back. Real verification needs the Codemagic iOS build.

---

## 7. RECOMMENDED STACK

Assuming: offline, App Store review, light + dark, EN + VI, iPhone **and** iPad,
smooth performance.

### Packages

```yaml
environment:
  sdk: ^3.14.0            # Flutter 3.50.1 / Dart 3.14.0

dependencies:
  flutter: {sdk: flutter}
  flutter_localizations: {sdk: flutter}
  intl: any
  shared_preferences: ^2.5.3

dev_dependencies:
  flutter_test: {sdk: flutter}
  flutter_lints: ^6.0.0
  flutter_launcher_icons: ^0.14.4
  theme_tailor: ^4.0.2          # OPTIONAL: codegen for token lerp/copyWith
```

**Deliberately adding no glass package.** Rationale:

- `liquid_glass_renderer` **1.0.0-dev.3** is a prerelease whose README says
  "not yet battle-tested in production", requires the **preview** Flutter GPU API
  plus an `Info.plist` opt-in, and rewrote its whole API in this dev cycle.
  Against an App Store deadline on a game that must run on older iPhones, that is
  an unacceptable dependency. **Revisit at stable 1.0.**
- `cupertino_native` is self-described as a "proof of concept", needs Xcode 26
  beta, and uses platform views (scroll cost). **Reject.**
- `glassmorphism` / `glass_kit` wrap ~15 lines of `BackdropFilter` that you need
  to control precisely anyway. **Not worth a dependency.**
- Flutter `stable` already ships the two things that actually sell the look:
  **`ClipRSuperellipse`/`RoundedSuperellipseBorder`** (real Apple squircles) and
  **`BackdropGroup`/`BackdropFilter.grouped`** (shared backdrop copies).

So: **hand-roll `GlassSurface` (§4.1) on stock Flutter 3.50.1.** ~60 lines, zero
dependency risk, full performance control, works offline, and no App Store
surprises.

If you want a flagship glass moment later, add `liquid_glass_renderer` behind a
runtime flag on **one** screen only, defaulting off.

### Token values to ship

```dart
// Radii (ClipRSuperellipse — Apple squircle, NOT ClipRRect)
radiusControlSmall =  8    radiusAlert  = 14   // Apple-exact
radiusControl      = 12    radiusCard   = 16
radiusSheet        = 20    radiusBar    = 28   capsule = h / 2

// Spacing (4-pt base)
4, 8, 12, 16, 20, 24, 32, 48        screenMargin = 16   // Apple-exact
minTouchTarget = 44.0               // Apple-exact, enforce in tests
buttonHeight   = 44.0

// Blur ladder (anchored on Apple's 10.0 nav bar / 30.0 dialog)
ultraThin 6   thin 10   regular 20   thick 30   clearDim = 0.35
saturation = 1.6   borderWidth = 0.5

// Shadows
raised   0x14000000 / blur  8 / (0, 2)
floating 0x1F000000 / blur 16 / (0, 4)
bar      0x24000000 / blur 20 / (0, 6)
modal    0x33000000 / blur 32 / (0, 8)
```

**Accents — use Apple's current unified palette, not `CupertinoColors`:**

```dart
systemBlue   light 0xFF0088FF   dark 0xFF0091FF
systemIndigo light 0xFF6155F5   dark 0xFF6D7CFF
systemTeal   light 0xFF00C3D0   dark 0xFF00D2E0
systemGreen  light 0xFF34C759   dark 0xFF30D158
systemOrange light 0xFFFF8D28   dark 0xFFFF9230   // amber-friendly
systemRed    light 0xFFFF383C  dark 0xFFFF4245
```

**Semantics (light / dark):**

```dart
label            0xFF000000 / 0xFFFFFFFF
secondaryLabel   0x993C3C43 / 0x99EBEBF5
tertiaryLabel    0x4C3C3C43 / 0x4CEBEBF5
separator        0x493C3C43 / 0x99545458
background       0xFFFFFFFF / 0xFF000000
backgroundSec    0xFFF2F2F7 / 0xFF1C1C1E
backgroundTer    0xFFFFFFFF / 0xFF2C2C2E
fill             0x33787880 / 0x5B787880
// dark ELEVATED (modals/sheets) — don't skip these:
elevatedSec      0xFFFFFFFF / 0xFF2C2C2E
elevatedTer      0xFFFFFFFF / 0xFF3A3A3C
```

For `rot_day` specifically, keep the warm café identity by mapping the brand
amber `#F2A516` to the accent slot and deriving a dark variant around
`#FFB340`-ish, rather than adopting systemBlue wholesale.

### Typography

Use the **Large (default)** ramp from §2.1 verbatim, driven by
`MediaQuery.textScalerOf(context)`. SF Pro via `fontFamily: null` on iOS;
Nunito for game/brand headings only. Test VI diacritics at AX3 — Vietnamese
stacked marks (ế, ộ, ữ) clip when `height` is set below ~1.2, so keep the HIG
leading ratios (e.g. Body 17/22 → `height: 22/17 ≈ 1.294`).

### iPad

Liquid Glass chrome must not stretch edge-to-edge. Constrain content to a max
width (~700 pt) and center; use `NavigationSplitView`-equivalent two-pane layout
only if the game gains a content list. Respect safe areas for the Dynamic Island.

### Verification checklist

```powershell
$t='D:\WORK\AI\tools'
$env:TEMP="$t\tmp"; $env:TMP="$t\tmp"
$env:APPDATA="$t\appdata"; $env:LOCALAPPDATA="$t\localappdata"
$env:PUB_CACHE="$t\pub-cache"; $env:Path="$t\flutter\bin;$env:Path"
flutter analyze; flutter test; flutter build web
```
Plus, on a real device via Codemagic: check 120 Hz scroll with the glass bar
present, Reduce Transparency ON, Increase Contrast ON, dark mode, AX3 text, and
VI locale.

---

## 8. What I could NOT verify

1. **Apple's actual Liquid Glass blur sigma, saturation and vibrancy numbers.**
   Not published; `UIGlassEffect`/`UIBlurEffect` internals are private. The only
   official number is the **35% clear-variant dimming**. My ladder is calibrated
   from Flutter's Cupertino constants (10.0 nav bar, 30.0 dialog), not from Apple.
2. **An official numeric corner-radius table.** Apple describes corners as
   *concentric* and system-masked, and ships `ConcentricRectangle` /
   `UICornerConfiguration` instead of publishing values. Only the Flutter
   dialog `14.0` is a hard number.
3. **`iOS 27`-specific HIG revisions to Materials.** The Materials page change log
   still ends at 2025-09-09, so I could find **no evidence that Liquid Glass
   guidance changed for iOS 27**. Treat "iOS 26 Liquid Glass" and "iOS 27 Liquid
   Glass" as the same material system.
4. **`web_search` was unavailable** this session (no `DEEPSEEK_API_KEY`), and
   `web_fetch` failed on every URL (proxy). All data above came from PowerShell
   `Invoke-WebRequest` against Apple's HIG JSON API, raw.githubusercontent.com,
   api.github.com, pub.dev API, and `storage.googleapis.com`. No third-party blog
   posts were consulted, which is why §2.3 has gaps rather than guesses.
5. **No runtime verification.** Nothing here was compiled or rendered; this
   machine cannot build iOS. Treat the code in §4.1 and §5 as reviewed-but-untested.

*Previously listed here and since resolved:* Dynamic Type AX4/AX5 rows and the
iOS/iPadOS/visionOS SF Pro tracking table are both now verified from the HIG tab
payloads and appear in §2.1.

### Primary sources

- [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- [HIG Typography](https://developer.apple.com/design/human-interface-guidelines/typography)
- [HIG Color](https://developer.apple.com/design/human-interface-guidelines/color)
- [HIG Layout](https://developer.apple.com/design/human-interface-guidelines/layout)
- [HIG App Icons](https://developer.apple.com/design/human-interface-guidelines/app-icons)
- [HIG Buttons](https://developer.apple.com/design/human-interface-guidelines/buttons) · [Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)
- [Adopting Liquid Glass](https://developer.apple.com/documentation/TechnologyOverviews/adopting-liquid-glass)
- [Apple Developer Releases](https://developer.apple.com/news/releases/)
- [App Store screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/screenshot-specifications/)
- [flutter/flutter stable `cupertino/colors.dart`](https://github.com/flutter/flutter/blob/stable/packages/flutter/lib/src/cupertino/colors.dart)
- [Flutter performance best practices](https://docs.flutter.dev/perf/best-practices)
- [liquid_glass_renderer](https://pub.dev/packages/liquid_glass_renderer) · [liquid_glass_widgets](https://pub.dev/packages/liquid_glass_widgets) · [cupertino_native](https://pub.dev/packages/cupertino_native) · [theme_tailor](https://pub.dev/packages/theme_tailor)
