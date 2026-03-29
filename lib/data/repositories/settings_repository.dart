// Purpose: Reads and writes lightweight preferences via SharedPreferences.
library;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../models/app_settings.dart';

class SettingsRepository {
  SettingsRepository(this._preferences);

  final SharedPreferences _preferences;

  AppSettings getSettings() {
    return AppSettings(
      themeMode: _decodeThemeMode(
        _preferences.getString(AppConstants.themeModeKey),
      ),
      currencyCode:
          _preferences.getString(AppConstants.currencyCodeKey) ?? 'UZS',
      reminderEnabled:
          _preferences.getBool(AppConstants.reminderEnabledKey) ?? false,
    );
  }

  Future<void> saveThemeMode(ThemeMode themeMode) async {
    await _preferences.setString(
      AppConstants.themeModeKey,
      _encodeThemeMode(themeMode),
    );
  }

  Future<void> saveCurrencyCode(String currencyCode) async {
    await _preferences.setString(AppConstants.currencyCodeKey, currencyCode);
  }

  Future<void> saveReminderEnabled(bool enabled) async {
    await _preferences.setBool(AppConstants.reminderEnabledKey, enabled);
  }

  Future<void> clear() async {
    await _preferences.remove(AppConstants.themeModeKey);
    await _preferences.remove(AppConstants.currencyCodeKey);
    await _preferences.remove(AppConstants.reminderEnabledKey);
  }

  ThemeMode _decodeThemeMode(String? rawMode) {
    switch (rawMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _encodeThemeMode(ThemeMode themeMode) {
    switch (themeMode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
