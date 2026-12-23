import '../../models/blood_request_model.dart';
import '../../models/donation_model.dart';
import '../repositories/blood_request_repository.dart';
import 'supabase_rest_client.dart';

/// Supabase REST-backed [BloodRequestRepository] querying `public.blood_requests`
/// and computing `unitsCollected` from `public.donations`.
class SupabaseBloodRequestRepository implements BloodRequestRepository {
  static const String _requestsTable = 'blood_requests';
  static const String _donationsTable = 'donations';
  final SupabaseRestClient _client;

  SupabaseBloodRequestRepository(this._client);

  Future<Map<String, int>> _collectedCountsByRequest() async {
    final rows = await _client.getList(
      _donationsTable,
      query: {'select': 'requestId,status'},
    );
    final counts = <String, int>{};
    for (final row in rows) {
      final donation = DonationModel.fromMap(row);
      if (donation.countsTowardRequest && donation.requestId.isNotEmpty) {
        counts[donation.requestId] = (counts[donation.requestId] ?? 0) + 1;
      }
    }
    return counts;
  }

  @override
  Future<List<BloodRequestModel>> getAllRequests() async {
    final results = await Future.wait([
      _client.getList(
        _requestsTable,
        query: {'select': '*', 'order': 'createdAt.desc'},
      ),
      _collectedCountsByRequest(),
    ]);

    final rows = results[0] as List<Map<String, dynamic>>;
    final counts = results[1] as Map<String, int>;

    return rows.map((row) {
      final model = BloodRequestModel.fromMap(row);
      return model.copyWith(unitsCollected: counts[model.id] ?? 0);
    }).toList();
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
    final rows = await _client.getList(
      _requestsTable,
      query: {'select': '*', 'id': 'eq.$id', 'limit': '1'},
    );
    if (rows.isEmpty) return null;
    final counts = await _collectedCountsByRequest();
    final model = BloodRequestModel.fromMap(rows.first);
    return model.copyWith(unitsCollected: counts[model.id] ?? 0);
  }

  @override
  Future<void> createRequest(BloodRequestModel request) async {
    await _client.insert(_requestsTable, request.toMap());
  }

  @override
  Future<void> updateRequest(BloodRequestModel request) async {
    final payload = Map<String, dynamic>.from(request.toMap())..remove('id');
    await _client.patch(
      _requestsTable,
      match: {'id': 'eq.${request.id}'},
      body: payload,
    );
  }

  @override
  Future<void> deleteRequest(String id) async {
    await _client.delete(_requestsTable, match: {'id': 'eq.$id'});
  }
}
