import 'package:flutter/material.dart';

class BudgetProgress extends StatelessWidget {
  final double used;
  final double total;
  const BudgetProgress({super.key, required this.used, required this.total});

  @override
  Widget build(BuildContext context) {
    final pct = total <= 0 ? 0.0 : (used / total).clamp(0, 1);
    Color bar = Colors.green;
    if (pct >= 1) bar = Colors.red;
    else if (pct >= 0.8) bar = Colors.orange;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(value: pct.toDouble(), minHeight: 10, color: bar),
        const SizedBox(height: 8),
        Text('${(pct*100).toStringAsFixed(0)}% used'),
      ],
    );
  }
}
