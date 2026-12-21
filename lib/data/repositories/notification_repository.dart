import '../../models/notification_model.dart';

/// Contract for managing user notifications.
abstract class NotificationRepository {
  Future<List<NotificationModel>> getNotificationsForUser(String userId);
  Future<void> createNotification(NotificationModel notification);
  Future<void> createNotifications(List<NotificationModel> notifications);
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead(String userId);
  Future<void> deleteNotification(String id);
}
