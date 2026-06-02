import '../../../feed/data/models/test_set_model.dart';
import '../entities/group_entity.dart';
import '../entities/group_member_entity.dart';

abstract class GroupRepository {
  Future<String> createGroup(TestSetModel testSet, String hostId, String hostName);

  Future<GroupEntity?> joinGroup(String joinCode, String userId, String userName);

  Stream<GroupEntity?> getGroupStream(String groupId);

  Stream<List<GroupMemberEntity>> getGroupMembersStream(String groupId);

  Future<void> startGame(String groupId);

  Future<void> updateUserProgress(String groupId, String userId, {required int newScore, required int newProgress});

  Future<void> finishTestForUser(String groupId, String userId);

  Future<String?> findGroupIdByCode(String joinCode);
}