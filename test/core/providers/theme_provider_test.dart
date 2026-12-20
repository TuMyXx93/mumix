import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numix/core/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingPrefs implements SharedPreferences {
  _FailingPrefs(this._delegate);

  final SharedPreferences _delegate;
  bool shouldFailWrite = false;

  @override
  Future<bool> setString(String key, String value) async {
    if (shouldFailWrite) return false;
    return _delegate.setString(key, value);
  }

  @override
  Future<bool> setBool(String key, bool value) async {
    if (shouldFailWrite) throw Exception('disk full');
    return _delegate.setBool(key, value);
  }

  @override
  Future<bool> remove(String key) async {
    if (shouldFailWrite) return false;
    return _delegate.remove(key);
  }

  @override
  Object? noSuchMethod(Invocation invocation) {
    switch (invocation.memberName) {
      case #getString:
        return _delegate.getString(
          invocation.positionalArguments.first as String,
        );
      case #getBool:
        return _delegate.getBool(
          invocation.positionalArguments.first as String,
        );
      case #containsKey:
        return _delegate.containsKey(
          invocation.positionalArguments.first as String,
        );
      default:
        return super.noSuchMethod(invocation);
    }
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('defaults to ThemeMode.system when no preference exists', () async {
    final prefs = await SharedPreferences.getInstance();
    final provider = ThemeProvider(prefs);

    expect(provider.themeMode, ThemeMode.system);
    expect(provider.isDarkMode, isFalse);
  });

  test('migrates legacy app_theme_dark boolean preference', () async {
    SharedPreferences.setMockInitialValues({
      ThemeProvider.legacyThemeDarkKey: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final darkProvider = ThemeProvider(prefs);
    expect(darkProvider.themeMode, ThemeMode.dark);
    expect(darkProvider.isDarkMode, isTrue);

    SharedPreferences.setMockInitialValues({
      ThemeProvider.legacyThemeDarkKey: false,
    });
    final lightPrefs = await SharedPreferences.getInstance();
    final lightProvider = ThemeProvider(lightPrefs);
    expect(lightProvider.themeMode, ThemeMode.light);
    expect(lightProvider.isDarkMode, isFalse);
  });

  test('persists explicit ThemeMode values and toggles cleanly', () async {
    final prefs = await SharedPreferences.getInstance();
    final provider = ThemeProvider(prefs);

    expect(await provider.setThemeMode(ThemeMode.dark), isTrue);
    expect(provider.themeMode, ThemeMode.dark);
    expect(provider.isDarkMode, isTrue);
    expect(prefs.getString(ThemeProvider.themeModeKey), 'dark');
    expect(prefs.getBool(ThemeProvider.legacyThemeDarkKey), isTrue);

    expect(await provider.toggleTheme(), isTrue);
    expect(provider.themeMode, ThemeMode.light);
    expect(prefs.getString(ThemeProvider.themeModeKey), 'light');
    expect(prefs.getBool(ThemeProvider.legacyThemeDarkKey), isFalse);

    expect(await provider.setThemeMode(ThemeMode.system), isTrue);
    expect(provider.themeMode, ThemeMode.system);
    expect(prefs.getString(ThemeProvider.themeModeKey), 'system');
    expect(prefs.containsKey(ThemeProvider.legacyThemeDarkKey), isFalse);
  });

  test('rolls back state when SharedPreferences write fails', () async {
    final delegate = await SharedPreferences.getInstance();
    final prefs = _FailingPrefs(delegate);
    final provider = ThemeProvider(prefs);

    expect(await provider.setThemeMode(ThemeMode.light), isTrue);
    prefs.shouldFailWrite = true;

    final result = await provider.setThemeMode(ThemeMode.dark);
    expect(result, isFalse);
    expect(provider.themeMode, ThemeMode.light);
    expect(delegate.getString(ThemeProvider.themeModeKey), 'light');
  });
}
