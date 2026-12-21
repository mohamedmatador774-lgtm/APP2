import 'package:flutter/foundation.dart';
import '../core/state/view_state.dart';
import '../data/repositories/blood_request_repository.dart';
import '../data/repositories/hospital_repository.dart';
import '../data/repositories/notification_repository.dart';
import '../data/repositories/user_repository.dart';
import '../models/blood_request_model.dart';
import '../models/hospital_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';

/// Manages admin KPIs, pending request approvals, staff verification, and emergency broadcasts.
class AdminProvider extends ChangeNotifier {
  final BloodRequestRepository _requestRepository;
  final UserRepository _userRepository;
  final HospitalRepository _hospitalRepository;
  final NotificationRepository _notificationRepository;

  List<BloodRequestModel> _pendingRequests = const [];
  List<BloodRequestModel> _activeRequests = const [];
  List<UserModel> _pendingStaff = const [];
  List<HospitalModel> _hospitals = const [];
  int _totalDonorsCount = 0;

  ViewStatus _status = ViewStatus.loading;
  String? _errorMessage;

  AdminProvider({
    required BloodRequestRepository requestRepository,
    required UserRepository userRepository,
    required HospitalRepository hospitalRepository,
    required NotificationRepository notificationRepository,
  })  : _requestRepository = requestRepository,
        _userRepository = userRepository,
        _hospitalRepository = hospitalRepository,
        _notificationRepository = notificationRepository;

  List<BloodRequestModel> get pendingRequests =>
      List.unmodifiable(_pendingRequests);
  List<BloodRequestModel> get activeRequests =>
      List.unmodifiable(_activeRequests);
  List<UserModel> get pendingStaff => List.unmodifiable(_pendingStaff);
  List<HospitalModel> get hospitals => List.unmodifiable(_hospitals);

  int get totalDonorsCount => _totalDonorsCount;
  int get activeRequestsCount => _activeRequests.length;
  int get hospitalsCount => _hospitals.length;

  /// Blood types with total stock <= 5 units across all hospitals.
  List<String> get lowStockBloodTypes {
    final totals = <String, int>{};
    for (final hospital in _hospitals) {
      for (final entry in hospital.stock.entries) {
        totals[entry.key] = (totals[entry.key] ?? 0) + entry.value;
      }
    }
    return totals.entries
        .where((e) => e.value <= 8)
        .map((e) => e.key)
        .toList();
  }

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ViewStatus.loading;
  bool get hasError => _status == ViewStatus.error;

  Future<void> reload() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final allRequests = await _requestRepository.getAllRequests();
      final allUsers = await _userRepository.getAllUsers();
      _hospitals = await _hospitalRepository.getAllHospitals();

      _pendingRequests =
          allRequests.where((r) => r.status == 'pending').toList();
      _activeRequests =
          allRequests.where((r) => r.status == 'active').toList();
      _pendingStaff = allUsers
          .where((u) => u.staffApprovalStatus == 'pending')
          .toList();
      _totalDonorsCount = allUsers.where((u) => u.role == 'donor').length;

      _status = _hospitals.isEmpty &&
              _pendingRequests.isEmpty &&
              _pendingStaff.isEmpty
          ? ViewStatus.empty
          : ViewStatus.data;
    } catch (_) {
      _errorMessage = 'تعذر تحميل بيانات لوحة تحكم الإدارة';
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  Future<bool> approveRequest(BloodRequestModel request) async {
    try {
      await _requestRepository.updateRequest(request.copyWith(status: 'active'));

      // Notify matching donors
      final matchingDonors = await _userRepository.getAvailableDonors(
        bloodType: request.bloodType,
      );
      final now = DateTime.now();
      final notifications = matchingDonors
          .map(
            (donor) => NotificationModel(
              id: 'notif_${now.microsecondsSinceEpoch}_${donor.id}',
              userId: donor.id,
              type: 'criticalRequest',
              title:
                  'نداء دم عاجل (${request.bloodType}) في ${request.hospitalName}',
              body:
                  'تم اعتماد نداء استغاثة لحاجة ${request.unitsRequired} أكياس دم (${request.bloodType}).',
              isRead: false,
              relatedRequestId: request.id,
              hospitalName: request.hospitalName,
              distanceText: '${request.distanceKm} كم',
              createdAt: now,
            ),
          )
          .toList();
      if (notifications.isNotEmpty) {
        await _notificationRepository.createNotifications(notifications);
      }
      await reload();
      return true;
    } catch (_) {
      _errorMessage = 'تعذر اعتماد طلب الاستغاثة';
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectRequest(BloodRequestModel request) async {
    try {
      await _requestRepository
          .updateRequest(request.copyWith(status: 'rejected'));

      if (request.createdBy.isNotEmpty) {
        final now = DateTime.now();
        await _notificationRepository.createNotification(
          NotificationModel(
            id: 'notif_${now.microsecondsSinceEpoch}_rej_${request.id}',
            userId: request.createdBy,
            type: 'general',
            title: 'تحديث حالة طلب الدم (${request.bloodType})',
            body:
                'تم رفض طلب الاستغاثة الخاص بـ ${request.hospitalName} من قِبل الإدارة.',
            isRead: false,
            relatedRequestId: request.id,
            hospitalName: request.hospitalName,
            createdAt: now,
          ),
        );
      }

      await reload();
      return true;
    } catch (_) {
      _errorMessage = 'تعذر رفض طلب الاستغاثة';
      notifyListeners();
      return false;
    }
  }

  Future<bool> approveStaff(UserModel user) async {
    try {
      await _userRepository.updateUser(
        user.copyWith(
          isVerified: true,
          staffApprovalStatus: 'approved',
        ),
      );
      await reload();
      return true;
    } catch (_) {
      _errorMessage = 'تعذر توثيق حساب الكادر الطبي';
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectStaff(UserModel user) async {
    try {
      await _userRepository.updateUser(
        user.copyWith(
          isVerified: false,
          staffApprovalStatus: 'rejected',
        ),
      );
      await reload();
      return true;
    } catch (_) {
      _errorMessage = 'تعذر رفض طلب الكادر الطبي';
      notifyListeners();
      return false;
    }
  }

  Future<int> broadcastEmergencyAlert({
    required String title,
    required String body,
  }) async {
    try {
      final allUsers = await _userRepository.getAllUsers();
      final donors = allUsers.where((u) => u.role == 'donor').toList();
      final now = DateTime.now();
      final notifications = donors
          .map(
            (donor) => NotificationModel(
              id: 'notif_bc_${now.microsecondsSinceEpoch}_${donor.id}',
              userId: donor.id,
              type: 'criticalRequest',
              title: title,
              body: body,
              isRead: false,
              createdAt: now,
            ),
          )
          .toList();
      if (notifications.isNotEmpty) {
        await _notificationRepository.createNotifications(notifications);
      }
      return notifications.length;
    } catch (_) {
      _errorMessage = 'تعذر إرسال التنبيه العام';
      notifyListeners();
      return 0;
    }
  }
}
