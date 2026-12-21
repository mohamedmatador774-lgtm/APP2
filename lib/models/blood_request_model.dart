class BloodRequestModel {
  final String id;
  final String hospitalId;
  final String hospitalName;
  final String patientName;
  final String bloodType;
  final int unitsNeeded;
  final int unitsCollected;
  final String urgencyLevel; // 'حرجة جداً', 'عاجلة', 'متوسطة'
  final String locationAddress;
  final String contactPhone;
  final String notes;
  final String createdAt;
  final bool isFulfilled;
  final String doctorName;
  final String patientRoom;
  final double distanceKm;

  BloodRequestModel({
    required this.id,
    required this.hospitalId,
    required this.hospitalName,
    required this.patientName,
    required this.bloodType,
    required this.unitsNeeded,
    this.unitsCollected = 0,
    required this.urgencyLevel,
    required this.locationAddress,
    required this.contactPhone,
    required this.notes,
    required this.createdAt,
    this.isFulfilled = false,
    this.doctorName = 'د. أحمد ناصر',
    this.patientRoom = 'قسم الطوارئ - غرفة 4',
    this.distanceKm = 2.4,
  });

  BloodRequestModel copyWith({
    String? id,
    String? hospitalId,
    String? hospitalName,
    String? patientName,
    String? bloodType,
    int? unitsNeeded,
    int? unitsCollected,
    String? urgencyLevel,
    String? locationAddress,
    String? contactPhone,
    String? notes,
    String? createdAt,
    bool? isFulfilled,
    String? doctorName,
    String? patientRoom,
    double? distanceKm,
  }) {
    return BloodRequestModel(
      id: id ?? this.id,
      hospitalId: hospitalId ?? this.hospitalId,
      hospitalName: hospitalName ?? this.hospitalName,
      patientName: patientName ?? this.patientName,
      bloodType: bloodType ?? this.bloodType,
      unitsNeeded: unitsNeeded ?? this.unitsNeeded,
      unitsCollected: unitsCollected ?? this.unitsCollected,
      urgencyLevel: urgencyLevel ?? this.urgencyLevel,
      locationAddress: locationAddress ?? this.locationAddress,
      contactPhone: contactPhone ?? this.contactPhone,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      isFulfilled: isFulfilled ?? this.isFulfilled,
      doctorName: doctorName ?? this.doctorName,
      patientRoom: patientRoom ?? this.patientRoom,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }
}
