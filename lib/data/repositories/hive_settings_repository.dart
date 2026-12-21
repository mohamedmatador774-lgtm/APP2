import 'package:flutter/material.dart';
import '../local/hive_service.dart';
import 'settings_repository.dart';

/// Hive-backed implementation of [SettingsRepository] storing string values in `settings`.
class HiveSettingsRepository implements SettingsRepository {
  static const String _themeModeKey = 'theme_mode';
  static const String _onboardingSeenKey = 'onboarding_seen';
  static const String _currentUserIdKey = 'current_user_id';
  static const String _seededKey = 'seeded_v1';

  final HiveService _hive;

  HiveSettingsRepository(this._hive);

  @override
  ThemeMode getThemeMode() {
    final value = _hive.settingsBox.get(_themeModeKey);
    if (value == 'dark') return ThemeMode.dark;
    return ThemeMode.light;
  }

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    await _hive.settingsBox.put(
      _themeModeKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  @override
  bool isOnboardingSeen() {
    return _hive.settingsBox.get(_onboardingSeenKey) == 'true';
  }

  @override
  Future<void> setOnboardingSeen(bool seen) async {
    await _hive.settingsBox.put(_onboardingSeenKey, seen ? 'true' : 'false');
  }

  @override
  String? getCurrentUserId() {
    final value = _hive.settingsBox.get(_currentUserIdKey);
    if (value == null || value.isEmpty) return null;
    return value;
  }

  @override
  Future<void> setCurrentUserId(String? userId) async {
    if (userId == null || userId.isEmpty) {
      await _hive.settingsBox.delete(_currentUserIdKey);
    } else {
      await _hive.settingsBox.put(_currentUserIdKey, userId);
    }
  }

  @override
  bool isSeeded() {
    return _hive.settingsBox.get(_seededKey) == 'true';
  }

  @override
  Future<void> setSeeded(bool seeded) async {
    await _hive.settingsBox.put(_seededKey, seeded ? 'true' : 'false');
  }

  @override
  String? getString(String key) => _hive.settingsBox.get(key);

  @override
  Future<void> setString(String key, String value) async {
    await _hive.settingsBox.put(key, value);
  }
}
