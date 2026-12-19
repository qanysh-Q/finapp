import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/transaction.dart';
import '../services/rates_service.dart';
import '../theme/app_theme.dart';

class FinanceProvider extends ChangeNotifier {
  FinanceProvider(this._prefs, this.themeId, {this.profileId = 'guest'}) {
    usdRate = _prefs.getDouble('usdRate');
    _restoreTransactions();
  }
  final SharedPreferences _prefs;
  final List<Transaction> _transactions = [];
  String themeId;
  String profileId;
  bool get darkMode => ThemePreset.byId(themeId).isDark;
  double? usdRate;
  bool loadingRate = false;
  String? rateError;
  List<Transaction> get transactions => List.unmodifiable(_transactions);
  double get income =>
      _transactions.where((t) => t.isIncome).fold(0, (a, t) => a + t.amount);
  double get expenses =>
      _transactions.where((t) => !t.isIncome).fold(0, (a, t) => a + t.amount);
  double get balance => income - expenses;
  String get _storageKey => 'transactions_$profileId';
  static const double monthlyBudget = 250000;

  double get monthlyExpenses {
    final now = DateTime.now();
    return _transactions
        .where(
          (t) =>
              !t.isIncome &&
              t.date.year == now.year &&
              t.date.month == now.month,
        )
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  Future<void> _restoreTransactions() async {
    _transactions.clear();
    notifyListeners();
    final raw =
        _prefs.getString(_storageKey) ??
        (profileId == 'guest' ? _prefs.getString('transactions') : null);
    if (raw != null) {
      try {
        final rows = jsonDecode(raw) as List<dynamic>;
        _transactions.addAll(
          rows.map((e) => Transaction.fromJson(e as Map<String, dynamic>)),
        );
      } catch (_) {
        _transactions.clear();
      }
      notifyListeners();
    } else if (profileId == 'guest') {
      _transactions.addAll([
        Transaction(
          id: '1',
          title: 'Зарплата',
          category: 'Доход',
          amount: 420000,
          date: DateTime.now(),
          isIncome: true,
        ),
        Transaction(
          id: '2',
          title: 'Продукты',
          category: 'Покупки',
          amount: 12450,
          date: DateTime.now(),
          isIncome: false,
        ),
        Transaction(
          id: '3',
          title: 'Кофейня',
          category: 'Еда',
          amount: 2800,
          date: DateTime.now(),
          isIncome: false,
        ),
      ]);
      await _saveTransactions();
    }
  }

  Future<void> switchProfile(String id) async {
    if (profileId == id) return;
    profileId = id;
    await _restoreTransactions();
  }

  Future<void> addTransaction({
    required String title,
    required double amount,
    required bool isIncome,
    required String category,
    required DateTime date,
    String comment = '',
    List<String> tags = const [],
  }) async {
    _transactions.insert(
      0,
      Transaction(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        category: category,
        amount: amount,
        date: date,
        isIncome: isIncome,
        comment: comment,
        tags: tags,
      ),
    );
    await _saveTransactions();
    notifyListeners();
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final index = _transactions.indexWhere((item) => item.id == transaction.id);
    if (index == -1) return;
    _transactions[index] = transaction;
    await _saveTransactions();
    notifyListeners();
  }

  Future<int?> removeTransaction(String id) async {
    final index = _transactions.indexWhere((item) => item.id == id);
    if (index == -1) return null;
    _transactions.removeAt(index);
    await _saveTransactions();
    notifyListeners();
    return index;
  }

  Future<void> restoreTransaction(Transaction transaction, int index) async {
    if (_transactions.any((item) => item.id == transaction.id)) return;
    _transactions.insert(index.clamp(0, _transactions.length), transaction);
    await _saveTransactions();
    notifyListeners();
  }

  Future<void> _saveTransactions() async => _prefs.setString(
    _storageKey,
    jsonEncode(_transactions.map((t) => t.toJson()).toList()),
  );
  Future<void> setTheme(String id) async {
    themeId = ThemePreset.byId(id).id;
    await _prefs.setString('themeId', themeId);
    await _prefs.setBool('darkMode', darkMode);
    notifyListeners();
  }

  Future<void> toggleTheme() => setTheme(darkMode ? 'light' : 'dark');

  Future<void> loadRates() async {
    loadingRate = true;
    rateError = null;
    notifyListeners();
    try {
      usdRate = await RatesService().getUsdRate();
    } catch (_) {
      rateError = 'Нет соединения. Проверь интернет и попробуй снова.';
    }
    if (usdRate != null) {
      await _prefs.setDouble('usdRate', usdRate!);
    }
    loadingRate = false;
    notifyListeners();
  }
}
