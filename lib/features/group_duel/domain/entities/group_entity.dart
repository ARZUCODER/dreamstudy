import '../../../feed/domain/entities/test_set_entity.dart';

enum GroupStatus { waiting, inProgress, finished }

class GroupEntity {
  final String groupId;
  final String joinCode;
  final String hostId;
  final TestSetEntity testSet;
  final GroupStatus status;
  final DateTime createdAt;

  GroupEntity({
    required this.groupId,
    required this.joinCode,
    required this.hostId,
    required this.testSet,
    required this.status,
    required this.createdAt,
  });
}