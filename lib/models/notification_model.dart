class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String timestamp;
  final String type; // 'urgent_request', 'thank_you', 'reminder'
  final bool isRead;
  final String? relatedRequestId;
  final String? hospitalName;
  final String? distanceText;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.type,
    this.isRead = false,
    this.relatedRequestId,
    this.hospitalName,
    this.distanceText,
  });

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    String? timestamp,
    String? type,
    bool? isRead,
    String? relatedRequestId,
    String? hospitalName,
    String? distanceText,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      relatedRequestId: relatedRequestId ?? this.relatedRequestId,
      hospitalName: hospitalName ?? this.hospitalName,
      distanceText: distanceText ?? this.distanceText,
    );
  }
}
