import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../database/hive_boxes.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  void _finish() {
    Hive.box(HiveBoxes.app).put('seenOnboarding', true);
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_)=>const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome')),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (i)=>setState(()=>_index=i),
              children: const [
                Center(child: Text('Track your money with ₹')),
                Center(child: Text('Set budgets and get alerts')),
                Center(child: Text('Beautiful charts & insights')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(onPressed: _finish, child: const Text('Skip')),
                ElevatedButton(
                  onPressed: _index==2 ? _finish : () {
                    _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                  },
                  child: Text(_index==2 ? 'Start' : 'Next'),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
