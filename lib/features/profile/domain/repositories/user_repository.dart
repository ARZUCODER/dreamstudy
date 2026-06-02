import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';

abstract class UserRepository {
  Future<void> createUser(UserModel user);
  Future<UserEntity?> getUser(String uid);
  Stream<UserEntity?> getUserStream(String uid);
  Future<void> updateUser(String uid, Map<String, dynamic> data);

  // YANGI: Akkaunt ma'lumotlarini o'chirish uchun
  Future<void> deleteUser(String uid);
}