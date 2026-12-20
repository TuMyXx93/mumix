// App-wide theme provider that persists ThemeMode with legacy bool migration.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String themeModeKey = 'app_theme_mode';
  static const String legacyThemeDarkKey = 'app_theme_dark';

  final SharedPreferences _prefs;
  ThemeMode _themeMode = ThemeMode.system;

  /// Creates the provider and restores the saved theme mode.
  ThemeProvider(this._prefs) {
    _loadFromPrefs();
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void _loadFromPrefs() {
    final storedMode = _prefs.getString(themeModeKey);
    final parsedMode = _decodeMode(storedMode);
    if (parsedMode != null) {
      _themeMode = parsedMode;
      return;
    }

    if (_prefs.containsKey(legacyThemeDarkKey)) {
      _themeMode = (_prefs.getBool(legacyThemeDarkKey) ?? false)
          ? ThemeMode.dark
          : ThemeMode.light;
      return;
    }

    _themeMode = ThemeMode.system;
  }

  static ThemeMode? _decodeMode(String? value) {
    switch (value) {
      case 'system':
        return ThemeMode.system;
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return null;
    }
  }

  static String _encodeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'system';
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
    }
  }

  /// Sets and persists the active [ThemeMode], rolling back state if storage fails.
  Future<bool> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) {
      return true;
    }

    final previousMode = _themeMode;
    _themeMode = mode;
    notifyListeners();

    try {
      final modeSaved = await _prefs.setString(themeModeKey, _encodeMode(mode));
      final legacySynced = mode == ThemeMode.system
          ? await _prefs.remove(legacyThemeDarkKey)
          : await _prefs.setBool(legacyThemeDarkKey, mode == ThemeMode.dark);
      if (!modeSaved || !legacySynced) {
        _themeMode = previousMode;
        notifyListeners();
        return false;
      }
      return true;
    } catch (_) {
      _themeMode = previousMode;
      notifyListeners();
      return false;
    }
  }

  /// Toggles between light and dark theme modes and persists the new value.
  Future<bool> toggleTheme() {
    return setThemeMode(isDarkMode ? ThemeMode.light : ThemeMode.dark);
  }
}
