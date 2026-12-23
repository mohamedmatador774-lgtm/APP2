import '../../models/user_model.dart';

/// Contract for authentication and persisted session operations.
abstract class AuthRepository {
  Future<UserModel?> restoreSession();

  Future<UserModel> login({
    required String phone,
    required String password,
  });

  Future<UserModel> register({
    required String name,
    required String phone,
    required String password,
    required String bloodType,
    required String city,
    required String area,
    required int age,
    required double weightKg,
    DateTime? lastDonationDate,
    bool isStaffRequest = false,
    String staffTitle = '',
    String staffLicense = '',
    String staffHospital = '',
    String staffDocument = '',
  });

  Future<UserModel?> findUserByPhone(String phone);

  Future<void> resetPassword({
    required String phone,
    required String newPassword,
  });

  Future<void> logout();
}
