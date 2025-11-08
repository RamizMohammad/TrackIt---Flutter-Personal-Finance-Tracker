import 'package:hive/hive.dart';
import '../database/hive_boxes.dart';
import '../models/budget.dart';
import '../models/transaction.dart';

class BudgetService {
  final _budget = Hive.box(HiveBoxes.budget);
  final _txns = Hive.box(HiveBoxes.txns);

  Budget get() {
    final map = _budget.get('monthly') as Map?;
    if (map == null) return Budget(monthlyBudget: 0);
    return Budget.fromMap(Map<String, dynamic>.from(map));
  }

  Future<void> set(double amount) async {
    await _budget.put('monthly', Budget(monthlyBudget: amount).toMap());
  }

  double monthlySpent(DateTime month) {
    double sum = 0;
    for (final key in _txns.keys) {
      final map = Map<String, dynamic>.from(_txns.get(key));
      final t = DateTime.fromMillisecondsSinceEpoch(map['dateTime']);
      final sameMonth = t.year == month.year && t.month == month.month;
      final isExpense = (map['type'] ?? 1) == TxnType.expense.index;
      if (sameMonth && isExpense) {
        sum += (map['amount'] as num).toDouble();
      }
    }
    return sum;
  }
}
