// Purpose: Initializes Hive and exposes opened boxes for repositories.
library;

import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../models/budget_settings.dart';
import '../models/transaction_model.dart';
import 'hive_adapters.dart';

class AppDatabase {
  const AppDatabase._();

  static Future<void> initialize() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TransactionModelAdapter());
    }

    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(BudgetSettingsAdapter());
    }

    await Hive.openBox<TransactionModel>(AppConstants.transactionsBoxName);
    await Hive.openBox<BudgetSettings>(AppConstants.budgetBoxName);
  }

  static Box<TransactionModel> get transactionsBox {
    return Hive.box<TransactionModel>(AppConstants.transactionsBoxName);
  }

  static Box<BudgetSettings> get budgetBox {
    return Hive.box<BudgetSettings>(AppConstants.budgetBoxName);
  }
}
