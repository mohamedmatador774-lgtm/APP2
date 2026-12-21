import 'dart:convert';
import '../../models/donation_model.dart';
import '../local/hive_service.dart';
import 'donation_repository.dart';

/// Hive-backed implementation of [DonationRepository] storing JSON strings in `donations`.
class HiveDonationRepository implements DonationRepository {
  final HiveService _hive;

  HiveDonationRepository(this._hive);

  DonationModel _decode(String raw) =>
      DonationModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);

  String _encode(DonationModel donation) => jsonEncode(donation.toMap());

  @override
  Future<List<DonationModel>> getAllDonations() async {
    final list = _hive.donationsBox.values.map(_decode).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<DonationModel?> getDonationById(String id) async {
    final raw = _hive.donationsBox.get(id);
    if (raw == null) return null;
    return _decode(raw);
  }

  @override
  Future<List<DonationModel>> getDonationsByDonor(String donorId) async {
    final all = await getAllDonations();
    return all.where((d) => d.donorId == donorId).toList();
  }

  @override
  Future<List<DonationModel>> getDonationsByRequest(String requestId) async {
    final all = await getAllDonations();
    return all.where((d) => d.requestId == requestId).toList();
  }

  @override
  Future<bool> hasActiveDonationForRequest(
    String donorId,
    String requestId,
  ) async {
    final all = await getAllDonations();
    return all.any(
      (d) =>
          d.donorId == donorId &&
          d.requestId == requestId &&
          d.status != 'cancelled',
    );
  }

  @override
  Future<void> createDonation(DonationModel donation) async {
    await _hive.donationsBox.put(donation.id, _encode(donation));
  }

  @override
  Future<void> updateDonation(DonationModel donation) async {
    await _hive.donationsBox.put(donation.id, _encode(donation));
  }
}
