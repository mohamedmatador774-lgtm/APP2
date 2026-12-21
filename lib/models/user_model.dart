class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String bloodType;
  final String city;
  final bool isDonor;
  final bool isAvailable;
  final String lastDonationDate;
  final int donationCount;
  final int totalPoints;
  final String role; // 'donor', 'requester', 'admin'
  final List<String> chronicDiseases;
  final double weight;
  final bool eligibleToDonate;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.bloodType,
    required this.city,
    this.isDonor = true,
    this.isAvailable = true,
    required this.lastDonationDate,
    this.donationCount = 3,
    this.totalPoints = 450,
    this.role = 'donor',
    this.chronicDiseases = const [],
    this.weight = 72.0,
    this.eligibleToDonate = true,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? bloodType,
    String? city,
    bool? isDonor,
    bool? isAvailable,
    String? lastDonationDate,
    int? donationCount,
    int? totalPoints,
    String? role,
    List<String>? chronicDiseases,
    double? weight,
    bool? eligibleToDonate,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bloodType: bloodType ?? this.bloodType,
      city: city ?? this.city,
      isDonor: isDonor ?? this.isDonor,
      isAvailable: isAvailable ?? this.isAvailable,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      donationCount: donationCount ?? this.donationCount,
      totalPoints: totalPoints ?? this.totalPoints,
      role: role ?? this.role,
      chronicDiseases: chronicDiseases ?? this.chronicDiseases,
      weight: weight ?? this.weight,
      eligibleToDonate: eligibleToDonate ?? this.eligibleToDonate,
    );
  }
}
