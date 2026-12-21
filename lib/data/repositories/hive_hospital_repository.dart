import 'dart:convert';
import '../../models/hospital_model.dart';
import '../local/hive_service.dart';
import 'hospital_repository.dart';

/// Hive-backed implementation of [HospitalRepository] storing JSON strings in `hospitals`.
class HiveHospitalRepository implements HospitalRepository {
  final HiveService _hive;

  HiveHospitalRepository(this._hive);

  HospitalModel _decode(String raw) =>
      HospitalModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);

  String _encode(HospitalModel hospital) => jsonEncode(hospital.toMap());

  @override
  Future<List<HospitalModel>> getAllHospitals() async {
    final list = _hive.hospitalsBox.values.map(_decode).toList();
    list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return list;
  }

  @override
  Future<HospitalModel?> getHospitalById(String id) async {
    final raw = _hive.hospitalsBox.get(id);
    if (raw == null) return null;
    return _decode(raw);
  }

  @override
  Future<void> saveHospital(HospitalModel hospital) async {
    await _hive.hospitalsBox.put(hospital.id, _encode(hospital));
  }

  @override
  Future<void> updateHospitalStock(
    String hospitalId,
    Map<String, int> stock, {
    String? stockStatus,
    int? stockPercent,
  }) async {
    final existing = await getHospitalById(hospitalId);
    if (existing == null) return;
    final updated = existing.copyWith(
      stock: stock,
      stockStatus: stockStatus ?? existing.stockStatus,
      stockPercent: stockPercent ?? existing.stockPercent,
    );
    await saveHospital(updated);
  }
}
