import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';
import '../database/hive_boxes.dart';
import '../models/user.dart';

class AuthService {
  final _users = Hive.box(HiveBoxes.users);
  final _app = Hive.box(HiveBoxes.app);

  String _hash(String input) => sha256.convert(utf8.encode(input)).toString();

  Future<String?> get loggedInEmail async => _app.get('loggedInEmail');

  Future<bool> signup(String email, String password, String confirm) async {
    if (password != confirm) return false;
    if (!_isValidEmail(email) || !_isValidPassword(password)) return false;
    if (_users.containsKey(email)) return false;
    final hash = _hash(password);
    _users.put(email, AppUser(email: email, passwordHash: hash).toMap());
    _app.put('loggedInEmail', email);
    return true;
  }

  Future<bool> login(String email, String password) async {
    final data = _users.get(email);
    if (data == null) return false;
    final user = AppUser.fromMap(Map<String, dynamic>.from(data));
    if (user.passwordHash != _hash(password)) return false;
    _app.put('loggedInEmail', email);
    return true;
  }

  Future<void> logout() async {
    await _app.delete('loggedInEmail');
  }

  bool _isValidEmail(String email) => RegExp(r'^\S+@\S+\.\S+$').hasMatch(email);
  bool _isValidPassword(String p) => p.length >= 6;
}
