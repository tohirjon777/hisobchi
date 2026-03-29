// Purpose: Manages theme, currency, and reminder preferences.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/notification_service.dart';
import '../../data/models/app_settings.dart';
import '../../data/repositories/settings_repository.dart';

class SettingsController extends StateNotifier<AppSettings> {
  SettingsController(this._repository, this._notificationService)
    : super(_repository.getSettings());

  final SettingsRepository _repository;
  final NotificationService _notificationService;

  Future<void> setThemeMode(ThemeMode themeMode) async {
    await _repository.saveThemeMode(themeMode);
    state = state.copyWith(themeMode: themeMode);
  }

  Future<void> setCurrencyCode(String currencyCode) async {
    await _repository.saveCurrencyCode(currencyCode);
    state = state.copyWith(currencyCode: currencyCode);
  }

  Future<void> setReminderEnabled(bool enabled) async {
    if (enabled) {
      await _notificationService.scheduleDailyReminder(
        hour: AppConstants.defaultReminderHour,
        minute: AppConstants.defaultReminderMinute,
      );
    } else {
      await _notificationService.cancelDailyReminder();
    }

    await _repository.saveReminderEnabled(enabled);
    state = state.copyWith(reminderEnabled: enabled);
  }

  Future<void> reset() async {
    await _notificationService.cancelDailyReminder();
    await _repository.clear();
    state = AppSettings.initial();
  }
}
