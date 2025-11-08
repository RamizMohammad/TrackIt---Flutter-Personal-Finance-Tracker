import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'dashboard_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  final _auth = AuthService();
  String? _error;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final ok = await _auth.login(_email.text.trim(), _password.text);
    if (!ok) {
      setState(()=>_error='Invalid credentials');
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
      appBar: AppBar(title: const Text('Login')),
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
                    icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                    onPressed: ()=>setState(()=>_obscure=!_obscure),
                  ),
                ),
                obscureText: _obscure,
                validator: (v)=> (v==null || v.length<6) ? 'Min 6 chars' : null,
              ),
              const SizedBox(height: 8),
              if (_error!=null) Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              FilledButton(onPressed: _submit, child: const Text('Login')),
              const SizedBox(height: 8),
              TextButton(
                onPressed: ()=>Navigator.of(context).push(MaterialPageRoute(builder: (_)=>const SignupScreen())),
                child: const Text('Create account'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
