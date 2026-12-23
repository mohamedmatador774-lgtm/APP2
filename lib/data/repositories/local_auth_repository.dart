import '../../core/security/password_hasher.dart';
import '../../models/user_model.dart';
import 'auth_repository.dart';
import 'settings_repository.dart';
import 'user_repository.dart';

/// User-facing authentication error with friendly Arabic messages.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Local implementation of [AuthRepository] using [UserRepository],
/// [SettingsRepository], and [PasswordHasher].
class LocalAuthRepository implements AuthRepository {
  final UserRepository _users;
  final SettingsRepository _settings;

  LocalAuthRepository(this._users, this._settings);

  @override
  Future<UserModel?> restoreSession() async {
    final currentUserId = _settings.getCurrentUserId();
    if (currentUserId == null) return null;
    final user = await _users.getUserById(currentUserId);
    if (user == null) {
      await _settings.setCurrentUserId(null);
      return null;
    }
    return user;
  }

  @override
  Future<UserModel> login({
    required String phone,
    required String password,
  }) async {
    final trimmedPhone = phone.trim();
    final user = await _users.getUserByPhone(trimmedPhone);
    if (user == null) {
      throw const AuthException('رقم الهاتف أو كلمة المرور غير صحيحة');
    }

    final valid = PasswordHasher.verify(
      password,
      user.passwordSalt,
      user.passwordHash,
    );
    if (!valid) {
      throw const AuthException('رقم الهاتف أو كلمة المرور غير صحيحة');
    }

    await _settings.setCurrentUserId(user.id);
    return user;
  }

  @override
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
  }) async {
    final trimmedPhone = phone.trim();
    final existing = await _users.getUserByPhone(trimmedPhone);
    if (existing != null) {
      throw const AuthException(
        'رقم الهاتف مسجل بالفعل، يمكنك تسجيل الدخول مباشرة',
      );
    }

    if (password.length < 6) {
      throw const AuthException(
        'كلمة المرور يجب أن تكون 6 أحرف على الأقل',
      );
    }

    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hash(password, salt);
    final now = DateTime.now();

    final newUser = UserModel(
      id: 'user_${now.microsecondsSinceEpoch}',
      name: name.trim(),
      phone: trimmedPhone,
      passwordHash: hash,
      passwordSalt: salt,
      role: 'donor',
      bloodType: bloodType,
      city: city,
      area: area.isEmpty ? city : area,
      age: age,
      weightKg: weightKg,
      lastDonationDate: lastDonationDate,
      isAvailable: true,
      isVerified: false,
      staffApprovalStatus: isStaffRequest ? 'pending' : 'none',
      staffTitle: isStaffRequest ? staffTitle.trim() : '',
      staffLicense: isStaffRequest ? staffLicense.trim() : '',
      staffHospital: isStaffRequest ? staffHospital.trim() : '',
      staffNotes: isStaffRequest
          ? 'طلب اعتماد كادر طبي مرفق بصورة كارنيه النقابة/التكليف'
          : '',
      staffDocument: isStaffRequest ? staffDocument : '',
      createdAt: now,
    );

    await _users.createUser(newUser);
    await _settings.setCurrentUserId(newUser.id);
    return newUser;
  }

  @override
  Future<UserModel?> findUserByPhone(String phone) async {
    return _users.getUserByPhone(phone.trim());
  }

  @override
  Future<void> resetPassword({
    required String phone,
    required String newPassword,
  }) async {
    final trimmedPhone = phone.trim();
    final user = await _users.getUserByPhone(trimmedPhone);
    if (user == null) {
      throw const AuthException('رقم الهاتف غير مسجل في النظام');
    }
    if (newPassword.length < 6) {
      throw const AuthException(
        'كلمة المرور يجب أن تكون 6 أحرف على الأقل',
      );
    }

    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hash(newPassword, salt);
    await _users.updateUser(
      user.copyWith(
        passwordSalt: salt,
        passwordHash: hash,
      ),
    );
  }

  @override
  Future<void> logout() async {
    await _settings.setCurrentUserId(null);
  }
}
