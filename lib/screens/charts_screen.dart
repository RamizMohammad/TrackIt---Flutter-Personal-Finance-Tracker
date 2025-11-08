import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../services/providers.dart';
import '../utils/format.dart';

class ChartsScreen extends StatelessWidget {
  const ChartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final txns = context.watch<TxnProvider>().items;

    final expenseByCat = <String, double>{};
    for (final t in txns.where((t)=>t.type==TxnType.expense)) {
      expenseByCat.update(t.category, (v)=>v+t.amount, ifAbsent: ()=>t.amount);
    }

    final now = DateTime.now();
    final monthly = <String, double>{};
    for (int i=5;i>=0;i--) {
      final m = DateTime(now.year, now.month - i, 1);
      final label = '${m.month}/${m.year%100}';
      monthly[label] = 0;
    }
    for (final t in txns.where((t)=>t.type==TxnType.expense)) {
      final label = '${t.dateTime.month}/${t.dateTime.year%100}';
      if (monthly.containsKey(label)) {
        monthly[label] = (monthly[label] ?? 0) + t.amount;
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Category-wise Expenses'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 48,
                        sections: expenseByCat.entries.map((e)=>PieChartSectionData(
                          value: e.value,
                          title: e.key.length > 8 ? '${e.key.substring(0,8)}…' : e.key,
                          titleStyle: const TextStyle(fontSize: 10),
                        )).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Monthly Expense (last 6 months)'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 220,
                    child: BarChart(
                      BarChartData(
                        gridData: FlGridData(show: true),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 36,
                            getTitlesWidget: (v, meta){
                              return Text(formatShortAmount(v), style: const TextStyle(fontSize: 9));
                            }
                          )),
                          bottomTitles: AxisTitles(sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, meta){
                              final idx = v.toInt();
                              if (idx<0 || idx>=monthly.length) return const SizedBox.shrink();
                              final label = monthly.keys.elementAt(idx);
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(label, style: const TextStyle(fontSize: 9)),
                              );
                            }
                          )),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        barGroups: [
                          for (int i=0; i<monthly.length; i++)
                            BarChartGroupData(x: i, barRods: [BarChartRodData(toY: monthly.values.elementAt(i))]),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
