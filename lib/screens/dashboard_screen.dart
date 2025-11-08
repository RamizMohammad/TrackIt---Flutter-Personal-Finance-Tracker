import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/format.dart';
import '../services/providers.dart';
import '../services/auth_service.dart';
import 'budget_screen.dart';
import 'transactions_screen.dart';
import 'charts_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _index = 0;
  final _pages = const [
    _HomeTab(),
    BudgetScreen(),
    TransactionsScreen(),
    ChartsScreen(),
  ];

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_)=>const LoginScreen()),
      (route)=>false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Finance Tracker'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i)=>setState(()=>_index=i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet), label: 'Budget'),
          NavigationDestination(icon: Icon(Icons.list), label: 'Txns'),
          NavigationDestination(icon: Icon(Icons.pie_chart), label: 'Charts'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TxnProvider>();
    final b = context.watch<BudgetProvider>();
    final spent = b.spentThisMonth(DateTime.now());
    final items = <Widget>[
      _statCard('Balance', formatShortAmount(p.balance)),
      _statCard('Income', formatShortAmount(p.totalIncome)),
      _statCard('Expense', formatShortAmount(p.totalExpense)),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Wrap(spacing: 12, runSpacing: 12, children: items),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _insight('Monthly Spent', formatShortAmount(spent)),
              _insight('Avg/Txn', p.items.isEmpty ? '₹0' : formatShortAmount(
                p.items.map((e)=>e.amount).reduce((a,b)=>a+b)/p.items.length)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value) {
    return SizedBox(
      width: 120,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _insight(String title, String value) {
    return SizedBox(
      width: 200,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
