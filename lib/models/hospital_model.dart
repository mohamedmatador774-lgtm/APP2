/// Represents a hospital or regional blood bank in Aswan Governorate.
class HospitalModel {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String phone;
  final String workingHours;
  final bool has24hBank;
  final Map<String, int> stock;
  final String stockStatus; // 'مستقر' | 'متوسط' | 'حرج'
  final int stockPercent;
  final double distanceKm;
  final bool isVerified;
  final List<String> urgentBloodTypes;
  final int requiredUnits;

  const HospitalModel({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phone,
    this.workingHours = 'عمل مستمر 24 ساعة',
    this.has24hBank = true,
    this.stock = const {},
    this.stockStatus = 'مستقر',
    this.stockPercent = 75,
    required this.distanceKm,
    this.isVerified = true,
    this.urgentBloodTypes = const [],
    this.requiredUnits = 0,
  });

  HospitalModel copyWith({
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    String? phone,
    String? workingHours,
    bool? has24hBank,
    Map<String, int>? stock,
    String? stockStatus,
    int? stockPercent,
    double? distanceKm,
    bool? isVerified,
    List<String>? urgentBloodTypes,
    int? requiredUnits,
  }) {
    return HospitalModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      phone: phone ?? this.phone,
      workingHours: workingHours ?? this.workingHours,
      has24hBank: has24hBank ?? this.has24hBank,
      stock: stock ?? this.stock,
      stockStatus: stockStatus ?? this.stockStatus,
      stockPercent: stockPercent ?? this.stockPercent,
      distanceKm: distanceKm ?? this.distanceKm,
      isVerified: isVerified ?? this.isVerified,
      urgentBloodTypes: urgentBloodTypes ?? this.urgentBloodTypes,
      requiredUnits: requiredUnits ?? this.requiredUnits,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'phone': phone,
      'workingHours': workingHours,
      'has24hBank': has24hBank,
      'stock': stock,
      'stockStatus': stockStatus,
      'stockPercent': stockPercent,
      'distanceKm': distanceKm,
      'isVerified': isVerified,
      'urgentBloodTypes': urgentBloodTypes,
      'requiredUnits': requiredUnits,
    };
  }

  factory HospitalModel.fromMap(Map<String, dynamic> map) {
    final stockRaw = map['stock'] as Map<dynamic, dynamic>? ?? {};
    final urgentRaw = map['urgentBloodTypes'] as List<dynamic>? ?? [];

    return HospitalModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      address: map['address'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 24.0889,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 32.8997,
      phone: map['phone'] as String? ?? '',
      workingHours: map['workingHours'] as String? ?? 'عمل مستمر 24 ساعة',
      has24hBank: map['has24hBank'] as bool? ?? true,
      stock: stockRaw.map(
        (key, value) => MapEntry(key.toString(), (value as num).toInt()),
      ),
      stockStatus: map['stockStatus'] as String? ?? 'مستقر',
      stockPercent: (map['stockPercent'] as num?)?.toInt() ?? 75,
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 2.0,
      isVerified: map['isVerified'] as bool? ?? true,
      urgentBloodTypes: urgentRaw.map((e) => e.toString()).toList(),
      requiredUnits: (map['requiredUnits'] as num?)?.toInt() ?? 0,
    );
  }
}
