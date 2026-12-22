import 'package:flutter/foundation.dart';
import '../core/state/view_state.dart';
import '../data/repositories/blood_request_repository.dart';
import '../data/repositories/donation_repository.dart';
import '../data/repositories/notification_repository.dart';
import '../data/repositories/user_repository.dart';
import '../models/blood_request_model.dart';
import '../models/donation_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';

/// Result returned when hospital staff or admin verifies a donor's QR code.
class DonationVerificationResult {
  final bool success;
  final String message;
  final String donorName;
  final String bloodType;
  final String hospitalName;
  final int unitsCollected;
  final int unitsRequired;
  final int remainingUnits;
  final bool requestClosed;

  const DonationVerificationResult({
    required this.success,
    required this.message,
    this.donorName = '',
    this.bloodType = '',
    this.hospitalName = '',
    this.unitsCollected = 0,
    this.unitsRequired = 0,
    this.remainingUnits = 0,
    this.requestClosed = false,
  });
}

/// Manages donor QR reservations, hospital QR verification, and donation history.
class DonationsProvider extends ChangeNotifier {
  final DonationRepository _repository;
  final BloodRequestRepository? _requestRepository;
  final NotificationRepository? _notificationRepository;
  final UserRepository? _userRepository;

  List<DonationModel> _allDonations = const [];
  ViewStatus _status = ViewStatus.loading;
  String? _errorMessage;

  DonationsProvider(
    this._repository, {
    BloodRequestRepository? requestRepository,
    NotificationRepository? notificationRepository,
    UserRepository? userRepository,
  })  : _requestRepository = requestRepository,
        _notificationRepository = notificationRepository,
        _userRepository = userRepository;

  List<DonationModel> get allDonations => List.unmodifiable(_allDonations);
  List<DonationModel> get pendingReservations =>
      _allDonations.where((d) => d.isPending).toList(growable: false);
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

  /// Actual completed/confirmed donations for a donor (excludes un-scanned QR passes).
  List<DonationModel> completedDonationsForDonor(String donorId) {
    return _allDonations
        .where((d) => d.donorId == donorId && d.countsTowardRequest)
        .toList(growable: false);
  }

  /// Active QR reservations waiting to be scanned at the hospital.
  List<DonationModel> activeReservationsForDonor(String donorId) {
    return _allDonations
        .where((d) => d.donorId == donorId && d.isPending)
        .toList(growable: false);
  }

  /// All non-cancelled donations/reservations for a donor.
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

  DonationModel? findDonationForRequest(String donorId, String requestId) {
    for (final d in _allDonations) {
      if (d.donorId == donorId &&
          d.requestId == requestId &&
          d.status != 'cancelled') {
        return d;
      }
    }
    return null;
  }

  bool hasDonorResponded(String donorId, String requestId) {
    return findDonationForRequest(donorId, requestId) != null;
  }

  int confirmedCountForRequest(String requestId) {
    return _allDonations
        .where((d) => d.requestId == requestId && d.countsTowardRequest)
        .length;
  }

  int pendingReservationsForRequest(String requestId) {
    return _allDonations
        .where((d) => d.requestId == requestId && d.isPending)
        .length;
  }

  int get totalCompletedOrConfirmed =>
      _allDonations.where((d) => d.countsTowardRequest).length;

  /// Creates a `pending` QR reservation when a donor accepts a blood request.
  /// Does NOT count toward collected bags until scanned & confirmed at the hospital.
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
        status: 'pending',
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

  /// Verifies and completes a donor's QR pass at the hospital.
  /// Updates `status -> completed`, donor `lastDonationDate`, request closure if full,
  /// and sends real-time progress notifications to both requester and donor.
  Future<DonationVerificationResult> verifyDonationByCode({
    required String rawCode,
    required UserModel verifier,
  }) async {
    if (!verifier.isAdmin && !verifier.isVerifiedStaff) {
      return const DonationVerificationResult(
        success: false,
        message: 'هذه العملية متاحة فقط للأطباء الموثقين وإدارة النظام',
      );
    }

    final normalized = rawCode.trim().toUpperCase();
    if (normalized.isEmpty) {
      return const DonationVerificationResult(
        success: false,
        message: 'يرجى مسح رمز QR أو إدخال كود التحقق',
      );
    }

    try {
      final latest = await _repository.getAllDonations();
      _allDonations = latest;

      DonationModel? target;
      for (final d in latest) {
        if (d.verificationCode.trim().toUpperCase() == normalized ||
            d.id.trim().toUpperCase() == normalized) {
          target = d;
          break;
        }
      }

      if (target == null) {
        return DonationVerificationResult(
          success: false,
          message: 'كود التحقق ($normalized) غير مسجل في النظام',
        );
      }
      if (target.isCancelled) {
        return const DonationVerificationResult(
          success: false,
          message: 'تم إلغاء تصريح التبرع هذا مسبقاً من قِبل المتبرع',
        );
      }
      if (target.countsTowardRequest) {
        return const DonationVerificationResult(
          success: false,
          message: 'تم مسح واعتماد هذا التصريح مسبقاً بالفعل',
        );
      }

      final completedDonation = target.copyWith(status: 'completed');
      await _repository.updateDonation(completedDonation);

      _allDonations = await _repository.getAllDonations();
      _status = _allDonations.isEmpty ? ViewStatus.empty : ViewStatus.data;

      final donor = target.donorId.isNotEmpty
          ? await _userRepository?.getUserById(target.donorId)
          : null;
      final now = DateTime.now();
      if (donor != null) {
        await _userRepository?.updateUser(
          donor.copyWith(lastDonationDate: now),
        );
      }

      BloodRequestModel? request;
      if (target.requestId.isNotEmpty) {
        request = await _requestRepository?.getRequestById(target.requestId);
      }

      int collected = 0;
      int requiredUnits = 0;
      int remaining = 0;
      bool closed = false;
      final hospitalName =
          request?.hospitalName ??
          (target.hospitalName.isNotEmpty ? target.hospitalName : 'بنك الدم بأسوان');
      final bloodType = request?.bloodType ?? donor?.bloodType ?? '';
      final donorDisplayName = donor?.name ?? 'أحد المتبرعين';

      if (request != null) {
        collected = confirmedCountForRequest(request.id);
        requiredUnits = request.unitsRequired;
        remaining = (requiredUnits - collected).clamp(0, requiredUnits);
        if (collected >= requiredUnits && request.status == 'active') {
          await _requestRepository?.updateRequest(
            request.copyWith(status: 'closed'),
          );
          closed = true;
        }

        // Notify requester / hospital contact with exact remaining bags
        if (request.createdBy.isNotEmpty) {
          final reqBody = remaining > 0
              ? 'تم تأكيد تبرع $donorDisplayName بكيس دم ($bloodType) في $hospitalName عبر مسح الـ QR. تم جمع $collected من أصل $requiredUnits أكياس — متبقي $remaining ${remaining == 1 ? 'كيس' : 'أكياس'}.'
              : 'تم تأكيد تبرع $donorDisplayName بالكيس الأخير ($bloodType) في $hospitalName عبر مسح الـ QR، واكتمل العدد المطلوب ($collected/$requiredUnits) وتم إغلاق البلاغ.';
          await _notificationRepository?.createNotification(
            NotificationModel(
              id: 'notif_v_req_${now.microsecondsSinceEpoch}',
              userId: request.createdBy,
              type: 'thanks',
              title: remaining > 0
                  ? 'تأكيد تبرع فعلي ($collected/$requiredUnits) في $hospitalName'
                  : 'اكتمل احتياج البلاغ ($bloodType) في $hospitalName!',
              body: reqBody,
              isRead: false,
              relatedRequestId: request.id,
              hospitalName: hospitalName,
              createdAt: now,
            ),
          );
        }
      }

      // Notify donor of verified hospital donation
      if (target.donorId.isNotEmpty) {
        await _notificationRepository?.createNotification(
          NotificationModel(
            id: 'notif_v_don_${now.microsecondsSinceEpoch}',
            userId: target.donorId,
            type: 'thanks',
            title: 'شكراً لإنقاذ حياة! تم اعتماد تبرعك بالمستشفى',
            body:
                'تم مسح رمز الـ QR الخاص بك في $hospitalName واعتماد كيس الدم بواسطة ${verifier.name}. تم تحديث تاريخ آخر تبرع في ملفك الطبي.',
            isRead: false,
            relatedRequestId: target.requestId.isEmpty ? null : target.requestId,
            hospitalName: hospitalName,
            createdAt: now,
          ),
        );
      }

      notifyListeners();
      return DonationVerificationResult(
        success: true,
        message: 'تم اعتماد تبرع $donorDisplayName بنجاح',
        donorName: donorDisplayName,
        bloodType: bloodType,
        hospitalName: hospitalName,
        unitsCollected: collected,
        unitsRequired: requiredUnits,
        remainingUnits: remaining,
        requestClosed: closed,
      );
    } catch (_) {
      return const DonationVerificationResult(
        success: false,
        message: 'حدث خطأ أثناء تأكيد التبرع، يرجى المحاولة مرة أخرى',
      );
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
