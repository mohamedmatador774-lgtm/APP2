/// Represents an in-app notification for a specific user.
class NotificationModel {
  final String id;
  final String userId;
  final String type; // 'criticalRequest' | 'thanks' | 'medicalUpdate' | 'fieldCampaign' | 'general'
  final String title;
  final String body;
  final bool isRead;
  final String? relatedRequestId;
  final String? hospitalName;
  final String? distanceText;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.isRead = false,
    this.relatedRequestId,
    this.hospitalName,
    this.distanceText,
    required this.createdAt,
  });

  String get timestamp {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours == 1) return 'منذ ساعة';
    if (diff.inHours == 2) return 'منذ ساعتين';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعات';
    if (diff.inDays == 1) return 'أمس';
    return 'منذ ${diff.inDays} أيام';
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? type,
    String? title,
    String? body,
    bool? isRead,
    String? relatedRequestId,
    String? hospitalName,
    String? distanceText,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
      relatedRequestId: relatedRequestId ?? this.relatedRequestId,
      hospitalName: hospitalName ?? this.hospitalName,
      distanceText: distanceText ?? this.distanceText,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'title': title,
      'body': body,
      'isRead': isRead,
      'relatedRequestId': relatedRequestId,
      'hospitalName': hospitalName,
      'distanceText': distanceText,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    final createdAtRaw = map['createdAt'] as String?;
    return NotificationModel(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      type: map['type'] as String? ?? 'general',
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      isRead: map['isRead'] as bool? ?? false,
      relatedRequestId: map['relatedRequestId'] as String?,
      hospitalName: map['hospitalName'] as String?,
      distanceText: map['distanceText'] as String?,
      createdAt: createdAtRaw != null
          ? (DateTime.tryParse(createdAtRaw) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
