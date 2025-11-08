import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/transaction_service.dart';
import '../services/budget_service.dart';

class TxnProvider extends ChangeNotifier {
  final _service = TransactionService();
  List<FinanceTxn> _items = [];
  List<FinanceTxn> get items => _items;

  void load() { _items = _service.getAll(); notifyListeners(); }

  Future<void> add(FinanceTxn t) async {
    await _service.add(
      title: t.title,
      amount: t.amount,
      category: t.category,
      type: t.type,
      dateTime: t.dateTime,
    );
    load();
  }

  Future<void> update(FinanceTxn t) async { await _service.update(t); load(); }
  Future<void> delete(String id) async { await _service.delete(id); load(); }

  double get totalIncome =>
      _items.where((e)=>e.type==TxnType.income).fold(0.0,(p,e)=>p+e.amount);
  double get totalExpense =>
      _items.where((e)=>e.type==TxnType.expense).fold(0.0,(p,e)=>p+e.amount);
  double get balance => totalIncome - totalExpense;
}

class BudgetProvider extends ChangeNotifier {
  final _service = BudgetService();
  double _monthly = 0;
  double get monthly => _monthly;

  void load() { _monthly = _service.get().monthlyBudget; notifyListeners(); }
  Future<void> set(double amount) async { await _service.set(amount); load(); }
  double spentThisMonth(DateTime month) => _service.monthlySpent(month);
}
