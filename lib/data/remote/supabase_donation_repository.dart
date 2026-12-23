import '../../models/donation_model.dart';
import '../repositories/donation_repository.dart';
import 'supabase_rest_client.dart';

/// Supabase REST-backed [DonationRepository] querying `public.donations`.
class SupabaseDonationRepository implements DonationRepository {
  static const String _table = 'donations';
  final SupabaseRestClient _client;

  SupabaseDonationRepository(this._client);

  @override
  Future<List<DonationModel>> getAllDonations() async {
    final rows = await _client.getList(
      _table,
      query: {'select': '*', 'order': 'createdAt.desc'},
    );
    return rows.map(DonationModel.fromMap).toList();
  }

  @override
  Future<DonationModel?> getDonationById(String id) async {
    final rows = await _client.getList(
      _table,
      query: {'select': '*', 'id': 'eq.$id', 'limit': '1'},
    );
    if (rows.isEmpty) return null;
    return DonationModel.fromMap(rows.first);
  }

  @override
  Future<List<DonationModel>> getDonationsByDonor(String donorId) async {
    final rows = await _client.getList(
      _table,
      query: {
        'select': '*',
        'donorId': 'eq.$donorId',
        'order': 'createdAt.desc',
      },
    );
    return rows.map(DonationModel.fromMap).toList();
  }

  @override
  Future<List<DonationModel>> getDonationsByRequest(String requestId) async {
    final rows = await _client.getList(
      _table,
      query: {
        'select': '*',
        'requestId': 'eq.$requestId',
        'order': 'createdAt.desc',
      },
    );
    return rows.map(DonationModel.fromMap).toList();
  }

  @override
  Future<bool> hasActiveDonationForRequest(
    String donorId,
    String requestId,
  ) async {
    final rows = await _client.getList(
      _table,
      query: {
        'select': 'id,status',
        'donorId': 'eq.$donorId',
        'requestId': 'eq.$requestId',
      },
    );
    return rows.any((row) => row['status'] != 'cancelled');
  }

  @override
  Future<void> createDonation(DonationModel donation) async {
    await _client.insert(_table, donation.toMap());
  }

  @override
  Future<void> updateDonation(DonationModel donation) async {
    final payload = Map<String, dynamic>.from(donation.toMap())..remove('id');
    await _client.patch(
      _table,
      match: {'id': 'eq.${donation.id}'},
      body: payload,
    );
  }
}
