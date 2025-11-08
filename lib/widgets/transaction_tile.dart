import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../utils/format.dart';

class TransactionTile extends StatelessWidget {
  final FinanceTxn txn;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  const TransactionTile({super.key, required this.txn, this.onEdit, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isIncome = txn.type == TxnType.income;
    return ListTile(
      leading: CircleAvatar(child: Text(isIncome ? '+' : '−')),
      title: Text(txn.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${txn.category} • ${formatDate(txn.dateTime)}', maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        (isIncome ? '' : '-') + formatAmount(txn.amount),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: isIncome ? Colors.green : Colors.red,
        ),
      ),
      onTap: onEdit,
      onLongPress: onDelete,
    );
  }
}
