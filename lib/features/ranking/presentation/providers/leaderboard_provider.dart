import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/ranking_repository_impl.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';

// StreamProvider o'rniga FutureProvider qo'yildi
final leaderboardProvider = FutureProvider.family<List<LeaderboardEntryEntity>, String>((ref, testSetId) async {
  final rankingRepository = ref.watch(rankingRepositoryProvider);
  return await rankingRepository.getLeaderboard(testSetId, limit: 5);
});