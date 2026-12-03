# Flutter RevenueCat Paywall

A small, production-style subscription paywall in Flutter using RevenueCat and BLoC (Cubit). It runs in demo mode out of the box, so no store account is needed to try it.

<!-- Record a short screen capture and save it as docs/demo.gif -->
<p align="center">
  <img src="docs/demo.gif" alt="Paywall demo" width="300">
</p>

## Features

- Loads plans from the current RevenueCat offering and pre-selects the annual plan
- Purchase, restore purchases and premium entitlement check
- Loading, error and cancel states handled separately (a cancel is not shown as an error)
- `PremiumGate` widget that locks features for free users
- Demo mode with a mock repository when no API key is set
- Unit tests for the cubit and a CI workflow (format, analyze, test)

## Architecture

The UI talks to a `SubscriptionCubit`. The cubit talks to a `PurchasesRepository` interface. RevenueCat lives behind that interface, so the rest of the app never imports the SDK.

```
lib/
├── main.dart                      # picks RevenueCat or the mock repository
├── app.dart                       # provides one SubscriptionCubit app-wide
├── config/app_config.dart         # keys from --dart-define-from-file
└── features/
    ├── home/home_page.dart        # one free feature, one premium feature
    └── subscription/
        ├── data/                  # repository interface, RevenueCat and mock
        ├── models/                # SubscriptionPackage, PurchaseException
        ├── cubit/                 # SubscriptionCubit and state
        └── ui/                    # PaywallPage, PackageTile, PremiumGate
test/features/subscription/        # cubit tests
```

## Requirements

- Flutter 3.47 (stable), Dart 3.11+. Also works on Flutter 3.50.
- Xcode 16+ (iOS 13+), Android minSdk 24
- `purchases_flutter` 12.1, `flutter_bloc` 9.1

## How to run

Demo mode, no setup needed:

```bash
flutter pub get
flutter run
```

In demo mode the Annual plan succeeds, Monthly fails with a network error and Weekly simulates a cancel, so every state can be checked.

With RevenueCat:

1. Create a project in RevenueCat with an entitlement (for example `premium`) and a current offering.
2. Copy `env.example.json` to `env.json` and fill in your public SDK keys. `env.json` is git-ignored.
3. Run:

```bash
flutter run --dart-define-from-file=env.json
```

Real purchases need a sandbox tester (App Store) or a license tester (Google Play).

## Testing

```bash
flutter test
```

The tests cover loading offerings, a successful purchase, a cancelled purchase, a failed purchase and both restore outcomes.

## Why I built it this way

- **Repository interface instead of calling the SDK from widgets.** It keeps RevenueCat types out of the UI, makes the cubit easy to test with a mock, and lets the same screens run in demo mode.
- **SDK errors mapped to app errors.** `PlatformException` codes are turned into `PurchaseCancelled`, `PurchaseNetworkError` and `PurchaseFailed`, so the UI can treat a cancel as a normal choice and show clear messages for real failures.
- **One cubit provided above `MaterialApp`.** The paywall, the app bar badge and `PremiumGate` all read the same premium state, so unlocking updates every screen at once.
- **Cubit over Bloc.** The flow is a few direct actions (load, select, purchase, restore), so events would add ceremony without adding clarity.
