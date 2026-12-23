import '../../models/hospital_model.dart';
import '../repositories/hospital_repository.dart';
import 'supabase_rest_client.dart';

/// Supabase REST-backed [HospitalRepository] querying `public.hospitals`.
class SupabaseHospitalRepository implements HospitalRepository {
  static const String _table = 'hospitals';
  final SupabaseRestClient _client;

  SupabaseHospitalRepository(this._client);

  @override
  Future<List<HospitalModel>> getAllHospitals() async {
    final rows = await _client.getList(
      _table,
      query: {'select': '*', 'order': 'distanceKm.asc'},
    );
    return rows.map(HospitalModel.fromMap).toList();
  }

  @override
  Future<HospitalModel?> getHospitalById(String id) async {
    final rows = await _client.getList(
      _table,
      query: {'select': '*', 'id': 'eq.$id', 'limit': '1'},
    );
    if (rows.isEmpty) return null;
    return HospitalModel.fromMap(rows.first);
  }

  @override
  Future<void> saveHospital(HospitalModel hospital) async {
    await _client.insert(_table, hospital.toMap(), upsert: true);
  }

  @override
  Future<void> updateHospitalStock(
    String hospitalId,
    Map<String, int> stock, {
    String? stockStatus,
    int? stockPercent,
  }) async {
    final body = <String, dynamic>{
      'stock': stock,
      if (stockStatus != null) 'stockStatus': stockStatus,
      if (stockPercent != null) 'stockPercent': stockPercent,
    };
    await _client.patch(
      _table,
      match: {'id': 'eq.$hospitalId'},
      body: body,
    );
  }
}
