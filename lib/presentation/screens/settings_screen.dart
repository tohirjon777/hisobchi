// Purpose: Provides app preferences, reminder control, and local data management.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../providers/app_providers.dart';
import '../providers/finance_controller.dart';
import '../providers/settings_controller.dart';
import '../widgets/app_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final SettingsController settingsController = ref.read(
      settingsControllerProvider.notifier,
    );
    final FinanceController financeController = ref.read(
      financeControllerProvider.notifier,
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: <Widget>[
          Text('Sozlamalar', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Tashqi ko‘rinish, valyuta va eslatmalar boshqaruvi',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Theme mode',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 14),
                SegmentedButton<ThemeMode>(
                  segments: const <ButtonSegment<ThemeMode>>[
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode_rounded),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode_rounded),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.phone_android_rounded),
                    ),
                  ],
                  selected: <ThemeMode>{settings.themeMode},
                  onSelectionChanged: (Set<ThemeMode> selection) {
                    settingsController.setThemeMode(selection.first);
                  },
                ),
                const SizedBox(height: 22),
                DropdownButtonFormField<String>(
                  initialValue: settings.currencyCode,
                  decoration: const InputDecoration(labelText: 'Currency'),
                  items: AppConstants.supportedCurrencies.map((
                    String currency,
                  ) {
                    return DropdownMenuItem<String>(
                      value: currency,
                      child: Text(currency),
                    );
                  }).toList(),
                  onChanged: (String? value) {
                    if (value != null) {
                      settingsController.setCurrencyCode(value);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppCard(
            child: Column(
              children: <Widget>[
                SwitchListTile.adaptive(
                  value: settings.reminderEnabled,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Daily reminder'),
                  subtitle: const Text(
                    'Har kuni 20:00 da “Bugungi xarajatlaringizni kiriting”',
                  ),
                  onChanged: (bool value) async {
                    await settingsController.setReminderEnabled(value);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            value
                                ? 'Daily reminder yoqildi'
                                : 'Daily reminder o‘chirildi',
                          ),
                        ),
                      );
                    }
                  },
                ),
                const Divider(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('App info'),
                  subtitle: const Text(
                    'Hisobchi • Offline expense tracker • Material 3 • AdMob test setup ready',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.delete_sweep_rounded,
                color: Colors.redAccent,
              ),
              title: const Text('Local data clear'),
              subtitle: const Text(
                'Barcha tranzaksiya, budjet va sozlamalarni tozalaydi',
              ),
              onTap: () async {
                final bool confirmed =
                    await showDialog<bool>(
                      context: context,
                      builder: (BuildContext dialogContext) {
                        return AlertDialog(
                          title: const Text('Local data clear'),
                          content: const Text(
                            'Barcha ma’lumotlar o‘chadi. Davom etasizmi?',
                          ),
                          actions: <Widget>[
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              child: const Text('Bekor qilish'),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, true),
                              child: const Text('Tozalash'),
                            ),
                          ],
                        );
                      },
                    ) ??
                    false;

                if (!confirmed) {
                  return;
                }

                await financeController.clearAllData();
                await settingsController.reset();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Barcha local data tozalandi'),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
