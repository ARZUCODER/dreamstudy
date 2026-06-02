import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../feed/data/models/test_set_model.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/entities/group_member_entity.dart';
import '../../domain/repositories/group_repository.dart';

final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  return GroupRepositoryImpl(FirebaseFirestore.instance, FirebaseDatabase.instance);
});

class GroupRepositoryImpl implements GroupRepository {
  final FirebaseFirestore _firestore;
  final FirebaseDatabase _rtdb;
  static const String _groupsCollection = 'groups';
  static const String _rtdbNode = 'live_duels';

  GroupRepositoryImpl(this._firestore, this._rtdb);

  @override
  Future<String> createGroup(TestSetModel testSet, String hostId, String hostName) async {
    final random = Random();
    final joinCode = (100000 + random.nextInt(900000)).toString();

    final groupDoc = _firestore.collection(_groupsCollection).doc();

    await groupDoc.set({
      'joinCode': joinCode,
      'hostId': hostId,
      'testSet': testSet.toJson(),
      'status': 'waiting',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _rtdb.ref('$_rtdbNode/${groupDoc.id}/members/$hostId').set({
      'name': hostName,
      'avatarUrl': null,
      'score': 0,
      'progress': 0,
      'isFinished': false,
    });

    return joinCode;
  }

  @override
  Future<GroupEntity?> joinGroup(String joinCode, String userId, String userName) async {
    final querySnapshot = await _firestore
        .collection(_groupsCollection)
        .where('joinCode', isEqualTo: joinCode)
        .where('status', isEqualTo: 'waiting')
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      return null;
    }

    final groupDoc = querySnapshot.docs.first;

    await _rtdb.ref('$_rtdbNode/${groupDoc.id}/members/$userId').set({
      'name': userName,
      'avatarUrl': null,
      'score': 0,
      'progress': 0,
      'isFinished': false,
    });

    final data = groupDoc.data();
    return GroupEntity(
      groupId: groupDoc.id,
      joinCode: data['joinCode'],
      hostId: data['hostId'],
      testSet: TestSetModel.fromJson(data['testSet']),
      status: GroupStatus.values.firstWhere((e) => e.name == data['status']),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  @override
  Stream<GroupEntity?> getGroupStream(String groupId) {
    return _firestore.collection(_groupsCollection).doc(groupId).snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data()!;
      return GroupEntity(
        groupId: doc.id,
        joinCode: data['joinCode'],
        hostId: data['hostId'],
        testSet: TestSetModel.fromJson(data['testSet']),
        status: GroupStatus.values.firstWhere((e) => e.name == data['status']),
        createdAt: (data['createdAt'] as Timestamp).toDate(),
      );
    });
  }

  @override
  Stream<List<GroupMemberEntity>> getGroupMembersStream(String groupId) {
    return _rtdb.ref('$_rtdbNode/$groupId/members').onValue.map((event) {
      final snapshot = event.snapshot;
      if (!snapshot.exists || snapshot.value == null) return[];

      final membersMap = snapshot.value as Map<dynamic, dynamic>;
      return membersMap.entries.map((entry) {
        final uid = entry.key as String;
        final data = entry.value as Map<dynamic, dynamic>;
        return GroupMemberEntity(
          uid: uid,
          name: data['name'] ?? 'Noma\'lum',
          avatarUrl: data['avatarUrl'],
          score: data['score'] ?? 0,
          progress: data['progress'] ?? 0,
          isFinished: data['isFinished'] ?? false,
        );
      }).toList();
    });
  }

  @override
  Future<void> startGame(String groupId) async {
    await _firestore.collection(_groupsCollection).doc(groupId).update({'status': 'inProgress'});

    final snapshot = await _rtdb.ref('$_rtdbNode/$groupId/members').get();
    if (snapshot.exists && snapshot.value != null) {
      final membersMap = snapshot.value as Map<dynamic, dynamic>;
      final updates = <String, dynamic>{};

      for (final uid in membersMap.keys) {
        updates['$uid/score'] = 0;
        updates['$uid/progress'] = 0;
        updates['$uid/isFinished'] = false;
      }

      await _rtdb.ref('$_rtdbNode/$groupId/members').update(updates);
    }
  }

  @override
  Future<void> updateUserProgress(String groupId, String userId, {required int newScore, required int newProgress}) async {
    await _rtdb.ref('$_rtdbNode/$groupId/members/$userId').update({
      'score': newScore,
      'progress': newProgress,
    });
  }

  @override
  Future<void> finishTestForUser(String groupId, String userId) async {
    await _rtdb.ref('$_rtdbNode/$groupId/members/$userId').update({
      'isFinished': true,
    });
  }

  @override
  Future<String?> findGroupIdByCode(String joinCode) async {
    final query = await _firestore
        .collection(_groupsCollection)
        .where('joinCode', isEqualTo: joinCode)
        .limit(1)
        .get();
    if (query.docs.isNotEmpty) {
      return query.docs.first.id;
    }
    return null;
  }
}