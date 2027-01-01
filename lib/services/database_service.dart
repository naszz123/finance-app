import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction.dart';

class DatabaseService {
  static const String _boxName = 'transactions_box';
  Box<Transaction>? _box;

  Future<void> initialize() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TransactionAdapter());
    await Hive.openBox<Transaction>(_boxName);
    _box = Hive.box<Transaction>(_boxName);
  }

  Future<List<Transaction>> getAllTransactions() async {
    if (_box == null) return [];
    return _box!.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addTransaction(Transaction transaction) async {
    if (_box == null) return;
    await _box!.put(transaction.id, transaction);
  }

  Future<void> updateTransaction(Transaction transaction) async {
    if (_box == null) return;
    await _box!.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    if (_box == null) return;
    await _box!.delete(id);
  }

  Future<double> getTotalBalance() async {
    if (_box == null) return 0;
    double balance = 0;
    for (var transaction in _box!.values) {
      if (transaction.type == 'income') {
        balance += transaction.amount;
      } else {
        balance -= transaction.amount;
      }
    }
    return balance;
  }

  Future<List<Transaction>> getTransactionsByType(String type) async {
    if (_box == null) return [];
    return _box!.values
        .where((t) => t.type == type)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> close() async {
    await Hive.close();
  }
}

// Hive Adapter for Transaction
class TransactionAdapter extends TypeAdapter<Transaction> {
  @override
  final int typeId = 0;

  @override
  Transaction read(BinaryReader reader) {
    return Transaction(
      id: reader.readString(),
      type: reader.readString(),
      amount: reader.readDouble(),
      category: reader.readString(),
      date: DateTime.parse(reader.readString()),
      note: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, Transaction obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.type);
    writer.writeDouble(obj.amount);
    writer.writeString(obj.category);
    writer.writeString(obj.date.toIso8601String());
    writer.writeString(obj.note ?? '');
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionAdapter && runtimeType == other.runtimeType;
}
