// Purpose: Wires repositories and services into Riverpod for the full app.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/services/admob_service.dart';
import '../../core/services/notification_service.dart';
import '../../data/models/app_settings.dart';
import '../../data/repositories/finance_repository.dart';
import '../../data/repositories/settings_repository.dart';
import 'finance_controller.dart';
import 'settings_controller.dart';

final Provider<FinanceRepository> financeRepositoryProvider =
    Provider<FinanceRepository>(
      (Ref ref) => throw UnimplementedError(
        'financeRepositoryProvider must be overridden',
      ),
    );

final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>(
      (Ref ref) => throw UnimplementedError(
        'settingsRepositoryProvider must be overridden',
      ),
    );

final Provider<NotificationService> notificationServiceProvider =
    Provider<NotificationService>(
      (Ref ref) => throw UnimplementedError(
        'notificationServiceProvider must be overridden',
      ),
    );

final Provider<AdMobService> adMobServiceProvider = Provider<AdMobService>(
  (Ref ref) =>
      throw UnimplementedError('adMobServiceProvider must be overridden'),
);

final StateNotifierProvider<FinanceController, FinanceState>
financeControllerProvider =
    StateNotifierProvider<FinanceController, FinanceState>(
      (Ref ref) => FinanceController(ref.watch(financeRepositoryProvider)),
    );

final StateNotifierProvider<SettingsController, AppSettings>
settingsControllerProvider =
    StateNotifierProvider<SettingsController, AppSettings>(
      (Ref ref) => SettingsController(
        ref.watch(settingsRepositoryProvider),
        ref.watch(notificationServiceProvider),
      ),
    );
