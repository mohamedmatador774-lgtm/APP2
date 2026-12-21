import 'dart:convert';
import '../../models/blood_request_model.dart';
import '../../models/donation_model.dart';
import '../local/hive_service.dart';
import 'blood_request_repository.dart';

/// Hive-backed implementation of [BloodRequestRepository].
/// Automatically derives `unitsCollected` from confirmed/completed donations.
class HiveBloodRequestRepository implements BloodRequestRepository {
  final HiveService _hive;

  HiveBloodRequestRepository(this._hive);

  Map<String, int> _collectedCountsByRequest() {
    final counts = <String, int>{};
    for (final raw in _hive.donationsBox.values) {
      final donation =
          DonationModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);
      if (donation.countsTowardRequest && donation.requestId.isNotEmpty) {
        counts[donation.requestId] = (counts[donation.requestId] ?? 0) + 1;
      }
    }
    return counts;
  }

  BloodRequestModel _decodeWithCounts(
    String raw,
    Map<String, int> collectedCounts,
  ) {
    final model =
        BloodRequestModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    return model.copyWith(unitsCollected: collectedCounts[model.id] ?? 0);
  }

  @override
  Future<List<BloodRequestModel>> getAllRequests() async {
    final counts = _collectedCountsByRequest();
    final list = _hive.bloodRequestsBox.values
        .map((raw) => _decodeWithCounts(raw, counts))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<BloodRequestModel>> getActiveRequests() async {
    final all = await getAllRequests();
    return all.where((r) => r.status == 'active').toList();
  }

  @override
  Future<List<BloodRequestModel>> getPendingRequests() async {
    final all = await getAllRequests();
    return all.where((r) => r.status == 'pending').toList();
  }

  @override
  Future<BloodRequestModel?> getRequestById(String id) async {
    final raw = _hive.bloodRequestsBox.get(id);
    if (raw == null) return null;
    final counts = _collectedCountsByRequest();
    return _decodeWithCounts(raw, counts);
  }

  @override
  Future<void> createRequest(BloodRequestModel request) async {
    await _hive.bloodRequestsBox.put(request.id, jsonEncode(request.toMap()));
  }

  @override
  Future<void> updateRequest(BloodRequestModel request) async {
    await _hive.bloodRequestsBox.put(request.id, jsonEncode(request.toMap()));
  }

  @override
  Future<void> deleteRequest(String id) async {
    await _hive.bloodRequestsBox.delete(id);
  }
}
