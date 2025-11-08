import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'dashboard_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;
  final _auth = AuthService();
  String? _error;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final ok = await _auth.signup(_email.text.trim(), _password.text, _confirm.text);
    if (!ok) {
      setState(()=>_error='Sign up failed. Check email/password or existing account.');
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_)=>const DashboardScreen()),
      (route)=>false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign up')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            children: [
              TextFormField(
                controller: _email,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                decoration: InputDecoration(
                  labelText: 'Password',
                  suffixIcon: IconButton(
                    icon: Icon(_obscure1 ? Icons.visibility : Icons.visibility_off),
                    onPressed: ()=>setState(()=>_obscure1=!_obscure1),
                  ),
                ),
                obscureText: _obscure1,
                validator: (v)=> (v==null || v.length<6) ? 'Min 6 chars' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirm,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  suffixIcon: IconButton(
                    icon: Icon(_obscure2 ? Icons.visibility : Icons.visibility_off),
                    onPressed: ()=>setState(()=>_obscure2=!_obscure2),
                  ),
                ),
                obscureText: _obscure2,
                validator: (v)=> (v==null || v != _password.text) ? 'Passwords must match' : null,
              ),
              const SizedBox(height: 8),
              if (_error!=null) Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              FilledButton(onPressed: _submit, child: const Text('Create Account')),
            ],
          ),
        ),
      ),
    );
  }
}
