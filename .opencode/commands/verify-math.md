# Verify Math Command

Alias: `/verify-math`

Action:
1. Run `flutter analyze --fatal-infos --fatal-warnings`
2. Run `flutter test test/core/utils/ test/features/`
3. Report concise pass/fail output and blockers.
