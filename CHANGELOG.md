# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

Preparation for `1.0.0` release:

### Added
- **PR 1:** Adaptive and monochrome vector launcher icons (`assets/branding/numix_icon.svg`), legacy Android/iOS icons, Android 12+ and legacy splash screens, `android/app/proguard-rules.pro`, `data_extraction_rules.xml`, and `FeatureFlags.enableBetaModules` (default `false`).
- **PR 2A:** Immutable `BigInt`-backed `ExactDecimal` helper, `CommercialNumberInputFormatter` for safe COP/US paste and live decimal typing, and expanded math/provider/widget regression tests.
- **PR 2B:** Shared Material 3 widgets (`CalculatorErrorCard`, `CalculatorResultRow`, `CalculatorResultCard`, `CurrencyInputField`), `ThemeMode.system` support with legacy migration and persistence rollback, `flutter_localizations` (`es_CO`, `es`), responsive 2-panel layouts (`>= 600dp` and compact landscape), Spanish `Semantics`, and direct `MyHomePage` launch.
- **PR 3:** `.gitattributes`, `.editorconfig`, Conventional Commits `commit-msg` hook (`.githooks/commit-msg` and `.ps1`), CI formatting/Clean Architecture boundary/coverage gates (`>= 95%`), `integration_test/app_test.dart` smoke test, `debouncer_test.dart`, `feature_placeholder_scaffold_test.dart`, `app_test.dart`, and scientific-notation continuation tests.

### Changed
- **PR 1:** Upgraded Android toolchain to Gradle `8.14-bin`, AGP `8.11.1`, Kotlin `2.2.20`, removed Jetifier, migrated `buildDir` to `layout.buildDirectory`, unified Android/iOS IDs to `com.numix.app`, raised iOS deployment target to `13.0`, aligned Flutter CI to `3.47.9`, and removed unused `cupertino_icons`.
- **PR 2A:** Enforced exact commercial half-up rounding, penny reconciliation (`savedAmount + subtotal == originalPrice`), `es_CO` prefix formatting with bounded Record-key cache, real commercial `%` handling and preview error isolation in `CalculatorProvider`, async `SettingsProvider` validation, and `ChangeNotifierProxyProvider` `defaultTax` sync.
- **PR 2B:** Refined `AppTheme` (flat `AppBar`, subtle bordered cards, aligned `FilledButtonTheme`, error borders), converted `MyHomePage` to `StatelessWidget` with 2-column tablet grid and dynamic text-scale height, switched `SettingsScreen` to responsive `SegmentedButton<ThemeMode>`, eliminated dead `validator:` callbacks, fixed missing Spanish accents, and removed the 3-second double splash.
- **PR 3:** Hardened `.github/workflows/android-ci.yml` (`permissions`, `concurrency`, `timeout-minutes`, Gradle cache in `setup-java@v5`), repaired PowerShell 5.1/7 and WSL-safe POSIX hooks (`engram doctor --project numix`, direct `main` protection), replaced hardcoded local Engram path in `opencode.json`, stopped tracking orphan `.opencode/package-lock.json`, expanded `.gitignore`, continued calculations accurately after scientific-notation tokens in `CalculatorProvider`, and synced `AGENTS.md`, `README.md`, and `.opencode/` docs.

### Fixed
- **PR 1:** Bottom navigation edge-to-edge overlap on Android 15/16 (`targetSdk 36`).
- **PR 2A:** COP paste truncation (`"50.000"` → `"50.00"`), binary rounding errors (`1.005` → `1.00`), 1-cent discount mismatch, `CalculatorProvider` modulo `%` bug, and false save SnackBar in `SettingsScreen`.
- **PR 2B:** Horizontal clipping and side inset overlap on compact landscape devices, `"Sistema"` wrapping in narrow vertical `SettingsScreen`, orphan `$` wrap on final total card, and 350 ms refresh debounce race condition.
- **PR 3:** PowerShell 5.1 syntax error (`||`) and broken `engram audit` command in `.githooks/*.ps1`, WSL `/mnt/c/...` delegation bug in POSIX hooks, and scientific-notation continuation errors (`1e-7×10`, `1e-7+1`) in `CalculatorProvider`.

### Security
- **PR 1:** Removed release fallback to debug signing (`GradleException` when signing credentials are missing), enabled R8 shrinking/obfuscation, and disabled cloud/D2D backups (`allowBackup`/data extraction exclusions).
- **PR 3:** Extended `.gitignore` for `.env.*`, `*.p8`, `*.p12`, `*.pem`, `*.mobileprovision`, and SQLite WAL/SHM files; enforced `permissions: contents: read` in GitHub Actions.
