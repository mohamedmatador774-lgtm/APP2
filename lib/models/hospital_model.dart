class HospitalModel {
  final String id;
  final String name;
  final String address;
  final String phone;
  final double latitude;
  final double longitude;
  final List<String> urgentBloodTypes;
  final int requiredUnits;
  final double distanceKm;
  final bool isVerified;
  final String workingHours;

  HospitalModel({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.latitude,
    required this.longitude,
    required this.urgentBloodTypes,
    required this.requiredUnits,
    required this.distanceKm,
    this.isVerified = true,
    this.workingHours = '24 ساعة / 7 أيام',
  });
}
