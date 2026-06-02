import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import '../../domain/repositories/ranking_repository.dart';

final rankingRepositoryProvider = Provider<RankingRepository>((ref) {
  return RankingRepositoryImpl(FirebaseFirestore.instance);
});

class RankingRepositoryImpl implements RankingRepository {
  final FirebaseFirestore _firestore;
  static const String _testSetsCollection = 'test_sets';
  static const String _leaderboardSubCollection = 'leaderboard';

  RankingRepositoryImpl(this._firestore);

  @override
  Future<void> submitScore({
    required String testSetId,
    required LeaderboardEntryEntity entry,
  }) async {
    try {
      final docRef = _firestore
          .collection(_testSetsCollection)
          .doc(testSetId)
          .collection(_leaderboardSubCollection)
          .doc(entry.userId);

      await docRef.set({
        'userName': entry.userName,
        'userAvatarUrl': entry.userAvatarUrl,
        'score': entry.score,
        'totalQuestions': entry.totalQuestions,
        'timeTakenMillis': entry.timeTaken.inMilliseconds,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Oflayn holatda xato bermasligi uchun
    }
  }

  @override
  Future<List<LeaderboardEntryEntity>> getLeaderboard(String testSetId, {int limit = 5}) async {
    try {
      final snapshot = await _firestore
          .collection(_testSetsCollection)
          .doc(testSetId)
          .collection(_leaderboardSubCollection)
          .orderBy('score', descending: true)
          .orderBy('timeTakenMillis', descending: false)
          .limit(limit)
          .get(); // <-- Stream (.snapshots) emas, bitta so'rov (.get)

      return snapshot.docs.map((doc) => _mapDoc(doc)).toList();
    } catch (e) {
      return[]; // Internet yo'q bo'lsa, bo'sh ro'yxat qaytadi
    }
  }

  @override
  Future<List<LeaderboardEntryEntity>> getTopN(String testSetId, int n) async {
    try {
      final snapshot = await _firestore
          .collection(_testSetsCollection)
          .doc(testSetId)
          .collection(_leaderboardSubCollection)
          .orderBy('score', descending: true)
          .orderBy('timeTakenMillis', descending: false)
          .limit(n)
          .get();

      return snapshot.docs.map((doc) => _mapDoc(doc)).toList();
    } catch (e) {
      return[];
    }
  }

  @override
  Future<int> getUserRank(String testSetId, int score, int timeTakenMillis) async {
    try {
      final higherScoresQuery = await _firestore
          .collection(_testSetsCollection)
          .doc(testSetId)
          .collection(_leaderboardSubCollection)
          .where('score', isGreaterThan: score)
          .count()
          .get();

      final sameScoreFasterQuery = await _firestore
          .collection(_testSetsCollection)
          .doc(testSetId)
          .collection(_leaderboardSubCollection)
          .where('score', isEqualTo: score)
          .where('timeTakenMillis', isLessThan: timeTakenMillis)
          .count()
          .get();

      int rank = (higherScoresQuery.count ?? 0) + (sameScoreFasterQuery.count ?? 0) + 1;
      return rank;
    } catch (e) {
      return 0;
    }
  }

  @override
  Future<Map<String, dynamic>> getPaginatedLeaderboard(
      String testSetId, {
        DocumentSnapshot? lastDocument,
        int limit = 10,
      }) async {
    try {
      var query = _firestore
          .collection(_testSetsCollection)
          .doc(testSetId)
          .collection(_leaderboardSubCollection)
          .orderBy('score', descending: true)
          .orderBy('timeTakenMillis', descending: false)
          .limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.get();
      final docs = snapshot.docs;

      return {
        'entries': docs.map((doc) => _mapDoc(doc)).toList(),
        'lastDocument': docs.isNotEmpty ? docs.last : null,
      };
    } catch (e) {
      return {
        'entries': <LeaderboardEntryEntity>[],
        'lastDocument': null,
      };
    }
  }

  LeaderboardEntryEntity _mapDoc(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LeaderboardEntryEntity(
      userId: doc.id,
      userName: data['userName'] ?? 'Noma\'lum',
      userAvatarUrl: data['userAvatarUrl'],
      score: data['score'] ?? 0,
      totalQuestions: data['totalQuestions'] ?? 0,
      timeTaken: Duration(milliseconds: data['timeTakenMillis'] ?? 0),
      timestamp: (data['timestamp'] as Timestamp? ?? Timestamp.now()).toDate(),
    );
  }
}