import '../../../history/domain/repositories/history_repository.dart';
import '../entities/user_stats_entity.dart';
import '../../../history/domain/entities/test_result_entity.dart';

class GetUserStatsUseCase {
  final HistoryRepository repository;

  GetUserStatsUseCase(this.repository);

  Future<UserStatsEntity> call() async {
    // Repositorydan barcha yechilgan testlarni olishimiz kerak
    // Hozir HistoryRepository faqat mistakes ni qaytaradi, uni kengaytiramiz
    // (Quyida HistoryRepository ga getAllResults qo'shilgan deb tasavvur qilamiz)

    // Vaqtincha mistakes orqali hisoblaymiz (MVP uchun)
    final mistakes = await repository.getMistakes();

    // Real loyihada Isar'dan hamma natijalarni tortib olish kerak:
    // final allResults = await repository.getAllResults();

    // Simulyatsiya (Chunki hozir faqat mistakes yozdik):
    int simulatedTotal = mistakes.length * 3; // Taxminan 3 tadan 1 tasida xato qiladi deb
    int correct = simulatedTotal - mistakes.length;

    return UserStatsEntity(
      totalSolved: simulatedTotal,
      totalCorrect: correct,
      totalMistakes: mistakes.length,
      categoryPerformance: {}, // Keyinchalik hisoblanadi
    );
  }
}