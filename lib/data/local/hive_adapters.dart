// Purpose: Registers manual Hive adapters so local models work without code generation.
library;

import 'package:hive/hive.dart';

import '../models/budget_settings.dart';
import '../models/transaction_model.dart';

class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 1;

  @override
  TransactionModel read(BinaryReader reader) {
    final int fieldCount = reader.readByte();
    final Map<int, dynamic> fields = <int, dynamic>{
      for (int index = 0; index < fieldCount; index++)
        reader.readByte(): reader.read(),
    };

    return TransactionModel(
      id: fields[0] as String,
      amount: fields[1] as double,
      note: fields[2] as String,
      date: fields[3] as DateTime,
      categoryKey: fields[4] as String,
      type: TransactionType.values[fields[5] as int],
    );
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.note)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.categoryKey)
      ..writeByte(5)
      ..write(obj.type.index);
  }
}

class BudgetSettingsAdapter extends TypeAdapter<BudgetSettings> {
  @override
  final int typeId = 2;

  @override
  BudgetSettings read(BinaryReader reader) {
    final int fieldCount = reader.readByte();
    final Map<int, dynamic> fields = <int, dynamic>{
      for (int index = 0; index < fieldCount; index++)
        reader.readByte(): reader.read(),
    };

    final Map<dynamic, dynamic> rawMap =
        fields[1] as Map<dynamic, dynamic>? ?? <dynamic, dynamic>{};
    return BudgetSettings(
      monthlyBudget: fields[0] as double,
      categoryLimits: rawMap.map(
        (dynamic key, dynamic value) =>
            MapEntry(key as String, value as double),
      ),
    );
  }

  @override
  void write(BinaryWriter writer, BudgetSettings obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.monthlyBudget)
      ..writeByte(1)
      ..write(obj.categoryLimits);
  }
}
