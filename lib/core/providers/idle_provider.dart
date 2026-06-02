import 'package:flutter_riverpod/flutter_riverpod.dart';

// Foydalanuvchi uxlab qolgani yoki telefonni tashlab ketganini bildiruvchi holat
final idleProvider = StateProvider<bool>((ref) => false);