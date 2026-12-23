import '../../models/user_model.dart';
import '../repositories/user_repository.dart';
import 'supabase_rest_client.dart';

/// Supabase REST-backed [UserRepository] querying `public.users`.
class SupabaseUserRepository implements UserRepository {
  static const String _table = 'users';
  final SupabaseRestClient _client;

  SupabaseUserRepository(this._client);

  @override
  Future<List<UserModel>> getAllUsers() async {
    final rows = await _client.getList(
      _table,
      query: {'select': '*', 'order': 'createdAt.desc'},
    );
    return rows.map(UserModel.fromMap).toList();
  }

  @override
  Future<UserModel?> getUserById(String id) async {
    final rows = await _client.getList(
      _table,
      query: {'select': '*', 'id': 'eq.$id', 'limit': '1'},
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  @override
  Future<UserModel?> getUserByPhone(String phone) async {
    final rows = await _client.getList(
      _table,
      query: {'select': '*', 'phone': 'eq.${phone.trim()}', 'limit': '1'},
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  @override
  Future<List<UserModel>> getAvailableDonors({
    String? bloodType,
    String? city,
    String? area,
  }) async {
    final query = <String, String>{
      'select': '*',
      'role': 'eq.donor',
      'isAvailable': 'eq.true',
      'order': 'distanceKm.asc',
    };
    if (bloodType != null && bloodType.isNotEmpty && bloodType != 'الكل') {
      query['bloodType'] = 'eq.$bloodType';
    }
    if (city != null &&
        city.isNotEmpty &&
        city != 'كل المدن' &&
        city != 'أسوان') {
      query['city'] = 'eq.$city';
    }

    final rows = await _client.getList(_table, query: query);
    var donors = rows.map(UserModel.fromMap).toList();

    if (area != null && area.isNotEmpty && area != 'كل المناطق') {
      donors = donors
          .where((u) => u.area == area || u.city == area)
          .toList();
    }
    return donors;
  }

  @override
  Future<List<UserModel>> getPendingStaffRequests() async {
    final rows = await _client.getList(
      _table,
      query: {
        'select': '*',
        'staffApprovalStatus': 'eq.pending',
        'order': 'createdAt.desc',
      },
    );
    return rows.map(UserModel.fromMap).toList();
  }

  @override
  Future<void> createUser(UserModel user) async {
    await _client.insert(_table, user.toMap());
  }

  @override
  Future<void> updateUser(UserModel user) async {
    final payload = Map<String, dynamic>.from(user.toMap())..remove('id');
    await _client.patch(
      _table,
      match: {'id': 'eq.${user.id}'},
      body: payload,
    );
  }

  @override
  Future<void> deleteUser(String id) async {
    await _client.delete(_table, match: {'id': 'eq.$id'});
  }
}
