import 'package:flutter/foundation.dart';
import '../core/state/view_state.dart';
import '../data/repositories/donation_repository.dart';
import '../models/blood_request_model.dart';
import '../models/donation_model.dart';

/// Manages donor responses (QR passes), cancellations, and donation history.
class DonationsProvider extends ChangeNotifier {
  final DonationRepository _repository;

  List<DonationModel> _allDonations = const [];
  ViewStatus _status = ViewStatus.loading;
  String? _errorMessage;

  DonationsProvider(this._repository);

  List<DonationModel> get allDonations => List.unmodifiable(_allDonations);
  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ViewStatus.loading;
  bool get hasError => _status == ViewStatus.error;
  bool get isEmpty => _status == ViewStatus.empty;

  Future<void> reload() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _allDonations = await _repository.getAllDonations();
      _status = _allDonations.isEmpty ? ViewStatus.empty : ViewStatus.data;
    } catch (_) {
      _errorMessage = 'تعذر تحميل سجل التبرعات';
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  List<DonationModel> donationsForDonor(String donorId) {
    return _allDonations
        .where((d) => d.donorId == donorId && d.status != 'cancelled')
        .toList(growable: false);
  }

  DonationModel? getById(String id) {
    for (final donation in _allDonations) {
      if (donation.id == id) return donation;
    }
    return null;
  }

  bool hasDonorResponded(String donorId, String requestId) {
    return _allDonations.any(
      (d) =>
          d.donorId == donorId &&
          d.requestId == requestId &&
          d.status != 'cancelled',
    );
  }

  int confirmedCountForRequest(String requestId) {
    return _allDonations
        .where((d) => d.requestId == requestId && d.countsTowardRequest)
        .length;
  }

  int get totalCompletedOrConfirmed =>
      _allDonations.where((d) => d.countsTowardRequest).length;

  Future<DonationModel?> respondToRequest({
    required BloodRequestModel request,
    required String donorId,
  }) async {
    _errorMessage = null;
    try {
      final alreadyResponded = await _repository.hasActiveDonationForRequest(
        donorId,
        request.id,
      );
      if (alreadyResponded) {
        _errorMessage = 'لقد قمت بالاستجابة لهذا الطلب مسبقاً';
        notifyListeners();
        return null;
      }

      final now = DateTime.now();
      final codeSuffix = (1000 + (now.millisecondsSinceEpoch % 9000)).toString();
      final donation = DonationModel(
        id: 'don_${now.microsecondsSinceEpoch}',
        requestId: request.id,
        donorId: donorId,
        status: 'confirmed',
        verificationCode: 'ASW-DONOR-$codeSuffix',
        hospitalName: request.hospitalName,
        department: request.department,
        donationType: 'دم كامل (450 مل)',
        createdAt: now,
      );

      await _repository.createDonation(donation);
      _allDonations = await _repository.getAllDonations();
      _status = _allDonations.isEmpty ? ViewStatus.empty : ViewStatus.data;
      notifyListeners();
      return donation;
    } catch (_) {
      _errorMessage = 'تعذر تسجيل استجابتك حالياً، حاول مرة أخرى';
      notifyListeners();
      return null;
    }
  }

  Future<bool> cancelDonation(String donationId) async {
    _errorMessage = null;
    try {
      final existing = await _repository.getDonationById(donationId);
      if (existing == null) return false;
      await _repository.updateDonation(existing.copyWith(status: 'cancelled'));
      _allDonations = await _repository.getAllDonations();
      _status = _allDonations.isEmpty ? ViewStatus.empty : ViewStatus.data;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'تعذر إلغاء الاستجابة حالياً';
      notifyListeners();
      return false;
    }
  }
}
