import '../../models/donation_model.dart';

/// Contract for tracking donor responses and completed donations.
abstract class DonationRepository {
  Future<List<DonationModel>> getAllDonations();
  Future<DonationModel?> getDonationById(String id);
  Future<List<DonationModel>> getDonationsByDonor(String donorId);
  Future<List<DonationModel>> getDonationsByRequest(String requestId);
  Future<bool> hasActiveDonationForRequest(String donorId, String requestId);
  Future<void> createDonation(DonationModel donation);
  Future<void> updateDonation(DonationModel donation);
}
