import 'dart:convert';
import '../../models/notification_model.dart';
import '../local/hive_service.dart';
import 'notification_repository.dart';

/// Hive-backed implementation of [NotificationRepository] storing JSON strings in `notifications`.
class HiveNotificationRepository implements NotificationRepository {
  final HiveService _hive;

  HiveNotificationRepository(this._hive);

  NotificationModel _decode(String raw) =>
      NotificationModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);

  String _encode(NotificationModel item) => jsonEncode(item.toMap());

  @override
  Future<List<NotificationModel>> getNotificationsForUser(String userId) async {
    final list = _hive.notificationsBox.values
        .map(_decode)
        .where((n) => n.userId == userId)
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<void> createNotification(NotificationModel notification) async {
    await _hive.notificationsBox.put(notification.id, _encode(notification));
  }

  @override
  Future<void> createNotifications(
    List<NotificationModel> notifications,
  ) async {
    final entries = <String, String>{
      for (final n in notifications) n.id: _encode(n),
    };
    await _hive.notificationsBox.putAll(entries);
  }

  @override
  Future<void> markAsRead(String id) async {
    final raw = _hive.notificationsBox.get(id);
    if (raw == null) return;
    final updated = _decode(raw).copyWith(isRead: true);
    await _hive.notificationsBox.put(id, _encode(updated));
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    final updates = <String, String>{};
    for (final raw in _hive.notificationsBox.values) {
      final item = _decode(raw);
      if (item.userId == userId && !item.isRead) {
        updates[item.id] = _encode(item.copyWith(isRead: true));
      }
    }
    if (updates.isNotEmpty) {
      await _hive.notificationsBox.putAll(updates);
    }
  }

  @override
  Future<void> deleteNotification(String id) async {
    await _hive.notificationsBox.delete(id);
  }
}
