# Testing and QA Skill

This skill defines the standards for unit, widget, and integration testing within the Numix project.

## Core Principles
1. **Test-Driven Intent:** All new features or refactored logic must include corresponding tests. Do not wait for QA to flag missing coverage.
2. **Mocking Boundaries:** Avoid mocking the framework (Flutter/Dart core) itself. For storage, use `SharedPreferences.setMockInitialValues({})` in `setUp()` to maintain fast, hermetic, in-memory execution without external mock generation overhead.
3. **Isolated Tests:** Each test should be completely isolated and not rely on the state of previous tests. Use `setUp` and `tearDown` correctly.

## Unit Testing
- **Location:** `test/core/` (utilities, formatters, theme, providers) and `test/features/<feature_name>/...`
- **Scope:** Providers, business logic, calculations (`math-precision-skill.md` rules), models, and pure Dart logic.
- **Naming:** Test files must end in `_test.dart`. Test descriptions must clearly state the expected behavior.

## Widget Testing
- **Scope:** UI components, screen layouts, adaptive breakpoints, and interaction flows (buttons, debouncers, navigation).
- **Rule of Thumb:** Every feature's primary Screen must have at least one widget test validating its initial render and core interaction.
- **Debounce Timing:** After typing into debounced fields, explicitly advance the clock (`await tester.pump(const Duration(milliseconds: 350))` or `400ms`) before calling `await tester.pumpAndSettle()`. `pumpAndSettle()` alone does not reliably wait out one-shot `Timer` debouncers.
- **Theme Injection:** Wrap widgets under test in `MaterialApp` and `MultiProvider` / `ChangeNotifierProvider` mirroring the production tree.

## Integration Testing
- **Location:** `integration_test/app_test.dart`
- **Scope:** End-to-end smoke flows across Home, core calculators, and Settings.

## Commands
- Run all unit/widget tests: `flutter test`
- Run math validation tests: `flutter test test/core/utils/ test/features/`
- Check coverage (requires `lcov`): `flutter test --coverage`
- Run E2E smoke test (connected device/emulator): `flutter test integration_test/app_test.dart`
