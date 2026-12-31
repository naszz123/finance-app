import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/transaction.dart';
import 'services/database_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final databaseService = DatabaseService();
  await databaseService.initialize();
  
  runApp(MyApp(databaseService: databaseService));
}

class MyApp extends StatelessWidget {
  final DatabaseService databaseService;

  const MyApp({super.key, required this.databaseService});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TransactionProvider(databaseService: databaseService),
      child: MaterialApp(
        title: 'Finance App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

class TransactionProvider with ChangeNotifier {
  final DatabaseService _databaseService;
  List<Transaction> _transactions = [];
  double _balance = 0;
  String _filter = 'all'; // all, income, expense

  TransactionProvider({required DatabaseService databaseService})
      : _databaseService = databaseService {
    loadTransactions();
  }

  List<Transaction> get transactions => _transactions;
  double get balance => _balance;
  String get filter => _filter;

  set filter(String value) {
    _filter = value;
    notifyListeners();
  }

  Future<void> loadTransactions() async {
    _transactions = await _databaseService.getAllTransactions();
    _calculateBalance();
    notifyListeners();
  }

  Future<void> addTransaction(Transaction transaction) async {
    await _databaseService.addTransaction(transaction);
    await loadTransactions();
  }

  Future<void> deleteTransaction(String id) async {
    await _databaseService.deleteTransaction(id);
    await loadTransactions();
  }

  void _calculateBalance() {
    _balance = 0;
    for (var transaction in _transactions) {
      if (transaction.type == 'income') {
        _balance += transaction.amount;
      } else {
        _balance -= transaction.amount;
      }
    }
  }

  List<Transaction> get filteredTransactions {
    if (_filter == 'all') {
      return _transactions;
    } else {
      return _transactions.where((t) => t.type == _filter).toList();
    }
  }
}
