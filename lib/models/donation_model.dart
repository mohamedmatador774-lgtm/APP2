/// Represents a donor response/donation record linked to a blood request.
class DonationModel {
  final String id;
  final String requestId;
  final String donorId;
  final String status; // 'pending' | 'confirmed' | 'cancelled' | 'completed'
  final String verificationCode; // e.g. ASW-DONOR-<n>
  final String hospitalName;
  final String department;
  final String donationType;
  final DateTime createdAt;

  const DonationModel({
    required this.id,
    required this.requestId,
    required this.donorId,
    this.status = 'confirmed',
    required this.verificationCode,
    this.hospitalName = '',
    this.department = 'قسم بنك الدم الإقليمي',
    this.donationType = 'دم كامل (450 مل)',
    required this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get countsTowardRequest =>
      status == 'confirmed' || status == 'completed';

  DonationModel copyWith({
    String? id,
    String? requestId,
    String? donorId,
    String? status,
    String? verificationCode,
    String? hospitalName,
    String? department,
    String? donationType,
    DateTime? createdAt,
  }) {
    return DonationModel(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      donorId: donorId ?? this.donorId,
      status: status ?? this.status,
      verificationCode: verificationCode ?? this.verificationCode,
      hospitalName: hospitalName ?? this.hospitalName,
      department: department ?? this.department,
      donationType: donationType ?? this.donationType,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requestId': requestId,
      'donorId': donorId,
      'status': status,
      'verificationCode': verificationCode,
      'hospitalName': hospitalName,
      'department': department,
      'donationType': donationType,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DonationModel.fromMap(Map<String, dynamic> map) {
    final createdAtRaw = map['createdAt'] as String?;
    return DonationModel(
      id: map['id'] as String? ?? '',
      requestId: map['requestId'] as String? ?? '',
      donorId: map['donorId'] as String? ?? '',
      status: map['status'] as String? ?? 'confirmed',
      verificationCode: map['verificationCode'] as String? ?? '',
      hospitalName: map['hospitalName'] as String? ?? '',
      department: map['department'] as String? ?? 'قسم بنك الدم الإقليمي',
      donationType: map['donationType'] as String? ?? 'دم كامل (450 مل)',
      createdAt: createdAtRaw != null
          ? (DateTime.tryParse(createdAtRaw) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
