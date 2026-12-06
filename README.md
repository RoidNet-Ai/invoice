# Invoice Generator (فواتير وعروض أسعار)

Offline-first invoice maker for Android: invoices, estimates (quotes) and
receipts, in Arabic (RTL) and English, with branded PDF export.

- **Package:** `com.roidnet.invoice`
- **Store title (EN):** Invoice Generator & Receipt
- **Store title (AR):** إنشاء فواتير وعروض أسعار

## Features

- Invoices, estimates and receipts with per-type numbering (INV-/EST-/RCT-)
- One-tap estimate → invoice conversion, receipt issuing from invoices
- Payment tracking: partial payments, balance due, overdue detection
- Clients list and catalog of reusable items/services
- 39 currencies with localized EN/AR money formatting
- Discounts (percent or fixed), tax rate, shipping
- 6 original PDF templates × 10 accent colors, logo, EN/AR PDF language
- Branded PDF share & print (A4) via the `pdf`/`printing` plugins
- Full data ownership: JSON backup export/import, no account, no lock-in
- Dark/light theme, app language independent of system

## Design rules

- Core features work fully offline; ads can be removed with a paid option
- In-app purchases via RevenueCat (remove ads, Pro plans — see `IAPConfig`)
- Fonts: Almarai (OFL 1.1, bundled with license in `assets/fonts/almarai/`)
- All templates, icons and assets are original or OFL-licensed

## Structure

- `lib/core/` — models, money, strings (EN/AR), store (Riverpod + JSON file)
- `lib/features/` — splash, home, documents, clients, items, settings, pdf, premium
- `test/` — unit tests, widget tests, screenshot generator

## CI

- **CI** (`ci.yml`): analyze + test + release APK (debug-signed) on every push
- **Release** (`android_release.yml`): signed APK/AAB + GitHub Release +
  Telegram delivery. Requires repo secrets:
  `KEYSTORE_BASE64`, `KEYSTORE_STORE_PASSWORD`, `KEYSTORE_KEY_PASSWORD`,
  `KEYSTORE_KEY_ALIAS`, `TELEGRAM_API_ID`, `TELEGRAM_API_HASH`,
  `TELEGRAM_SESSION`, `TELEGRAM_CHAT_ID`
- **Screenshots** (`screenshots.yml`): generates EN/AR in-app screenshots
  (goldens) and uploads them as an artifact
- **Firebase** (`firebase_setup.yml`): optional, for later Crashlytics
- Post-launch (QA1 F3, decided 2026-12-06): add `AppUpdateService` + Firestore `config/app_control` once Firebase is in scope; deferred until after first publish so data-safety and privacy forms are settled first (reference: citizenshiptest).
  integration (requires `FIREBASE_SA_JSON`)

## Screenshots

```
GENERATE_SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens
```

Outputs to `test/goldens/` (git-ignored).

iOS metadata: `fastlane/metadata/ios/<locale>/` is the canonical iOS source; top-level `fastlane/metadata/<locale>/` dirs are synced copies of it.

Versioning: `pubspec.yaml` 1.0.0+1 is a placeholder; `android_release.yml` sets version name/code from its manual workflow inputs at build time (internal builds have used vc3-vc6).
