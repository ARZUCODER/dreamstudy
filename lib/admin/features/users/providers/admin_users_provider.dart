import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/admin_users_repository.dart';

final adminUsersProvider = StateNotifierProvider<AdminUsersNotifier, AsyncValue<List<Map<String, dynamic>>>>((ref) {
  return AdminUsersNotifier(ref.read(adminUsersRepositoryProvider));
});

class AdminUsersNotifier extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final AdminUsersRepository _repository;

  AdminUsersNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    state = const AsyncValue.loading();
    try {
      final users = await _repository.getAllUsers();
      state = AsyncValue.data(users);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> toggleBlock(String uid, bool currentStatus) async {
    try {
      await _repository.toggleUserBlock(uid, !currentStatus);
      await fetchUsers();
    } catch (e) {}
  }

  Future<void> togglePremium(String uid, bool hasPremium) async {
    try {
      if (hasPremium) {
        await _repository.revokePremium(uid);
      } else {
        await _repository.grantPremium(uid, 30);
      }
      await fetchUsers();
    } catch (e) {}
  }

  Future<void> deleteUser(String uid) async {
    try {
      await _repository.deleteUser(uid);
      await fetchUsers();
    } catch (e) {}
  }
}

final adminGuestsProvider = StateNotifierProvider<AdminGuestsNotifier, AsyncValue<List<Map<String, dynamic>>>>((ref) {
  return AdminGuestsNotifier(ref.read(adminUsersRepositoryProvider));
});

class AdminGuestsNotifier extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final AdminUsersRepository _repository;

  AdminGuestsNotifier(this._repository) : super(const AsyncValue.loading()) {
    fetchGuests();
  }

  Future<void> fetchGuests() async {
    state = const AsyncValue.loading();
    try {
      final guests = await _repository.getAllGuests();
      state = AsyncValue.data(guests);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteGuest(String guestId) async {
    try {
      await _repository.deleteGuest(guestId);
      await fetchGuests();
    } catch (e) {}
  }
}