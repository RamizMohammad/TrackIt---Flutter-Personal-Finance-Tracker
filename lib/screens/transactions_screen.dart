import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../widgets/transaction_tile.dart';
import '../services/providers.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TxnProvider>();
    final grouped = <String, List<FinanceTxn>>{};
    for (final t in p.items) {
      final key = DateTime(t.dateTime.year, t.dateTime.month, t.dateTime.day).toIso8601String();
      grouped.putIfAbsent(key, ()=>[]).add(t);
    }
    final keys = grouped.keys.toList()..sort((a,b)=>b.compareTo(a));

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: ()=>_showEditor(context),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 90),
        itemCount: keys.length,
        itemBuilder: (context, index) {
          final day = DateTime.parse(keys[index]);
          final items = grouped[keys[index]]!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text('${day.year}-${day.month}-${day.day}', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              ...items.map((t)=>TransactionTile(
                txn: t,
                onEdit: ()=>_showEditor(context, existing: t),
                onDelete: ()=>context.read<TxnProvider>().delete(t.id),
              )),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showEditor(BuildContext context, {FinanceTxn? existing}) async {
    final title = TextEditingController(text: existing?.title ?? '');
    final amount = TextEditingController(text: existing!=null ? existing.amount.toString() : '');
    final category = TextEditingController(text: existing?.category ?? '');
    DateTime dt = existing?.dateTime ?? DateTime.now();
    TxnType type = existing?.type ?? TxnType.expense;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx){
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 16, left: 16, right: 16, top: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(decoration: const InputDecoration(labelText: 'Title'), controller: title),
              const SizedBox(height: 8),
              TextField(decoration: const InputDecoration(labelText: 'Amount (₹)', prefixText: '₹ '), controller: amount, keyboardType: TextInputType.number),
              const SizedBox(height: 8),
              TextField(decoration: const InputDecoration(labelText: 'Category'), controller: category),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButton<TxnType>(
                      value: type,
                      items: const [
                        DropdownMenuItem(value: TxnType.income, child: Text('Income')),
                        DropdownMenuItem(value: TxnType.expense, child: Text('Expense')),
                      ],
                      onChanged: (v){ if (v!=null) { type = v; } },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                          initialDate: dt,
                        );
                        if (picked!=null) {
                          final time = await showTimePicker(context: ctx, initialTime: TimeOfDay.fromDateTime(dt));
                          dt = DateTime(
                            picked.year, picked.month, picked.day,
                            time?.hour ?? dt.hour, time?.minute ?? dt.minute);
                        }
                      },
                      child: const Text('Pick Date & Time'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  final a = double.tryParse(amount.text) ?? 0;
                  if (existing == null) {
                    await context.read<TxnProvider>().add(FinanceTxn(
                      id: 'tmp',
                      title: title.text,
                      amount: a,
                      category: category.text,
                      type: type,
                      dateTime: dt,
                    ));
                  } else {
                    existing.title = title.text;
                    existing.amount = a;
                    existing.category = category.text;
                    existing.dateTime = dt;
                    existing.type = type;
                    await context.read<TxnProvider>().update(existing);
                  }
                  // ignore: use_build_context_synchronously
                  Navigator.of(ctx).pop();
                },
                child: Text(existing==null ? 'Save' : 'Update'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      }
    );
  }
}
