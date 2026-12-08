# Golden Slice

> Toast, but make it *golden.*

**Golden Slice** is a premium, fully interactive toast-bar ordering experience built with **Flutter** and **Dart**. Guests toast a slice, butter it, stack toppings, add a top slice and have their order wrapped for pick-up, all in one playful, tactile interface that runs on **Android, iOS and the web** from a single codebase.

![Flutter](https://img.shields.io/badge/Flutter-3.27-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.6-0175C2?logo=dart&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web-E59D3E)
![Version](https://img.shields.io/badge/version-1.0.0-24170E)

---

## Table of Contents

1. [Overview](#overview)
2. [Project Objectives](#project-objectives)
3. [Features](#features)
4. [Technologies Used](#technologies-used)
5. [UI/UX Design](#uiux-design)
6. [Project Architecture](#project-architecture)
7. [Installation](#installation)
8. [Getting Started](#getting-started)
9. [Project Structure](#project-structure)
10. [Configuration](#configuration)
11. [Screenshots & Preview](#screenshots--preview)
12. [Video Presentation](#video-presentation)
13. [Performance & Optimization](#performance--optimization)
14. [Responsive Design](#responsive-design)
15. [Security](#security)
16. [Future Improvements](#future-improvements)
17. [Author](#author)
18. [License](#license)

---

## Overview

Golden Slice reimagines food ordering as a hands-on ritual. Instead of a static list of products, the customer works directly in a small kitchen scene: a retro toaster, a wooden cutting board, a butter dish, a tray of toppings and a paper receipt that updates as the order grows.

Every illustration in the app (bread, toppings, toaster, board, knife and wrapping paper) is drawn in code with Flutter's `CustomPainter`. No image assets are used. This keeps the app lightweight and lets every element follow the user's chosen theme colors in real time.

The app is fully client-side: the menu catalogue is defined in code, and order history and appearance preferences are stored on the device.

---

## Project Objectives

| Objective | How it is addressed |
| --- | --- |
| **Make ordering delightful** | A tactile build flow with toasting, spreading, drop-in and wrapping animations, plus haptic feedback. |
| **Keep pricing transparent** | A live receipt itemizes every component and animates the running total. |
| **Offer personalization** | A Studio screen with accent presets, a custom color mixer, canvas tones and light/dark/system modes. |
| **Deliver one codebase for every screen** | A Flutter build for Android, iOS and the web, with layouts that adapt from phones to desktops. |
| **Stay maintainable** | A feature-based folder structure, small focused controllers, design tokens and automated tests. |

---

## Features

### Toast builder
- **Interactive toaster:** tap to toast. The lever presses down, the slots glow, heat waves rise and the slice pops up with an elastic bounce.
- **Toast shades:** choose *Light*, *Golden* or *Bold*. The crumb color changes to match, and the toaster dial follows the selection.
- **Four breads:** Sourdough, Brioche, Dark rye and Multigrain, each with its own colors and texture.
- **Butter station:** tap the butter dish and an animated knife spreads butter across the slice.
- **Eleven ingredients:** butter, strawberry jam, whipped ricotta, avocado, fried egg, smoked salmon, banana, blueberries, strawberries, wildflower honey and chili flakes. Honey is drizzled progressively.
- **Two ways to add toppings:** tap a tray item to add or remove it, or long-press and drag it onto the board.
- **Top slice:** tap the toaster again to stack a second slice.
- **Undo and start over** controls, with a limit of eight toppings per toast.

### Live receipt
- Itemized lines for the bread, every topping and the top slice, each removable from the receipt.
- An **"Added"** highlight showing the latest ingredient and its description.
- An animated total counter, a zig-zag paper edge and a running order number.
- A compact receipt bar on phones that opens the full receipt in a bottom sheet.

### Wrap & order
- **Wrap it up** slides gingham-trimmed paper over the board and stamps a branded sticker.
- A blurred-backdrop confirmation, *"Order N° 042 is wrapped."*, shows the pick-up time (12 minutes after ordering) and greets the customer by name.
- **Make another** or **Close**. Closing opens the order history.

### Menu
- Six signature recipes: *Sunrise, Berry Bliss, Golden Hour, Nordic Club, Garden Party* and *Sweetheart*.
- Filter chips: **All, Bestseller, Sweet, Savory, Vegetarian**.
- A detail page with a shared-element **Hero** transition, an ingredient breakdown and two actions: **Customize** (load it into the builder) or **Wrap it up** (order it as is).

### Orders
- Saved order history with painted thumbnails, pick-up status and item summaries.
- Statistics: number of orders, total spent and favourite ingredient.
- **Swipe to delete** with an **Undo** action, and **Reorder** straight into the builder.

### Studio (theme customization)
- **Eight accent presets:** Golden Hour, Cherry Jam, Paprika, Matcha, Blueberry, Fig, Espresso and Lagoon.
- **Custom mixer:** hue, saturation and brightness sliders, with the hex value ready to copy.
- **Five canvas tones:** Cream, Linen, Blush, Mint and Mist.
- **Appearance modes:** Light, Dark or System, plus a toggle for the diner checkerboard background.
- **Personal name** used in the order confirmation.
- **Reset theme** and **Clear orders** (with confirmation).
- All color changes animate smoothly across every screen, including the toaster body and knife handle.

### Experience details
- An animated splash screen (tap to skip).
- A floating, pill-shaped bottom navigation bar with an order-count badge.
- An "open now" status pill based on the toast bar's hours (7am–3pm).
- Semantic labels on custom interactive elements for screen-reader support.

---

## Technologies Used

| Technology | Version | Purpose |
| --- | --- | --- |
| [Flutter](https://flutter.dev) | 3.27.3 (stable) | Cross-platform UI framework |
| [Dart](https://dart.dev) | SDK `^3.6.1` | Programming language |
| [provider](https://pub.dev/packages/provider) | `^6.1.5+1` | State management with `ChangeNotifier` |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | `^2.5.3` | Local persistence of theme settings and orders |
| [google_fonts](https://pub.dev/packages/google_fonts) | `6.2.1` | Bricolage Grotesque, Instrument Serif and DM Sans |
| [cupertino_icons](https://pub.dev/packages/cupertino_icons) | `^1.0.8` | iOS-style icon font |
| Material 3 | built in | Base design system and components |
| `CustomPainter` / `dart:ui` | built in | All illustrations and gradients |

**Development tools**

| Tool | Purpose |
| --- | --- |
| [flutter_test](https://api.flutter.dev/flutter/flutter_test/flutter_test-library.html) | Unit and widget testing |
| [fake_async](https://pub.dev/packages/fake_async) | Deterministic testing of timed toasting logic |
| [flutter_lints](https://pub.dev/packages/flutter_lints) `^5.0.0` | Recommended static-analysis rules |

---

## UI/UX Design

### Visual identity
- **Palette:** a warm cream canvas, espresso-brown ink and a signature honey-gold accent (`#D98E04`). Every accent preset and canvas tone has light and dark variants.
- **Typography:** a three-font system:
  - **Bricolage Grotesque** for chunky display headlines.
  - **Instrument Serif** *italic* for the signature accent word ("Build your *golden* slice.").
  - **DM Sans** for body copy and labels.
- **Diner checkerboard:** a theme-tinted checkered backdrop with a soft radial fade keeps attention on the content.
- **Tactile surfaces:** glossy gradient buttons with layered shadows, paper receipts with torn edges and rounded cards with soft elevation.

### Motion
| Interaction | Animation |
| --- | --- |
| Toasting | Lever travel, slot glow, heat shimmer, gentle toaster shake |
| Toast ready | Elastic pop-up of the slice; the slice drops onto the board |
| Toppings | Drop-in with scale and fade; progressive butter spread and honey drizzle |
| Prices | Rolling number transitions |
| Wrapping | Paper slides up, then a sticker stamps with an elastic bounce |
| Navigation | Cross-fade and slide between tabs; Hero transition into recipe details |
| Theme | Animated color interpolation of every design token |

### Interaction principles
- **Press feedback everywhere:** interactive elements scale down slightly when pressed and give a light haptic tick.
- **Gentle guidance:** contextual hints ("tap to toast", "tap for a top slice") and friendly snack bars explain why an action isn't available yet.
- **Forgiving actions:** undo for the last topping, undo for deleted orders and confirmation before clearing history.

---

## Project Architecture

Golden Slice follows a **feature-first** architecture with a clear separation between design system, data, drawing code and presentation.

```mermaid
flowchart TD
    main[main.dart] --> app[GoldenSliceApp]
    app --> providers{{MultiProvider}}
    providers --> TC[ThemeController]
    providers --> OS[OrderStore]
    providers --> BC[BuilderController]
    providers --> SC[ShellController]
    TC --> theme[AppTheme + GsTokens]
    theme --> ui[MaterialApp]
    ui --> splash[SplashScreen] --> shell[AppShell]
    shell --> home[Home] & menu[Menu] & build[Builder] & orders[Orders] & studio[Studio]
    TC & OS -.persist.-> prefs[(SharedPreferences)]
```

| Layer | Responsibility |
| --- | --- |
| **Design system** (`core/theme`) | `GsTokens` is a `ThemeExtension` holding every brand color and implements `lerp` for animated theme changes. `ThemeController` holds and saves user preferences. `AppTheme` builds the light and dark `ThemeData`. |
| **Data** (`data`) | `Catalog` defines breads, ingredients, recipes and pricing. `OrderStore` places, numbers, saves and restores orders. |
| **State** (`features/*/…_controller.dart`) | `BuilderController` is a small state machine (`empty → toasting → ready → wrapped`) for the toast in progress. `ShellController` handles tab navigation and requests between tabs. |
| **Painting** (`painting`) | Pure `CustomPainter` classes for the slice, toppings, ingredient icons, toaster, board, knife and butter dish. |
| **Presentation** (`features`, `widgets`) | Screens and reusable widgets that read state with `provider` (`watch`, `select`, `read`). |

**Key decisions**
- **Every tab stays loaded.** The shell keeps all tabs in a stack and switches their opacity, so scroll position and builder state survive navigation. Hidden tabs have their animations paused.
- **Dependency injection for testing.** `GoldenSliceApp` accepts optional `SharedPreferences`, a `BuilderController` with a custom toast duration, and a `showSplash` flag.

---

## Installation

### Prerequisites

| Requirement | Notes |
| --- | --- |
| Flutter SDK | 3.27 or newer (stable channel), bundling Dart 3.6+ |
| Android | Android Studio with an Android SDK and an emulator or device |
| iOS | macOS with Xcode and CocoaPods |
| Web | Google Chrome or Microsoft Edge |

Verify your environment:

```bash
flutter --version
flutter doctor
```

### Setup

```bash
# 1. Open the project folder
cd golden_slice

# 2. Install dependencies
flutter pub get
```

---

## Getting Started

### Run in development

```bash
# List available devices
flutter devices

# Run on the default device
flutter run

# Run on a specific target
flutter run -d chrome        # Web
flutter run -d edge          # Web (Microsoft Edge)
flutter run -d <device-id>   # Android or iOS device/emulator
```

### Quality checks

```bash
flutter analyze   # Static analysis (flutter_lints)
flutter test      # Unit and widget tests
```

The test suite covers:

| File | Scope |
| --- | --- |
| `test/logic_test.dart` | Builder state machine and pricing, topping limit, recipe pricing, order numbering and persistence, theme persistence and reset |
| `test/app_flow_test.dart` | Full build → top → wrap → "Make another" flow, accent preset recoloring, wide-layout rendering without overflow |

### Production builds

```bash
flutter build web --release        # Output: build/web
flutter build apk --release        # Output: build/app/outputs/flutter-apk/
flutter build appbundle --release  # Google Play bundle
flutter build ios --release        # Requires macOS + Xcode
```

To preview the web build locally with any static file server, for example:

```bash
python -m http.server 5195 --directory build/web
# then open http://localhost:5195
```

---

## Project Structure

```text
golden_slice/
├── lib/
│   ├── main.dart                     # Entry point: loads preferences, launches the app
│   ├── app.dart                      # Providers + MaterialApp (light/dark themes)
│   ├── core/
│   │   └── theme/
│   │       ├── app_theme.dart        # Builds ThemeData from the user's settings
│   │       ├── palettes.dart         # Accent presets, canvas tones, color helpers
│   │       ├── theme_controller.dart # Saved appearance settings
│   │       ├── tokens.dart           # GsTokens ThemeExtension (design tokens)
│   │       └── typography.dart       # Display, serif accent and label styles
│   ├── data/
│   │   ├── catalog.dart              # Breads, ingredients, recipes, pricing
│   │   └── order_store.dart          # Order model, history, numbering, saving
│   ├── painting/
│   │   ├── food_painters.dart        # Slice, toppings and ingredient icons
│   │   └── kitchen_painters.dart     # Toaster, cutting board, knife, butter dish
│   ├── widgets/
│   │   ├── common.dart               # Checker background, Pressable, GsButton, cards…
│   │   └── toast_art.dart            # Toast illustration and drop-in animations
│   └── features/
│       ├── splash/                   # Animated intro
│       ├── shell/                    # Tab shell, floating nav bar, ShellController
│       ├── home/                     # Hero, signatures carousel, how-it-works, visit card
│       ├── menu/                     # Filterable grid, recipe cards, detail page
│       ├── builder/                  # BuilderController, screen and station widgets
│       │   └── widgets/              # Toaster, board, tray, receipt, order dialog
│       ├── orders/                   # History, stats, swipe-to-delete, reorder
│       └── studio/                   # Theme customization and profile
├── test/
│   ├── logic_test.dart               # Controller and store unit tests
│   └── app_flow_test.dart            # End-to-end widget tests
├── android/  ios/  web/              # Platform projects
├── analysis_options.yaml             # Lint configuration
└── pubspec.yaml                      # Package manifest
```

---

## Configuration

Golden Slice needs **no environment variables, API keys or backend**. Business data and behavior are configured in code:

| What | Where | Default |
| --- | --- | --- |
| Breads, ingredients, prices, recipes | `lib/data/catalog.dart` | 4 breads, 11 ingredients, 6 recipes |
| Top-slice price | `Catalog.topSlicePrice` | `$2.00` |
| Maximum toppings per toast | `BuilderController.maxLayers` | `8` |
| Toasting duration | `BuilderController(toastDuration: …)` | `1700 ms` |
| First order number | `OrderStore` | `42` (shown as `N° 042`) |
| Pick-up delay | `OrderStore.place` | `+12 minutes` |
| Opening hours | `OpenPill.isOpen` in `lib/widgets/common.dart` | 7am – 3pm |
| Accent presets and canvas tones | `lib/core/theme/palettes.dart` | 8 accents, 5 canvases |
| Default theme mode | `ThemeController` | Light |

### Locally stored keys (`SharedPreferences`)

| Key | Content |
| --- | --- |
| `gs.accent` | Accent color (ARGB integer) |
| `gs.canvas` | Canvas tone id |
| `gs.mode` | Theme mode index |
| `gs.checker` | Checkerboard background toggle |
| `gs.orders` | Order history (JSON) |
| `gs.nextOrder` | Next order number |
| `gs.name` | Customer display name |

### Fonts
Fonts are fetched at runtime by `google_fonts` and cached afterwards. For fully offline builds, download the `.ttf` files into an `assets/` folder and declare them in `pubspec.yaml`. `google_fonts` will then use the bundled files.

---

## Screenshots & Preview

No screenshots are included in the repository yet. To add them, run the app, capture the main screens and place the images in a `docs/screenshots/` folder:

| Screen | Suggested file |
| --- | --- |
| Splash | `docs/screenshots/splash.png` |
| Home | `docs/screenshots/home.png` |
| Toast builder | `docs/screenshots/builder.png` |
| Order wrapped | `docs/screenshots/wrapped.png` |
| Menu & recipe detail | `docs/screenshots/menu.png` |
| Orders | `docs/screenshots/orders.png` |
| Studio (light & dark) | `docs/screenshots/studio.png` |

Then reference them here, for example: `![Toast builder](docs/screenshots/builder.png)`.

---

## Video Presentation

No video presentation is included in the repository yet. Once one is recorded, add a link or thumbnail here, for example:

```markdown
[![Golden Slice demo](docs/screenshots/builder.png)](<video-url>)
```

---

## Performance & Optimization

- **No bitmap assets.** All artwork is drawn with `CustomPainter`, which keeps the bundle small and the art sharp at any resolution.
- **Targeted repaints.** Every painter implements `shouldRepaint` field by field, and the checkerboard background is isolated in a `RepaintBoundary`.
- **Paused hidden tabs.** Inactive tabs are wrapped in `TickerMode(enabled: false)`, so their animations stop and use no CPU.
- **Fine-grained rebuilds.** Widgets use `context.select` (order number, order count, name) to rebuild only when the value they display changes.
- **Implicit animations.** `TweenAnimationBuilder`, `AnimatedContainer`, `AnimatedSwitcher` and `AnimatedSize` avoid manual controller overhead wherever possible.
- **Icon tree-shaking.** Release builds include only the icons the app uses.
- **Resilient startup.** Saved data is loaded once at launch. If storage is unavailable, the app still runs, and corrupt order history is dropped safely instead of crashing.

---

## Responsive Design

Layouts adapt with `LayoutBuilder` and `MediaQuery` breakpoints:

| Width | Behavior |
| --- | --- |
| **< 760 px** (phones) | Builder: toaster and butter dish beside the board, a compact receipt bar opening a bottom sheet. Menu: 2-column grid. |
| **≥ 760 px** (tablets) | Menu: 3-column grid. |
| **≥ 900 px** (large tablets, desktop) | Builder: three columns (toaster, board, full receipt). Home: side-by-side hero. Larger display type. |
| **≥ 1100 px** (desktop) | Menu: 4-column grid. |

Additional measures:
- Content is centered with maximum widths (for example 1180 px for the builder and 720–760 px for Studio and Orders) for comfortable reading on wide screens.
- `SafeArea`, `FittedBox(scaleDown)` and ellipsis overflow protect against notches, small screens and long labels.
- An automated widget test renders the wide layout to guard against overflow regressions.

---

## Security

Golden Slice is a client-only application with a small attack surface:

- **No backend, accounts or payments.** No credentials, payment details or personal records are collected or sent.
- **Local-only data.** Order history, theme settings and the optional display name stay on the device in `SharedPreferences`.
- **One external request.** The only network use is `google_fonts` downloading font files. Bundling the fonts (see [Configuration](#configuration)) removes it.
- **Defensive parsing.** Saved JSON is decoded inside a guarded block, so tampered or corrupt data cannot crash the app.
- **Input limits.** The name field is capped at 24 characters and is only displayed as plain text.

> If a real ordering backend is added later, introduce authenticated HTTPS APIs, server-side price validation and secure storage for any tokens.

---

## Future Improvements

- **Real ordering backend:** send orders to a kitchen service with live status updates.
- **Payments:** integrate a payment provider at checkout.
- **Bundled fonts:** ship font files as assets for fully offline use.
- **Web branding:** replace the default Flutter values in `web/index.html` and `web/manifest.json` (title, description, theme colors) and the default app icons with Golden Slice branding.
- **Localization:** add `flutter_localizations` and translated strings.
- **Accessibility:** a reduced-motion option and broader screen-reader testing.
- **More tests:** golden (screenshot) tests for the painters and integration tests on real devices.
- **Documentation media:** add screenshots and a video walkthrough to this README.

---

## Author

**Dhia Saied**

Designed and developed with Flutter.

---

## License

No license has been specified for this project yet. Until a `LICENSE` file is added, all rights are reserved by the author. To open-source the project, add a license file (for example [MIT](https://choosealicense.com/licenses/mit/)) at the repository root and update this section.
