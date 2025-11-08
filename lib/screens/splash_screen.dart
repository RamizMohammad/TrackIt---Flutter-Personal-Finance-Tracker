import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import '../database/hive_boxes.dart';
import '../services/auth_service.dart';
import '../services/providers.dart';
import 'onboarding_screen.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await HiveBoxes.init();
    context.read<TxnProvider>().load();
    context.read<BudgetProvider>().load();
    final app = Hive.box(HiveBoxes.app);
    final seen = app.get('seenOnboarding') == true;
    final auth = AuthService();
    final email = await auth.loggedInEmail;

    await Future.delayed(const Duration(milliseconds: 300));
    if (!seen) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_)=>const OnboardingScreen()));
    } else if (email != null) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_)=>const DashboardScreen()));
    } else {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_)=>const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
