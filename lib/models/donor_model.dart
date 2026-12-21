class DonorModel {
  final String id;
  final String name;
  final String bloodType;
  final String city;
  final String neighborhood;
  final String phone;
  final double distanceKm;
  final bool isAvailable;
  final String lastDonationDate;
  final int responseRatePercentage;

  DonorModel({
    required this.id,
    required this.name,
    required this.bloodType,
    required this.city,
    required this.neighborhood,
    required this.phone,
    required this.distanceKm,
    this.isAvailable = true,
    required this.lastDonationDate,
    this.responseRatePercentage = 90,
  });
}
