import '../../models/hospital_model.dart';

/// Contract for reading and updating hospitals and blood bank inventory.
abstract class HospitalRepository {
  Future<List<HospitalModel>> getAllHospitals();
  Future<HospitalModel?> getHospitalById(String id);
  Future<void> saveHospital(HospitalModel hospital);
  Future<void> updateHospitalStock(
    String hospitalId,
    Map<String, int> stock, {
    String? stockStatus,
    int? stockPercent,
  });
}
