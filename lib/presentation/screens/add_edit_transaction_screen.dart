// Purpose: Creates and edits income or expense records with real validation.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_categories.dart';
import '../../data/models/transaction_model.dart';
import '../providers/app_providers.dart';
import '../widgets/primary_action_button.dart';

class AddEditTransactionScreen extends ConsumerStatefulWidget {
  const AddEditTransactionScreen({super.key, this.transaction});

  final TransactionModel? transaction;

  @override
  ConsumerState<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState
    extends ConsumerState<AddEditTransactionScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late TransactionType _type;
  late DateTime _selectedDate;
  String? _selectedCategoryKey;
  bool _isSaving = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final TransactionModel? transaction = widget.transaction;
    _amountController = TextEditingController(
      text: transaction != null ? transaction.amount.toStringAsFixed(0) : '',
    );
    _noteController = TextEditingController(text: transaction?.note ?? '');
    _type = transaction?.type ?? TransactionType.expense;
    _selectedDate = transaction?.date ?? DateTime.now();
    _selectedCategoryKey =
        transaction?.categoryKey ?? AppCategories.items.first.key;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    final double amount = double.parse(
      _amountController.text.trim().replaceAll(',', '.'),
    );
    final TransactionModel transaction =
        (widget.transaction ??
                TransactionModel(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  amount: amount,
                  note: _noteController.text.trim(),
                  date: _selectedDate,
                  categoryKey: _selectedCategoryKey!,
                  type: _type,
                ))
            .copyWith(
              amount: amount,
              note: _noteController.text.trim(),
              date: _selectedDate,
              categoryKey: _selectedCategoryKey,
              type: _type,
            );

    await ref
        .read(financeControllerProvider.notifier)
        .saveTransaction(transaction);
    ref.read(adMobServiceProvider).registerTransactionSaved();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'Tranzaksiya yangilandi' : 'Tranzaksiya saqlandi',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _pickDate() async {
    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() => _selectedDate = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Tranzaksiyani tahrirlash' : 'Yangi tranzaksiya',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: <Widget>[
              SegmentedButton<TransactionType>(
                segments: const <ButtonSegment<TransactionType>>[
                  ButtonSegment<TransactionType>(
                    value: TransactionType.expense,
                    label: Text('Expense'),
                    icon: Icon(Icons.trending_down_rounded),
                  ),
                  ButtonSegment<TransactionType>(
                    value: TransactionType.income,
                    label: Text('Income'),
                    icon: Icon(Icons.trending_up_rounded),
                  ),
                ],
                selected: <TransactionType>{_type},
                onSelectionChanged: (Set<TransactionType> value) {
                  setState(() => _type = value.first);
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Summa',
                  hintText: 'Masalan 125000',
                ),
                validator: (String? value) {
                  final double? parsed = double.tryParse(
                    (value ?? '').trim().replaceAll(',', '.'),
                  );
                  if (parsed == null || parsed <= 0) {
                    return 'Please enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Izoh',
                  hintText: 'Nima uchun sarflandi yoki tushum manbai',
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Sana',
                    suffixIcon: Icon(Icons.calendar_today_rounded),
                  ),
                  child: Text(
                    MaterialLocalizations.of(
                      context,
                    ).formatMediumDate(_selectedDate),
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Kategoriya', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: AppCategories.items.map((category) {
                  final bool isSelected = _selectedCategoryKey == category.key;
                  return ChoiceChip(
                    selected: isSelected,
                    showCheckmark: false,
                    avatar: Icon(
                      category.icon,
                      size: 18,
                      color: isSelected
                          ? category.color
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    label: Text(category.title),
                    onSelected: (_) {
                      setState(() => _selectedCategoryKey = category.key);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),
              PrimaryActionButton(
                label: _isEditing ? 'Yangilash' : 'Saqlash',
                icon: _isEditing ? Icons.save_rounded : Icons.check_rounded,
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
