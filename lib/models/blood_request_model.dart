/// Represents an urgent or scheduled blood donation request at a hospital.
class BloodRequestModel {
  final String id;
  final String hospitalId;
  final String hospitalName;
  final String bloodType;
  final int unitsRequired;
  final int unitsCollected; // Derived from confirmed/completed donations
  final String urgency; // 'critical' | 'urgent' | 'scheduled'
  final String contactName;
  final String contactPhone;
  final String notes;
  final String createdBy;
  final String status; // 'pending' | 'active' | 'rejected' | 'closed'
  final DateTime createdAt;
  final DateTime expiresAt;
  final String locationAddress;
  final String department;
  final String doctorName;
  final String patientRoom;
  final double distanceKm;

  const BloodRequestModel({
    required this.id,
    required this.hospitalId,
    required this.hospitalName,
    required this.bloodType,
    required this.unitsRequired,
    this.unitsCollected = 0,
    this.urgency = 'critical',
    required this.contactName,
    required this.contactPhone,
    this.notes = '',
    required this.createdBy,
    this.status = 'pending',
    required this.createdAt,
    required this.expiresAt,
    this.locationAddress = '',
    this.department = 'قسم الطوارئ والاستقبال',
    this.doctorName = 'د. أحمد ناصر',
    this.patientRoom = 'قسم الطوارئ',
    this.distanceKm = 2.4,
  });

  int get unitsNeeded => unitsRequired;
  bool get isFulfilled => status == 'closed';

  String get urgencyLevel {
    switch (urgency) {
      case 'critical':
        return 'حرجة جداً';
      case 'urgent':
        return 'عاجلة';
      default:
        return 'عملية مجدولة';
    }
  }

  /// Human-readable Arabic relative timestamp for cards.
  String get createdAtLabel {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours == 1) return 'منذ ساعة';
    if (diff.inHours == 2) return 'منذ ساعتين';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعات';
    if (diff.inDays == 1) return 'أمس';
    return 'منذ ${diff.inDays} أيام';
  }

  BloodRequestModel copyWith({
    String? id,
    String? hospitalId,
    String? hospitalName,
    String? bloodType,
    int? unitsRequired,
    int? unitsCollected,
    String? urgency,
    String? contactName,
    String? contactPhone,
    String? notes,
    String? createdBy,
    String? status,
    DateTime? createdAt,
    DateTime? expiresAt,
    String? locationAddress,
    String? department,
    String? doctorName,
    String? patientRoom,
    double? distanceKm,
  }) {
    return BloodRequestModel(
      id: id ?? this.id,
      hospitalId: hospitalId ?? this.hospitalId,
      hospitalName: hospitalName ?? this.hospitalName,
      bloodType: bloodType ?? this.bloodType,
      unitsRequired: unitsRequired ?? this.unitsRequired,
      unitsCollected: unitsCollected ?? this.unitsCollected,
      urgency: urgency ?? this.urgency,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      locationAddress: locationAddress ?? this.locationAddress,
      department: department ?? this.department,
      doctorName: doctorName ?? this.doctorName,
      patientRoom: patientRoom ?? this.patientRoom,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hospitalId': hospitalId,
      'hospitalName': hospitalName,
      'bloodType': bloodType,
      'unitsRequired': unitsRequired,
      'urgency': urgency,
      'contactName': contactName,
      'contactPhone': contactPhone,
      'notes': notes,
      'createdBy': createdBy,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'locationAddress': locationAddress,
      'department': department,
      'doctorName': doctorName,
      'patientRoom': patientRoom,
      'distanceKm': distanceKm,
    };
  }

  factory BloodRequestModel.fromMap(Map<String, dynamic> map) {
    final createdAtRaw = map['createdAt'] as String?;
    final expiresAtRaw = map['expiresAt'] as String?;
    final created = createdAtRaw != null
        ? (DateTime.tryParse(createdAtRaw) ?? DateTime.now())
        : DateTime.now();

    return BloodRequestModel(
      id: map['id'] as String? ?? '',
      hospitalId: map['hospitalId'] as String? ?? '',
      hospitalName: map['hospitalName'] as String? ?? '',
      bloodType: map['bloodType'] as String? ?? 'O+',
      unitsRequired: (map['unitsRequired'] as num?)?.toInt() ?? 1,
      unitsCollected: 0,
      urgency: map['urgency'] as String? ?? 'critical',
      contactName: map['contactName'] as String? ?? '',
      contactPhone: map['contactPhone'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      createdBy: map['createdBy'] as String? ?? '',
      status: map['status'] as String? ?? 'pending',
      createdAt: created,
      expiresAt: expiresAtRaw != null
          ? (DateTime.tryParse(expiresAtRaw) ??
              created.add(const Duration(hours: 6)))
          : created.add(const Duration(hours: 6)),
      locationAddress: map['locationAddress'] as String? ?? '',
      department: map['department'] as String? ?? 'قسم الطوارئ والاستقبال',
      doctorName: map['doctorName'] as String? ?? 'د. أحمد ناصر',
      patientRoom: map['patientRoom'] as String? ?? 'قسم الطوارئ',
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 2.4,
    );
  }
}
