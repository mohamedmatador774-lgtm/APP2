import 'package:flutter/material.dart';

/// Contract for persisting application settings and session metadata.
abstract class SettingsRepository {
  ThemeMode getThemeMode();
  Future<void> setThemeMode(ThemeMode mode);

  bool isOnboardingSeen();
  Future<void> setOnboardingSeen(bool seen);

  String? getCurrentUserId();
  Future<void> setCurrentUserId(String? userId);

  bool isSeeded();
  Future<void> setSeeded(bool seeded);

  String? getString(String key);
  Future<void> setString(String key, String value);
}
