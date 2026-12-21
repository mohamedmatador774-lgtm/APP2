import '../../models/user_model.dart';

/// Contract for CRUD and query operations on users and donors.
abstract class UserRepository {
  Future<List<UserModel>> getAllUsers();
  Future<UserModel?> getUserById(String id);
  Future<UserModel?> getUserByPhone(String phone);
  Future<List<UserModel>> getAvailableDonors({
    String? bloodType,
    String? city,
    String? area,
  });
  Future<List<UserModel>> getPendingStaffRequests();
  Future<void> createUser(UserModel user);
  Future<void> updateUser(UserModel user);
  Future<void> deleteUser(String id);
}
