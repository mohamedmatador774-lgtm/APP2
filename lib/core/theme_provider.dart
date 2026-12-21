import 'package:flutter/material.dart';
import '../data/repositories/settings_repository.dart';

/// Manages light/dark theme selection with optional local persistence.
class ThemeProvider extends ChangeNotifier {
  final SettingsRepository? _settings;
  ThemeMode _themeMode;

  ThemeProvider([this._settings])
      : _themeMode = _settings?.getThemeMode() ?? ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> toggleTheme(bool isOn) async {
    final nextMode = isOn ? ThemeMode.dark : ThemeMode.light;
    await setThemeMode(nextMode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _settings?.setThemeMode(mode);
  }
}
