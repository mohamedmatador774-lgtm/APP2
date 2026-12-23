import '../remote/supabase_blood_request_repository.dart';
import '../remote/supabase_config.dart';
import '../remote/supabase_donation_repository.dart';
import '../remote/supabase_hospital_repository.dart';
import '../remote/supabase_notification_repository.dart';
import '../remote/supabase_rest_client.dart';
import '../remote/supabase_user_repository.dart';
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

/// Wires together storage (Supabase cloud when configured via `--dart-define`,
/// or local Hive offline fallback), repositories, and first-run seeding.
class AppDependencies {
  final HiveService hiveService;
  final SettingsRepository settingsRepository;
  final UserRepository userRepository;
  final HospitalRepository hospitalRepository;
  final BloodRequestRepository bloodRequestRepository;
  final DonationRepository donationRepository;
  final NotificationRepository notificationRepository;
  final AuthRepository authRepository;
  final bool isCloudMode;

  const AppDependencies({
    required this.hiveService,
    required this.settingsRepository,
    required this.userRepository,
    required this.hospitalRepository,
    required this.bloodRequestRepository,
    required this.donationRepository,
    required this.notificationRepository,
    required this.authRepository,
    this.isCloudMode = false,
  });

  /// Initializes Hive settings, constructs repositories (Supabase if configured,
  /// otherwise local Hive with first-run seeding).
  static Future<AppDependencies> create({String? testDirectory}) async {
    final hiveService = HiveService();
    await hiveService.init(testDirectory: testDirectory);

    final settingsRepository = HiveSettingsRepository(hiveService);

    // Use Supabase REST repositories when SUPABASE_URL & SUPABASE_ANON_KEY are
    // provided via `--dart-define`, and fall back to local Hive in offline/tests.
    if (testDirectory == null && SupabaseConfig.isConfigured) {
      final client = SupabaseRestClient(
        baseUrl: SupabaseConfig.url,
        anonKey: SupabaseConfig.anonKey,
      );
      final userRepository = SupabaseUserRepository(client);
      final hospitalRepository = SupabaseHospitalRepository(client);
      final bloodRequestRepository = SupabaseBloodRequestRepository(client);
      final donationRepository = SupabaseDonationRepository(client);
      final notificationRepository = SupabaseNotificationRepository(client);
      final authRepository = LocalAuthRepository(
        userRepository,
        settingsRepository,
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
        isCloudMode: true,
      );
    }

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
      isCloudMode: false,
    );
  }
}
