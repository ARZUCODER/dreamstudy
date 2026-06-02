import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../history/presentation/providers/mistakes_provider.dart';
import '../../../ai_mentor/presentation/providers/ai_provider.dart';

final aiDiagnosticsProvider = FutureProvider<String>((ref) async {
  try {
    final mistakes = ref.watch(mistakesProvider).value;
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T').first;

    final lastDate = prefs.getString('ai_diagnostics_last_date');
    final cachedResult = prefs.getString('ai_diagnostics_cache');

    if (lastDate == today && cachedResult != null) {
      return cachedResult;
    }

    if (mistakes == null || mistakes.isEmpty) {
      return "Hali yetarli statistika yig'ilmadi. Testlarni ishlashda davom eting va men sizning kuchli va zaif tomonlaringizni tahlil qilib beraman!";
    }

    final categoryCounts = <String, int>{};
    for (var m in mistakes) {
      categoryCounts[m.categoryId] = (categoryCounts[m.categoryId] ?? 0) + 1;
    }

    var sortedEntries = categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    String summary = sortedEntries.take(3).map((e) => "${e.key}: ${e.value} ta xato").join(", ");

    final aiDataSource = ref.read(aiRemoteDataSourceProvider);
    final result = await aiDataSource.getProfileDiagnostics(summary);

    if (!result.contains("band") && !result.contains("Xatolik")) {
      await prefs.setString('ai_diagnostics_last_date', today);
      await prefs.setString('ai_diagnostics_cache', result);
    }

    return result;
  } catch (e) {
    return "Tizimda vaqtincha uzilish yuz berdi. Natijalaringiz baribir ajoyib, birozdan so'ng qayta urinib ko'ring!";
  }
});