// Purpose: Shows the searchable, filterable, and editable transaction history.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_categories.dart';
import '../../data/models/transaction_model.dart';
import '../animations/app_page_route.dart';
import '../providers/app_providers.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/transaction_tile.dart';
import 'add_edit_transaction_screen.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;
  DateTimeRange? _selectedRange;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TransactionModel> _filterTransactions(
    List<TransactionModel> transactions,
  ) {
    final String query = _searchController.text.trim().toLowerCase();
    return transactions
        .where((TransactionModel item) {
          final bool matchesQuery =
              query.isEmpty ||
              item.note.toLowerCase().contains(query) ||
              AppCategories.byKey(
                item.categoryKey,
              ).title.toLowerCase().contains(query);
          final bool matchesCategory =
              _selectedCategory == null ||
              item.categoryKey == _selectedCategory;
          final bool matchesRange =
              _selectedRange == null ||
              (!item.date.isBefore(_selectedRange!.start) &&
                  !item.date.isAfter(_selectedRange!.end));
          return matchesQuery && matchesCategory && matchesRange;
        })
        .toList(growable: false);
  }

  Future<void> _pickDateRange() async {
    final DateTime now = DateTime.now();
    final DateTimeRange? range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 2),
      initialDateRange: _selectedRange,
    );

    if (range != null) {
      setState(() => _selectedRange = range);
    }
  }

  @override
  Widget build(BuildContext context) {
    final financeState = ref.watch(financeControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final filteredTransactions = _filterTransactions(financeState.transactions);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: <Widget>[
          Text(
            'Tranzaksiyalar',
            style: Theme.of(context).textTheme.headlineMedium,
          ).animate().fadeIn(duration: 320.ms).slideY(begin: 0.14, end: 0),
          const SizedBox(height: 8),
          Text(
                'Qidiruv, filter va tezkor tahrirlash',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
              .animate()
              .fadeIn(delay: 90.ms, duration: 320.ms)
              .slideY(begin: 0.14, end: 0),
          const SizedBox(height: 18),
          TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Izoh yoki kategoriya bo‘yicha qidiring',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              )
              .animate()
              .fadeIn(delay: 180.ms, duration: 320.ms)
              .slideY(begin: 0.14, end: 0),
          const SizedBox(height: 12),
          Row(
                children: <Widget>[
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedCategory ?? '__all__',
                      decoration: const InputDecoration(
                        labelText: 'Kategoriya',
                      ),
                      items: <DropdownMenuItem<String>>[
                        const DropdownMenuItem<String>(
                          value: '__all__',
                          child: Text('Barchasi'),
                        ),
                        ...AppCategories.items.map(
                          (category) => DropdownMenuItem<String>(
                            value: category.key,
                            child: Text(category.title),
                          ),
                        ),
                      ],
                      onChanged: (String? value) {
                        setState(
                          () => _selectedCategory = value == '__all__'
                              ? null
                              : value,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.tonalIcon(
                    onPressed: _pickDateRange,
                    icon: const Icon(Icons.date_range_rounded),
                    label: Text(_selectedRange == null ? 'Sana' : 'Filter'),
                  ),
                ],
              )
              .animate()
              .fadeIn(delay: 240.ms, duration: 320.ms)
              .slideY(begin: 0.14, end: 0),
          if (_selectedRange != null ||
              _selectedCategory != null ||
              _searchController.text.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _selectedCategory = null;
                    _selectedRange = null;
                  });
                },
                icon: const Icon(Icons.clear_rounded),
                label: const Text('Filterlarni tozalash'),
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (filteredTransactions.isEmpty)
            const EmptyStateView(
                  icon: Icons.history_toggle_off_rounded,
                  title: 'Mos tranzaksiya topilmadi',
                  subtitle: 'Filterlarni yumshating yoki yangi yozuv qo‘shing.',
                )
                .animate()
                .fadeIn(delay: 280.ms, duration: 340.ms)
                .slideY(begin: 0.16, end: 0)
          else
            ...filteredTransactions.asMap().entries.map((entry) {
              final transaction = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Dismissible(
                  key: ValueKey<String>('transaction-${transaction.id}'),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) async {
                    return showDialog<bool>(
                      context: context,
                      builder: (BuildContext dialogContext) {
                        return AlertDialog(
                          title: const Text('Tranzaksiyani o‘chirish'),
                          content: const Text(
                            'Bu amalni ortga qaytarib bo‘lmaydi.',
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
                              child: const Text('O‘chirish'),
                            ),
                          ],
                        );
                      },
                    );
                  },
                  onDismissed: (_) {
                    ref
                        .read(financeControllerProvider.notifier)
                        .deleteTransaction(transaction.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tranzaksiya o‘chirildi')),
                    );
                  },
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red,
                    ),
                  ),
                  child:
                      TransactionTile(
                            transaction: transaction,
                            currencyCode: settings.currencyCode,
                            onTap: () async {
                              await Navigator.of(context).push(
                                AppPageRoute<void>(
                                  child: AddEditTransactionScreen(
                                    transaction: transaction,
                                  ),
                                ),
                              );
                            },
                          )
                          .animate()
                          .fadeIn(
                            delay: (280 + (entry.key * 45)).ms,
                            duration: 320.ms,
                          )
                          .slideX(begin: 0.08, end: 0, duration: 320.ms),
                ),
              );
            }),
        ],
      ),
    );
  }
}
