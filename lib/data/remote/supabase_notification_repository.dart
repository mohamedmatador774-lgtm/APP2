import '../../models/notification_model.dart';
import '../repositories/notification_repository.dart';
import 'supabase_rest_client.dart';

/// Supabase REST-backed [NotificationRepository] querying `public.notifications`.
class SupabaseNotificationRepository implements NotificationRepository {
  static const String _table = 'notifications';
  final SupabaseRestClient _client;

  SupabaseNotificationRepository(this._client);

  @override
  Future<List<NotificationModel>> getNotificationsForUser(String userId) async {
    final rows = await _client.getList(
      _table,
      query: {
        'select': '*',
        'userId': 'eq.$userId',
        'order': 'createdAt.desc',
      },
    );
    return rows.map(NotificationModel.fromMap).toList();
  }

  @override
  Future<void> createNotification(NotificationModel notification) async {
    await _client.insert(_table, notification.toMap());
  }

  @override
  Future<void> createNotifications(
    List<NotificationModel> notifications,
  ) async {
    if (notifications.isEmpty) return;
    await _client.insert(
      _table,
      notifications.map((n) => n.toMap()).toList(),
    );
  }

  @override
  Future<void> markAsRead(String id) async {
    await _client.patch(
      _table,
      match: {'id': 'eq.$id'},
      body: {'isRead': true},
    );
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    await _client.patch(
      _table,
      match: {'userId': 'eq.$userId', 'isRead': 'eq.false'},
      body: {'isRead': true},
    );
  }

  @override
  Future<void> deleteNotification(String id) async {
    await _client.delete(_table, match: {'id': 'eq.$id'});
  }
}
