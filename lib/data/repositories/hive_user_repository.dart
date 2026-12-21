import 'dart:convert';
import '../../models/user_model.dart';
import '../local/hive_service.dart';
import 'user_repository.dart';

/// Hive-backed implementation of [UserRepository] storing JSON strings in `users`.
class HiveUserRepository implements UserRepository {
  final HiveService _hive;

  HiveUserRepository(this._hive);

  UserModel _decode(String raw) =>
      UserModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);

  String _encode(UserModel user) => jsonEncode(user.toMap());

  @override
  Future<List<UserModel>> getAllUsers() async {
    final list = _hive.usersBox.values.map(_decode).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<UserModel?> getUserById(String id) async {
    final raw = _hive.usersBox.get(id);
    if (raw == null) return null;
    return _decode(raw);
  }

  @override
  Future<UserModel?> getUserByPhone(String phone) async {
    final normalized = phone.trim();
    for (final raw in _hive.usersBox.values) {
      final user = _decode(raw);
      if (user.phone.trim() == normalized) {
        return user;
      }
    }
    return null;
  }

  @override
  Future<List<UserModel>> getAvailableDonors({
    String? bloodType,
    String? city,
    String? area,
  }) async {
    final users = await getAllUsers();
    final filtered = users.where((u) {
      if (u.role != 'donor' || !u.isAvailable) return false;
      if (bloodType != null &&
          bloodType.isNotEmpty &&
          bloodType != 'الكل' &&
          u.bloodType != bloodType) {
        return false;
      }
      if (city != null &&
          city.isNotEmpty &&
          city != 'كل المدن' &&
          city != 'أسوان' &&
          u.city != city) {
        return false;
      }
      if (area != null &&
          area.isNotEmpty &&
          area != 'كل المناطق' &&
          u.area != area &&
          u.city != area) {
        return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return filtered;
  }

  @override
  Future<List<UserModel>> getPendingStaffRequests() async {
    final users = await getAllUsers();
    return users.where((u) => u.staffApprovalStatus == 'pending').toList();
  }

  @override
  Future<void> createUser(UserModel user) async {
    await _hive.usersBox.put(user.id, _encode(user));
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await _hive.usersBox.put(user.id, _encode(user));
  }

  @override
  Future<void> deleteUser(String id) async {
    await _hive.usersBox.delete(id);
  }
}
