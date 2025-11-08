import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveBoxes {
  static const users = 'users_box';
  static const txns = 'transactions_box';
  static const budget = 'budget_box';
  static const app = 'app_box'; // flags like seenOnboarding, loggedInEmail

  static Future<void> init() async {
    await Hive.initFlutter();
    final encryptionKey = await _getOrCreateEncryptionKey();
    await Hive.openBox(users, encryptionCipher: HiveAesCipher(encryptionKey));
    await Hive.openBox(txns, encryptionCipher: HiveAesCipher(encryptionKey));
    await Hive.openBox(budget, encryptionCipher: HiveAesCipher(encryptionKey));
    await Hive.openBox(app); // app flags not encrypted
  }

  static Future<List<int>> _getOrCreateEncryptionKey() async {
    const storage = FlutterSecureStorage();
    const keyName = 'hive_key';
    final existing = await storage.read(key: keyName);
    if (existing != null) {
      return base64Url.decode(existing);
    }
    final key = Hive.generateSecureKey();
    await storage.write(key: keyName, value: base64UrlEncode(key));
    return key;
  }
}
