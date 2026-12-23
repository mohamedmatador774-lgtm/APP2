/// Represents an authenticated or registered LifeStream user (donor or admin).
class UserModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String passwordHash;
  final String passwordSalt;
  final String role; // 'donor' | 'admin'
  final String bloodType;
  final String city;
  final String area;
  final int age;
  final double weightKg;
  final DateTime? lastDonationDate;
  final bool isAvailable;
  final bool isVerified;
  final String staffApprovalStatus; // 'none' | 'pending' | 'approved' | 'rejected'
  final String staffTitle;
  final String staffLicense;
  final String staffHospital;
  final String staffNotes;
  final String staffDocument;
  final double distanceKm;
  final List<String> chronicDiseases;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.passwordHash = '',
    this.passwordSalt = '',
    this.role = 'donor',
    required this.bloodType,
    required this.city,
    this.area = '',
    this.age = 25,
    this.weightKg = 70.0,
    this.lastDonationDate,
    this.isAvailable = true,
    this.isVerified = false,
    this.staffApprovalStatus = 'none',
    this.staffTitle = '',
    this.staffLicense = '',
    this.staffHospital = '',
    this.staffNotes = '',
    this.staffDocument = '',
    this.distanceKm = 2.0,
    this.chronicDiseases = const ['لا يوجد'],
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';
  bool get isDonor => role == 'donor';
  bool get isVerifiedStaff => staffApprovalStatus == 'approved';
  bool get isPendingStaff => staffApprovalStatus == 'pending';
  bool get isRejectedStaff => staffApprovalStatus == 'rejected';
  bool get hasStaffApplication => staffApprovalStatus != 'none';
  double get weight => weightKg;

  /// Eligibility rule: 18..60 years, >= 50kg, and >= 90 days since last donation.
  bool get eligibleToDonate {
    if (age < 18 || age > 60 || weightKg < 50) return false;
    if (lastDonationDate == null) return true;
    return DateTime.now().difference(lastDonationDate!).inDays >= 90;
  }

  /// Privacy-preserving abbreviated name (e.g. "أحمد مصطفى التوني" -> "أ. م.").
  String get abbreviatedName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'متبرع';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first;
    final first = parts[0].isNotEmpty ? parts[0][0] : '';
    final second = parts[1].isNotEmpty ? parts[1][0] : '';
    return '$first. $second.';
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? passwordHash,
    String? passwordSalt,
    String? role,
    String? bloodType,
    String? city,
    String? area,
    int? age,
    double? weightKg,
    DateTime? lastDonationDate,
    bool clearLastDonationDate = false,
    bool? isAvailable,
    bool? isVerified,
    String? staffApprovalStatus,
    String? staffTitle,
    String? staffLicense,
    String? staffHospital,
    String? staffNotes,
    String? staffDocument,
    double? distanceKm,
    List<String>? chronicDiseases,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      role: role ?? this.role,
      bloodType: bloodType ?? this.bloodType,
      city: city ?? this.city,
      area: area ?? this.area,
      age: age ?? this.age,
      weightKg: weightKg ?? this.weightKg,
      lastDonationDate: clearLastDonationDate
          ? null
          : (lastDonationDate ?? this.lastDonationDate),
      isAvailable: isAvailable ?? this.isAvailable,
      isVerified: isVerified ?? this.isVerified,
      staffApprovalStatus: staffApprovalStatus ?? this.staffApprovalStatus,
      staffTitle: staffTitle ?? this.staffTitle,
      staffLicense: staffLicense ?? this.staffLicense,
      staffHospital: staffHospital ?? this.staffHospital,
      staffNotes: staffNotes ?? this.staffNotes,
      staffDocument: staffDocument ?? this.staffDocument,
      distanceKm: distanceKm ?? this.distanceKm,
      chronicDiseases: chronicDiseases ?? this.chronicDiseases,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'passwordHash': passwordHash,
      'passwordSalt': passwordSalt,
      'role': role,
      'bloodType': bloodType,
      'city': city,
      'area': area,
      'age': age,
      'weightKg': weightKg,
      'lastDonationDate': lastDonationDate?.toIso8601String(),
      'isAvailable': isAvailable,
      'isVerified': isVerified,
      'staffApprovalStatus': staffApprovalStatus,
      'staffTitle': staffTitle,
      'staffLicense': staffLicense,
      'staffHospital': staffHospital,
      'staffNotes': staffNotes,
      'staffDocument': staffDocument,
      'distanceKm': distanceKm,
      'chronicDiseases': chronicDiseases,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final lastDateRaw = map['lastDonationDate'] as String?;
    final createdAtRaw = map['createdAt'] as String?;
    final diseasesRaw = map['chronicDiseases'] as List<dynamic>?;

    return UserModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      email: map['email'] as String? ?? '',
      passwordHash: map['passwordHash'] as String? ?? '',
      passwordSalt: map['passwordSalt'] as String? ?? '',
      role: map['role'] as String? ?? 'donor',
      bloodType: map['bloodType'] as String? ?? 'O+',
      city: map['city'] as String? ?? 'مدينة أسوان',
      area: map['area'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 25,
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 70.0,
      lastDonationDate:
          lastDateRaw != null ? DateTime.tryParse(lastDateRaw) : null,
      isAvailable: map['isAvailable'] as bool? ?? true,
      isVerified: map['isVerified'] as bool? ?? false,
      staffApprovalStatus: map['staffApprovalStatus'] as String? ?? 'none',
      staffTitle: map['staffTitle'] as String? ?? '',
      staffLicense: map['staffLicense'] as String? ?? '',
      staffHospital: map['staffHospital'] as String? ?? '',
      staffNotes: map['staffNotes'] as String? ?? '',
      staffDocument: map['staffDocument'] as String? ?? '',
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 2.0,
      chronicDiseases: diseasesRaw != null
          ? diseasesRaw.map((e) => e.toString()).toList()
          : const ['لا يوجد'],
      createdAt: createdAtRaw != null
          ? (DateTime.tryParse(createdAtRaw) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
