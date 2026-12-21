import '../../models/blood_request_model.dart';

/// Contract for managing blood requests lifecycle.
abstract class BloodRequestRepository {
  Future<List<BloodRequestModel>> getAllRequests();
  Future<List<BloodRequestModel>> getActiveRequests();
  Future<List<BloodRequestModel>> getPendingRequests();
  Future<BloodRequestModel?> getRequestById(String id);
  Future<void> createRequest(BloodRequestModel request);
  Future<void> updateRequest(BloodRequestModel request);
  Future<void> deleteRequest(String id);
}
