import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/budget_progress.dart';
import '../services/providers.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final b = context.watch<BudgetProvider>();
    final spent = b.spentThisMonth(DateTime.now());
    _ctrl.text = b.monthly.toStringAsFixed(0);
    final remaining = (b.monthly - spent).clamp(0, double.infinity);
    String warn = '';
    if (b.monthly > 0) {
      final pct = spent / b.monthly;
      if (pct >= 1) warn = 'Budget reached!';
      else if (pct >= 0.8) warn = '80% of budget used';
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _ctrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Monthly Budget (₹)',
              prefixText: '₹ ',
            ),
            onSubmitted: (v){
              final d = double.tryParse(v) ?? 0;
              context.read<BudgetProvider>().set(d);
            },
          ),
          const SizedBox(height: 16),
          BudgetProgress(used: spent, total: b.monthly),
          const SizedBox(height: 8),
          if (warn.isNotEmpty) Text(warn, style: TextStyle(color: warn.contains('80%') ? Colors.orange : Colors.red)),
          const SizedBox(height: 16),
          Text('Remaining: ₹${remaining.toStringAsFixed(2)}'),
        ],
      ),
    );
  }
}
