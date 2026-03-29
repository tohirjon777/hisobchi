// Purpose: Bootstraps local services and starts the Hisobchi application.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/services/admob_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'data/local/app_database.dart';
import 'data/models/app_settings.dart';
import 'data/repositories/finance_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'uz_UZ';
  await initializeDateFormatting('uz_UZ');

  await AppDatabase.initialize();
  final SharedPreferences preferences = await SharedPreferences.getInstance();

  final FinanceRepository financeRepository = FinanceRepository(
    transactionsBox: AppDatabase.transactionsBox,
    budgetBox: AppDatabase.budgetBox,
  );
  final SettingsRepository settingsRepository = SettingsRepository(preferences);

  final NotificationService notificationService = NotificationService();
  await notificationService.initialize();

  final AppSettings initialSettings = settingsRepository.getSettings();
  if (initialSettings.reminderEnabled) {
    await notificationService.scheduleDailyReminder(
      hour: AppConstants.defaultReminderHour,
      minute: AppConstants.defaultReminderMinute,
    );
  }

  final AdMobService adMobService = AdMobService();
  await adMobService.initialize();

  runApp(
    ProviderScope(
      overrides: <Object>[
        financeRepositoryProvider.overrideWithValue(financeRepository),
        settingsRepositoryProvider.overrideWithValue(settingsRepository),
        notificationServiceProvider.overrideWithValue(notificationService),
        adMobServiceProvider.overrideWithValue(adMobService),
      ],
      child: const HisobchiApp(),
    ),
  );
}

class HisobchiApp extends ConsumerWidget {
  const HisobchiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(settingsControllerProvider);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      home: const SplashScreen(),
    );
  }
}
