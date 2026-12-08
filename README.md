# Pizzune

> Craft your pizza, topping by topping, and watch it come alive.

![Flutter](https://img.shields.io/badge/Flutter-3.27-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.6-0175C2?logo=dart&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web-informational)
![Version](https://img.shields.io/badge/version-1.0.0-orange)

---

## Table of Contents

- [Overview](#overview)
- [Project Objectives](#project-objectives)
- [Features](#features)
- [Technologies Used](#technologies-used)
- [UI/UX Design](#uiux-design)
- [Project Architecture](#project-architecture)
- [Installation](#installation)
- [Getting Started](#getting-started)
- [Project Structure](#project-structure)
- [Configuration](#configuration)
- [Screenshots & Preview](#screenshots--preview)
- [Video Presentation](#video-presentation)
- [Performance & Optimization](#performance--optimization)
- [Responsive Design](#responsive-design)
- [Security](#security)
- [Future Improvements](#future-improvements)
- [Author](#author)
- [License](#license)

---

## Overview

**Pizzune** is a premium pizza-ordering application built with Flutter and Dart. At its heart is an interactive **"Build your pizza"** experience: guests choose a size, crust, sauce and toppings, and every choice lands on a live, animated pizza in real time, with the price and calorie count updating as they go.

Around the builder, Pizzune offers a complete ordering journey: a curated menu of signature pizzas, a cart with promo codes, a checkout flow, live order tracking, favourites and a personal profile. A built-in **Theme Studio** lets each user restyle the entire application with their own accent colour and appearance.

The application targets **Android**, **iOS** and **Web** from a single codebase.

---

## Project Objectives

| Objective | How Pizzune addresses it |
|---|---|
| Make ordering playful and visual | A live pizza preview that reacts to every ingredient, size and amount change |
| Offer a premium, consistent look | A dark, elegant design system with a single accent colour driving every screen |
| Put users in control of the look | A Theme Studio with presets, a custom colour picker, light/dark modes and surface tones |
| Cover the full ordering journey | Menu → detail → builder → cart → checkout → live tracking → re-order |
| Keep the codebase maintainable | Feature-based folders, separated data/state/UI layers and automated tests |

---

## Features

### Pizza Builder
- **Sizes:** Small (10"), Medium (12") and Large (14"); the pizza visibly scales with the chosen size.
- **Six ingredient categories:** Crust, Sauce, Cheese, Meat, Veggies and Seafood, with **32 ingredients** in total.
- **Single or multiple choice:** one crust and one sauce; any combination of cheeses and toppings.
- **Amount control:** set each topping to **Light**, **Regular** or **Extra**.
- **Live preview:** toppings drop onto the pizza when added and lift away when removed; the sauce colour cross-fades, the crust reshapes, and the pizza turns slightly with each change.
- **Live pricing and nutrition:** an animated price and a calorie estimate update with every edit.
- **Shortcuts:** *Surprise me* (a random, valid combination) and *Start over*.
- **Save to favourites** directly from the builder.

### Menu & Discovery
- Six **signature pizzas** (e.g. *Margherita Reale*, *Pepperoni Ember*, *Costa Azzurra*).
- **Search** by name or description and **filter** by Classic, Meaty, Veggie, Seafood or Spicy.
- **Detail screen** with a shared-element (Hero) transition, rating, preparation time, calories, size choice, quantity and an ingredient list.
- **Customise ingredients** opens any signature pizza in the builder.

### Cart & Checkout
- Identical pizzas are **merged** into a single line with a quantity stepper.
- **Swipe to delete** with an **Undo** action.
- **Promo codes:** `PIZZUNE10` (10% off) and `WELCOME20` (20% off).
- **Delivery fee** of $2.49, **free** for orders over $35 and for pickup.
- **Checkout sheet:** delivery or pickup, delivery address, and payment method (card, mobile wallet or cash on delivery).

### Order Tracking & History
- A **live tracker** that advances through *Order received → Preparing → In the oven → On the way → Delivered* (pickup orders skip *On the way*).
- An animated, rotating pizza with an oven glow while baking.
- An **active-order banner** on the home screen, a full **order history** and **Order again**.

### Personalisation: Theme Studio
- **8 signature accents:** Saffron, Tomato, Basil, Burrata, Aegean, Fig, Rosé and Olive Gold.
- **Custom colour picker:** a saturation/brightness area plus a hue slider, with a live hex readout.
- **Appearance:** Dark or Light mode.
- **Surface tones** for dark mode: Midnight, Espresso, Graphite and Forest.
- **Live preview card**, instant application across all screens, and **persistence** between launches.
- Available from the Profile tab and as a quick sheet from the Home and Builder screens.

### Additional Screens
- **Onboarding:** three pages over a pizza that assembles itself, shown on first launch only.
- **Favourites:** saved pizzas with quick add-to-cart and remove.
- **Profile:** stats, Theme Studio entry, appearance toggle and order history.

---

## Technologies Used

| Technology | Version | Purpose |
|---|---|---|
| [Flutter](https://flutter.dev) | 3.27.3 (stable) | Cross-platform UI framework |
| [Dart](https://dart.dev) | SDK `^3.6.1` | Programming language |
| [provider](https://pub.dev/packages/provider) | `^6.1.5+1` | State management and dependency injection |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | `^2.5.3` | Persisting theme choices and onboarding status |
| [cupertino_icons](https://pub.dev/packages/cupertino_icons) | `^1.0.8` | iOS-style icon font |
| Material 3 | built-in | Design foundation and Material Icons |
| `CustomPainter` | built-in | Procedural rendering of the pizza and all ingredients |
| [flutter_test](https://api.flutter.dev/flutter/flutter_test/flutter_test-library.html) | SDK | Unit and widget testing |
| [flutter_lints](https://pub.dev/packages/flutter_lints) | `^5.0.0` | Static analysis rules |

---

## UI/UX Design

### Visual Identity
- **Dark, premium canvas:** deep navy surfaces (*Midnight* tone) by default, with a warm cream palette in light mode.
- **One accent, everywhere:** the default *Saffron* orange (`#FF8A1F`) drives buttons, highlights, badges, sliders and glows. Changing it in the Theme Studio restyles the whole app.
- **Editorial typography:** bold display titles with an italic accent word, as in *Build your **pizza*** and *Your **order***.
- **The Pizzune wordmark:** an italic serif logotype paired with a pizza-slice emblem.

### Design System
Colours are exposed through a custom `ThemeExtension` (`PzColors`) with semantic tokens such as `background`, `surface`, `surfaceHigh`, `accent`, `onAccent`, `accentSoft` and `textMuted`. The text colour on accent surfaces is chosen automatically from the accent's brightness, so every custom colour stays legible.

### Motion & Interaction
| Interaction | Behaviour |
|---|---|
| Adding / removing a topping | Drop-in with an elastic scale; fade and lift-away on removal |
| Any builder edit | The pizza rotates slightly; sauce and crust tween smoothly |
| Size selection | Sliding indicator and an animated pizza scale |
| Prices | Count smoothly to the new value |
| Buttons and cards | Press-to-shrink feedback with haptics |
| Navigation | Fade-and-slide page routes; cross-fading tabs; Hero transitions from menu to detail |
| Theme changes | Animated transition between themes |

### Accessibility
Interactive custom controls (swatches, size buttons, ingredient tiles, quantity steppers, navigation items) carry semantic labels and selection states, and icon buttons provide tooltips.

---

## Project Architecture

Pizzune follows a **layered, feature-first architecture** that separates data, state and presentation.

```
┌──────────────────────────────────────────────┐
│  Presentation  (lib/features, lib/core/widgets) │  Screens & reusable widgets
├──────────────────────────────────────────────┤
│  State         (lib/state)                    │  ChangeNotifier controllers
├──────────────────────────────────────────────┤
│  Data          (lib/data)                     │  Models, catalogue, pricing rules
├──────────────────────────────────────────────┤
│  Theme         (lib/core/theme)               │  Palette, tokens, ThemeData builder
└──────────────────────────────────────────────┘
```

| Layer | Responsibility |
|---|---|
| **Data** | Immutable models (`PizzaConfig`, `Ingredient`, `SignaturePizza`, `PizzaOrder`); `Catalog` holds menu data; `Pricing` holds pure pricing, delivery and calorie rules. |
| **State** | `ThemeController` (appearance + persistence), `CartController` (cart, promo codes, orders, simulated tracking), `FavoritesController`, and a screen-scoped `BuilderController`. |
| **Presentation** | One folder per feature; widgets read state via `context.watch` / `context.select` and send intents to controllers. |
| **Theme** | `AppTheme.build()` composes a complete `ThemeData` from the user's accent, brightness and surface tone. |

**Key design decisions**
- **Immutable recipes:** `PizzaConfig` is immutable and edited through `copyWith`; a stable `signature` lets the cart merge identical pizzas.
- **Scoped state:** each builder instance owns its own `BuilderController`, so editing one pizza never affects another.
- **Single data source:** the UI only reads menu data through `Catalog`, so replacing it with an API is a local change.
- **Testable controllers:** `CartController` accepts an injectable stage interval, and `PizzuneApp` accepts an injected cart controller for tests.

---

## Installation

### Prerequisites

| Requirement | Notes |
|---|---|
| Flutter SDK | 3.27.x or newer on the stable channel (Dart `^3.6.1`) |
| Android | Android Studio with an Android SDK and an emulator or a physical device |
| iOS | macOS with Xcode and CocoaPods (iOS builds require macOS) |
| Web | Google Chrome or Microsoft Edge |

Verify your environment:

```bash
flutter doctor
```

### Install dependencies

From the project root:

```bash
flutter pub get
```

---

## Getting Started

### Run the application

```bash
# List available devices
flutter devices

# Run on the default connected device or emulator
flutter run

# Run in a web browser
flutter run -d chrome
```

### Build for release

```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS (macOS only)
flutter build ios --release

# Web (output in build/web)
flutter build web --release
```

### Quality checks

```bash
# Static analysis
flutter analyze

# Unit and widget tests
flutter test
```

The test suite covers pricing rules, the builder, cart and favourites controllers, theme persistence, and two end-to-end widget flows (onboarding → build → cart → checkout → tracking, and theme switching).

### Try it out

1. Complete or skip onboarding.
2. Open the **Build** tab, pick a size, then add cheese and toppings and adjust their amounts.
3. Tap **Add to order**, open the **Cart**, and try the promo code `PIZZUNE10`.
4. Check out and watch the order move through each stage on the tracking screen.
5. Open **Profile → Theme Studio** and restyle the app.

---

## Project Structure

```
pizzune/
├── android/                         # Android host project
├── ios/                             # iOS host project
├── web/                             # Web host (index.html, manifest, icons)
├── lib/
│   ├── main.dart                    # Entry point: bindings, orientation, preferences
│   ├── app.dart                     # Providers, MaterialApp, theme & first-launch routing
│   ├── core/
│   │   ├── theme/
│   │   │   ├── app_theme.dart       # ThemeData builder
│   │   │   ├── palette.dart         # Accent presets & surface tones
│   │   │   └── pz_colors.dart       # PzColors ThemeExtension & context helpers
│   │   └── widgets/
│   │       └── common.dart          # Pressable, AccentButton, AnimatedPrice, Wordmark, routes…
│   ├── data/
│   │   ├── catalog.dart             # Ingredients, signature pizzas, filters, promo codes
│   │   ├── models.dart              # Domain models & enums
│   │   └── pricing.dart             # Pricing, delivery & calorie rules
│   ├── state/
│   │   ├── builder_controller.dart  # Builder state (screen-scoped)
│   │   ├── cart_controller.dart     # Cart, promos, orders & tracking
│   │   ├── favorites_controller.dart
│   │   └── theme_controller.dart    # Appearance + persistence
│   └── features/
│       ├── onboarding/              # First-launch experience
│       ├── shell/                   # Bottom navigation shell
│       ├── home/                    # Menu & pizza detail
│       ├── builder/                 # Builder screen, pizza renderer, ingredient tiles
│       ├── cart/                    # Cart & checkout sheet
│       ├── orders/                  # Order tracking & history
│       ├── favorites/               # Saved pizzas
│       └── profile/                 # Profile & Theme Studio
├── test/
│   ├── logic_test.dart              # Unit tests
│   └── app_flow_test.dart           # Widget / flow tests
├── analysis_options.yaml            # Lint configuration
└── pubspec.yaml                     # Package manifest
```

---

## Configuration

Pizzune runs out of the box and requires **no environment variables, API keys or backend**.

| What | Where | Notes |
|---|---|---|
| Menu, ingredients, prices | `lib/data/catalog.dart` | Add or edit ingredients and signature pizzas |
| Promo codes | `Catalog.promoCodes` in `lib/data/catalog.dart` | Map of code → discount percentage |
| Delivery fee & free-delivery threshold | `Pricing` in `lib/data/pricing.dart` | `deliveryFee` and `freeDeliveryThreshold` |
| Size prices & multipliers | `PizzaSize` in `lib/data/models.dart` | Base price, topping factor and visual scale |
| Accent presets & surface tones | `lib/core/theme/palette.dart` | `Palette.presets` and `SurfaceTone` |
| Order-stage timing | `CartController(stageInterval: …)` | Defaults to 6 seconds per stage |
| Application ID | `android/app/build.gradle` | Currently `com.pizzune.pizzune` |

**Stored on the device** (via `shared_preferences`):

| Key | Value |
|---|---|
| `theme.accent` | Selected accent colour |
| `theme.light` | Whether light mode is enabled |
| `theme.tone` | Selected dark surface tone |
| `onboarding.done` | Whether onboarding has been completed |

---

## Screenshots & Preview

Screenshots are not yet included in the repository. To add them, place images in a `screenshots/` folder and reference them here, for example:

```markdown
| Onboarding | Home | Builder | Theme Studio |
|---|---|---|---|
| ![](screenshots/onboarding.png) | ![](screenshots/home.png) | ![](screenshots/builder.png) | ![](screenshots/theme-studio.png) |
```

You can preview the application locally at any time with `flutter run -d chrome`.

---

## Video Presentation

A video presentation has not been published yet. Once available, link it here, for example:

```markdown
[![Pizzune video presentation](screenshots/video-thumbnail.png)](https://your-video-link)
```

---

## Performance & Optimization

- **Asset-free artwork:** every crust, sauce and topping is drawn with `CustomPainter`, so the app ships with **no image assets** and stays crisp at any size or pixel density.
- **Isolated repaints:** each topping layer is wrapped in a `RepaintBoundary`, and painters implement precise `shouldRepaint` checks, so adding one topping does not repaint the others.
- **Stable layouts:** topping positions are deterministic per ingredient (a seeded golden-angle spiral); raising the amount adds pieces instead of reshuffling them.
- **Targeted rebuilds:** widgets use `context.select` where only a single value matters, such as cart badge counts.
- **Paused background tabs:** inactive tabs run under `TickerMode(enabled: false)`, so their animations stop consuming frames.
- **Lazy lists and grids:** menus and lists use `ListView.builder`/`separated` and `SliverGrid`.
- **Lean release builds:** icon fonts are tree-shaken during release builds, and the dependency footprint is limited to `provider` and `shared_preferences`.

---

## Responsive Design

- **Comfortable content width:** a `ResponsiveCenter` wrapper caps content at 560 px (760 px on Home), so layouts stay elegant on tablets, desktop browsers and large screens.
- **Adaptive menu grid:** the number of columns grows with the available width (at least two, one more for every ~240 px).
- **Fluid pizza stage:** the builder sizes the pizza from the space available using `LayoutBuilder`, clamped between 120 and 440 px.
- **Overflow-safe text:** long labels use `Flexible`, ellipsis and `FittedBox` scaling to avoid overflows on narrow screens.
- **Safe areas:** screens respect notches, status bars and system navigation areas.
- **Keyboard-aware sheets:** the checkout sheet moves above the on-screen keyboard.
- **Orientation:** the app is locked to **portrait** on mobile devices for a consistent ordering experience.

---

## Security

Pizzune is currently a **client-side application without a backend**, which keeps its security surface small:

- **No network requests:** the app does not send any data to external servers.
- **No credentials or secrets:** there is no login and there are no API keys in the codebase.
- **No real payments:** the payment method is a selection only; no card or banking details are collected, stored or transmitted.
- **Minimal local storage:** only theme preferences and the onboarding flag are saved via `shared_preferences`; cart, favourites and orders live in memory.
- **Static analysis:** `flutter_lints` is enabled to catch unsafe or error-prone patterns.

> **Before production:** when connecting a real backend and payment provider, use HTTPS, a PCI-compliant payment SDK, secure token storage, and server-side validation of prices and promo codes.

---

## Future Improvements

- [ ] Connect a backend API for the menu, orders and real-time order status
- [ ] Integrate a secure payment provider
- [ ] User accounts and authentication
- [ ] Persist cart, favourites and order history on the device or in the cloud
- [ ] Push notifications for order status updates
- [ ] Localization and multi-language support
- [ ] Map-based address selection and delivery tracking
- [ ] Custom brand typography bundled as font assets
- [ ] Screenshots, a video presentation and integration tests in CI

---

## Author

**Dhia Saied**

---

## License

No license has been specified for this project yet. All rights are reserved by the author until a license file (for example `LICENSE`) is added to the repository.
