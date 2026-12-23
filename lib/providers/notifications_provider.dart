import 'package:flutter/foundation.dart';
import '../core/state/view_state.dart';
import '../data/repositories/notification_repository.dart';
import '../models/notification_model.dart';

/// Loads and mutates notifications for the active user.
class NotificationsProvider extends ChangeNotifier {
  final NotificationRepository _repository;

  String _activeUserId = '';
  List<NotificationModel> _notifications = const [];
  ViewStatus _status = ViewStatus.loading;
  String? _errorMessage;

  NotificationsProvider(this._repository);

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ViewStatus.loading;
  bool get hasError => _status == ViewStatus.error;
  bool get isEmpty => _status == ViewStatus.empty;

  Future<void> loadForUser(String userId) async {
    _activeUserId = userId;
    await reload();
  }

  Future<void> reload() async {
    if (_activeUserId.isEmpty) {
      _notifications = const [];
      _status = ViewStatus.empty;
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _notifications = await _repository.getNotificationsForUser(_activeUserId);
      _status = _notifications.isEmpty ? ViewStatus.empty : ViewStatus.data;
    } catch (_) {
      _errorMessage = 'تعذر تحميل الإشعارات، يرجى المحاولة مرة أخرى';
      _status = ViewStatus.error;
    }
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    try {
      await _repository.markAsRead(id);
      _notifications = _notifications
          .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
          .toList();
      notifyListeners();
    } catch (_) {
      _errorMessage = 'تعذر تحديث حالة الإشعار';
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    if (_activeUserId.isEmpty) return;
    try {
      await _repository.markAllAsRead(_activeUserId);
      _notifications =
          _notifications.map((n) => n.copyWith(isRead: true)).toList();
      notifyListeners();
    } catch (_) {
      _errorMessage = 'تعذر تحديث جميع الإشعارات';
      notifyListeners();
    }
  }

  Future<bool> deleteNotification(String id) async {
    try {
      await _repository.deleteNotification(id);
      _notifications = _notifications.where((n) => n.id != id).toList();
      _status = _notifications.isEmpty ? ViewStatus.empty : ViewStatus.data;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'تعذر حذف الإشعار';
      notifyListeners();
      return false;
    }
  }

  Future<bool> sendCustomNotification({
    required String userId,
    required String type,
    required String title,
    required String body,
    String? relatedRequestId,
    String? hospitalName,
    String? distanceText,
  }) async {
    try {
      final now = DateTime.now();
      final notification = NotificationModel(
        id: 'notif_${now.microsecondsSinceEpoch}_$userId',
        userId: userId,
        type: type,
        title: title,
        body: body,
        isRead: false,
        relatedRequestId: relatedRequestId,
        hospitalName: hospitalName,
        distanceText: distanceText,
        createdAt: now,
      );
      await _repository.createNotification(notification);
      if (_activeUserId == userId) {
        await reload();
      }
      return true;
    } catch (_) {
      _errorMessage = 'تعذر إرسال الإشعار';
      notifyListeners();
      return false;
    }
  }

  Future<bool> sendDirectDonationRequest({
    required String targetDonorId,
    required String bloodType,
    required String requesterName,
    String? requesterPhone,
    String? hospitalName,
    String? distanceText,
    String? relatedRequestId,
    String? note,
  }) async {
    final locationPart =
        hospitalName != null && hospitalName.isNotEmpty ? ' في $hospitalName' : '';
    final phonePart =
        requesterPhone != null && requesterPhone.isNotEmpty
            ? '\nرقم التواصل: $requesterPhone'
            : '';
    final notePart =
        note != null && note.trim().isNotEmpty ? '\nملاحظة: ${note.trim()}' : '';

    final ok = await sendCustomNotification(
      userId: targetDonorId,
      type: 'criticalRequest',
      title: 'طلب تبرع مباشر لفصيلة ($bloodType)',
      body:
          'تلقيت طلباً مباشراً للتبرع بالدم من $requesterName$locationPart.$phonePart$notePart',
      relatedRequestId: relatedRequestId,
      hospitalName: hospitalName,
      distanceText: distanceText,
    );
    if (!ok) {
      _errorMessage = 'تعذر إرسال طلب التبرع للمتبرع';
      notifyListeners();
    }
    return ok;
  }
}
