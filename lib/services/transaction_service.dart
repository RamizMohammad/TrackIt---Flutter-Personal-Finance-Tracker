import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../database/hive_boxes.dart';
import '../models/transaction.dart';

class TransactionService {
  final _box = Hive.box(HiveBoxes.txns);
  final _uuid = const Uuid();

  List<FinanceTxn> getAll() {
    final list = <FinanceTxn>[];
    for (final key in _box.keys) {
      final map = Map<String, dynamic>.from(_box.get(key));
      list.add(FinanceTxn.fromMap(map));
    }
    list.sort((a,b)=>b.dateTime.compareTo(a.dateTime));
    return list;
  }

  Future<void> add({
    required String title,
    required double amount,
    required String category,
    required TxnType type,
    required DateTime dateTime,
  }) async {
    final id = _uuid.v4();
    final txn = FinanceTxn(
      id: id,
      title: title,
      amount: amount,
      category: category,
      type: type,
      dateTime: dateTime,
    );
    await _box.put(id, txn.toMap());
  }

  Future<void> update(FinanceTxn txn) async => _box.put(txn.id, txn.toMap());
  Future<void> delete(String id) async => _box.delete(id);
}
