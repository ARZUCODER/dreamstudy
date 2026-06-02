import 'package:cloud_firestore/cloud_firestore.dart';
import '../entities/leaderboard_entry_entity.dart';

abstract class RankingRepository {
  Future<void> submitScore({
    required String testSetId,
    required LeaderboardEntryEntity entry,
  });

  // XARAJATNI QISQARTIRISH: Stream o'rniga Future qildik
  Future<List<LeaderboardEntryEntity>> getLeaderboard(
      String testSetId, {
        int limit = 5,
      });

  Future<List<LeaderboardEntryEntity>> getTopN(String testSetId, int n);

  Future<int> getUserRank(String testSetId, int score, int timeTakenMillis);

  Future<Map<String, dynamic>> getPaginatedLeaderboard(
      String testSetId, {
        DocumentSnapshot? lastDocument,
        int limit = 10,
      });
}