import 'package:flutter/foundation.dart';
import '../core/state/view_state.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/local_auth_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/user_repository.dart';
import '../models/user_model.dart';

/// Manages user authentication, persisted session, onboarding flag, and profile updates.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  final UserRepository _userRepository;
  final SettingsRepository _settingsRepository;

  UserModel? _currentUser;
  bool _onboardingSeen = false;
  bool _isSubmitting = false;
  ViewStatus _status = ViewStatus.loading;
  String? _errorMessage;

  AuthProvider({
    required AuthRepository authRepository,
    required UserRepository userRepository,
    required SettingsRepository settingsRepository,
  })  : _authRepository = authRepository,
        _userRepository = userRepository,
        _settingsRepository = settingsRepository {
    _onboardingSeen = _settingsRepository.isOnboardingSeen();
  }

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isGuest => _currentUser == null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get onboardingSeen => _onboardingSeen;
  bool get isSubmitting => _isSubmitting;
  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;

  Future<void> reload() => restoreSession();

  Future<void> restoreSession() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _onboardingSeen = _settingsRepository.isOnboardingSeen();
      _currentUser = await _authRepository.restoreSession();
      _status = _currentUser == null ? ViewStatus.empty : ViewStatus.data;
    } catch (_) {
      _errorMessage = 'تعذر استرجاع جلسة الدخول المحفوظة';
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  Future<void> markOnboardingSeen() async {
    _onboardingSeen = true;
    notifyListeners();
    try {
      await _settingsRepository.setOnboardingSeen(true);
    } catch (_) {
      // Non-blocking preference write.
    }
  }

  Future<bool> login({
    required String phone,
    required String password,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _authRepository.login(
        phone: phone,
        password: password,
      );
      _status = ViewStatus.data;
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'حدث خطأ أثناء تسجيل الدخول، حاول مرة أخرى';
    }

    _isSubmitting = false;
    notifyListeners();
    return false;
  }

  Future<bool> register({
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
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _authRepository.register(
        name: name,
        phone: phone,
        password: password,
        bloodType: bloodType,
        city: city,
        area: area,
        age: age,
        weightKg: weightKg,
        lastDonationDate: lastDonationDate,
        isStaffRequest: isStaffRequest,
        staffTitle: staffTitle,
        staffLicense: staffLicense,
        staffHospital: staffHospital,
        staffDocument: staffDocument,
      );
      _status = ViewStatus.data;
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'تعذر إنشاء الحساب حالياً، يرجى المحاولة لاحقاً';
    }

    _isSubmitting = false;
    notifyListeners();
    return false;
  }

  Future<UserModel?> findAccountByPhone(String phone) async {
    _errorMessage = null;
    try {
      final user = await _authRepository.findUserByPhone(phone);
      if (user == null) {
        _errorMessage = 'رقم الهاتف غير مسجل في منظومة نبض الحياة';
      }
      return user;
    } catch (_) {
      _errorMessage = 'تعذر التحقق من رقم الهاتف حالياً، حاول مرة أخرى';
      return null;
    }
  }

  Future<bool> resetPassword({
    required String phone,
    required String newPassword,
  }) async {
    _errorMessage = null;
    try {
      await _authRepository.resetPassword(
        phone: phone,
        newPassword: newPassword,
      );
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'تعذر تحديث كلمة المرور، حاول مرة أخرى';
    }
    return false;
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
      _currentUser = null;
      _status = ViewStatus.empty;
      _errorMessage = null;
    } catch (_) {
      _errorMessage = 'تعذر تسجيل الخروج، حاول مرة أخرى';
    }
    notifyListeners();
  }

  Future<bool> toggleAvailability(bool isAvailable) async {
    final user = _currentUser;
    if (user == null) return false;
    final updated = user.copyWith(isAvailable: isAvailable);
    return updateProfile(updated);
  }

  Future<bool> updateProfile(UserModel updatedUser) async {
    _errorMessage = null;
    try {
      await _userRepository.updateUser(updatedUser);
      _currentUser = updatedUser;
      _status = ViewStatus.data;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'تعذر حفظ تعديلات البيانات الشخصية';
      notifyListeners();
      return false;
    }
  }
}
