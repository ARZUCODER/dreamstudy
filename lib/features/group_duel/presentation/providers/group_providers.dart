import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/group_repository_impl.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/entities/group_member_entity.dart';


// Guruh ma'lumotlarini ID bo'yicha jonli olib turish (Firestore)
final groupStreamProvider = StreamProvider.family<GroupEntity?, String>((ref, groupId) {
  return ref.watch(groupRepositoryProvider).getGroupStream(groupId);
});

// Guruh a'zolarini ID bo'yicha jonli olib turish (Endi RTDB dan ishlaydi, real-time qotmasdan)
final groupMembersStreamProvider = StreamProvider.family<List<GroupMemberEntity>, String>((ref, groupId) {
  return ref.watch(groupRepositoryProvider).getGroupMembersStream(groupId);
});

// Duel xonasini boshqarish uchun Notifier
final groupNotifierProvider = StateNotifierProvider<GroupNotifier, AsyncValue<void>>((ref) {
  return GroupNotifier(ref);
});

class GroupNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  GroupNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<void> startGame(String groupId) async {
    state = const AsyncValue.loading();
    try {
      await _ref.read(groupRepositoryProvider).startGame(groupId);
      state = const AsyncValue.data(null);
    } catch(e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateUserProgress(String groupId, String userId, {required int newScore, required int newProgress}) async {
    // State'ni o'zgartirish shart emas, chunki RTDB fonda juda tez ishlaydi.
    // Agar loading qilsak UI qotib qoladi.
    try {
      await _ref.read(groupRepositoryProvider).updateUserProgress(groupId, userId, newScore: newScore, newProgress: newProgress);
    } catch (e) {
      // Xatolikni inobatga olmaslik (UI block bo'lmasligi uchun)
    }
  }

  Future<void> finishTestForUser(String groupId, String userId) async {
    try {
      await _ref.read(groupRepositoryProvider).finishTestForUser(groupId, userId);
    } catch (e) {
      // Xatolikni inobatga olmaslik
    }
  }
}