import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class BruteForceService {
  static const int _maxAttempts = 3;
  static const Duration _lockoutDuration = Duration(days: 1);

  // Kalitni email'ga xos qilib yaratadi
  String _key(String email) => 'login_attempt_$email';

  // Email bloklanganmi yoki yo'qligini tekshiradi
  Future<bool> isLockedOut(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key(email));
    if (data == null) return false;

    final map = json.decode(data);
    if (map['lockout_until'] == null) return false;

    final lockoutUntil = DateTime.parse(map['lockout_until']);
    if (DateTime.now().isAfter(lockoutUntil)) {
      // Agar muddat o'tgan bo'lsa, yozuvni o'chirib yuboramiz
      await prefs.remove(_key(email));
      return false;
    }

    return true;
  }

  // Noto'g'ri urinishni qayd etadi
  Future<void> recordFailedAttempt(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _key(email);
    final data = prefs.getString(key);
    int attempts = 0;

    if (data != null) {
      attempts = json.decode(data)['attempts'] ?? 0;
    }
    attempts++;

    if (attempts >= _maxAttempts) {
      final lockoutUntil = DateTime.now().add(_lockoutDuration);
      await prefs.setString(
          key,
          json.encode({
            'attempts': attempts,
            'lockout_until': lockoutUntil.toIso8601String(),
          }));
    } else {
      await prefs.setString(
          key,
          json.encode({
            'attempts': attempts,
            'lockout_until': null,
          }));
    }
  }

  // Muvaffaqiyatli kirishda urinishlarni tozalaydi
  Future<void> recordSuccessfulAttempt(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(email));
  }
}