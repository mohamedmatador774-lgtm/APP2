import '../repositories/auth_repository.dart';
import '../repositories/blood_request_repository.dart';
import '../repositories/donation_repository.dart';
import '../repositories/hive_blood_request_repository.dart';
import '../repositories/hive_donation_repository.dart';
import '../repositories/hive_hospital_repository.dart';
import '../repositories/hive_notification_repository.dart';
import '../repositories/hive_settings_repository.dart';
import '../repositories/hive_user_repository.dart';
import '../repositories/hospital_repository.dart';
import '../repositories/local_auth_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/user_repository.dart';
import 'hive_service.dart';
import 'seed_data.dart';

/// Wires together Hive storage, repositories, and first-run data seeding.
class AppDependencies {
  final HiveService hiveService;
  final SettingsRepository settingsRepository;
  final UserRepository userRepository;
  final HospitalRepository hospitalRepository;
  final BloodRequestRepository bloodRequestRepository;
  final DonationRepository donationRepository;
  final NotificationRepository notificationRepository;
  final AuthRepository authRepository;

  const AppDependencies({
    required this.hiveService,
    required this.settingsRepository,
    required this.userRepository,
    required this.hospitalRepository,
    required this.bloodRequestRepository,
    required this.donationRepository,
    required this.notificationRepository,
    required this.authRepository,
  });

  /// Initializes Hive, constructs all repositories, and runs first-run seeding.
  static Future<AppDependencies> create({String? testDirectory}) async {
    final hiveService = HiveService();
    await hiveService.init(testDirectory: testDirectory);

    final settingsRepository = HiveSettingsRepository(hiveService);
    final userRepository = HiveUserRepository(hiveService);
    final hospitalRepository = HiveHospitalRepository(hiveService);
    final bloodRequestRepository = HiveBloodRequestRepository(hiveService);
    final donationRepository = HiveDonationRepository(hiveService);
    final notificationRepository = HiveNotificationRepository(hiveService);
    final authRepository = LocalAuthRepository(
      userRepository,
      settingsRepository,
    );

    await SeedData.ensureSeeded(
      settings: settingsRepository,
      users: userRepository,
      hospitals: hospitalRepository,
      requests: bloodRequestRepository,
      donations: donationRepository,
      notifications: notificationRepository,
    );

    return AppDependencies(
      hiveService: hiveService,
      settingsRepository: settingsRepository,
      userRepository: userRepository,
      hospitalRepository: hospitalRepository,
      bloodRequestRepository: bloodRequestRepository,
      donationRepository: donationRepository,
      notificationRepository: notificationRepository,
      authRepository: authRepository,
    );
  }
}
