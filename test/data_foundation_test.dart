import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifestream/core/security/password_hasher.dart';
import 'package:lifestream/core/state/view_state.dart';
import 'package:lifestream/core/theme_provider.dart';
import 'package:lifestream/data/local/app_dependencies.dart';
import 'package:lifestream/models/blood_request_model.dart';
import 'package:lifestream/models/donation_model.dart';
import 'package:lifestream/models/notification_model.dart';
import 'package:lifestream/providers/auth_provider.dart';

void main() {
  late Directory tempDir;
  late AppDependencies deps;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifestream_test_');
    deps = await AppDependencies.create(testDirectory: tempDir.path);
  });

  tearDown(() async {
    await deps.hiveService.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('PasswordHasher', () {
    test('generates unique salts and verifies sha256 hashes', () {
      final salt1 = PasswordHasher.generateSalt();
      final salt2 = PasswordHasher.generateSalt();
      expect(salt1, isNot(equals(salt2)));

      final hash = PasswordHasher.hash('12345678', salt1);
      expect(hash, isNot(equals('12345678')));
      expect(PasswordHasher.verify('12345678', salt1, hash), isTrue);
      expect(PasswordHasher.verify('wrongpass', salt1, hash), isFalse);
      expect(PasswordHasher.verify('12345678', salt2, hash), isFalse);
    });
  });

  group('SeedData & Repositories', () {
    test('seeds Aswan hospitals, users, requests, donations, and notifications once',
        () async {
      expect(deps.settingsRepository.isSeeded(), isTrue);

      final hospitals = await deps.hospitalRepository.getAllHospitals();
      expect(hospitals.length, 6);
      expect(
        hospitals.any((h) => h.name == 'مستشفى أسوان الجامعي'),
        isTrue,
      );

      final demoUser = await deps.userRepository.getUserByPhone('01012345678');
      expect(demoUser, isNotNull);
      expect(demoUser!.name, 'أحمد مصطفى التوني');
      expect(demoUser.bloodType, 'O-');

      final adminUser = await deps.userRepository.getUserByPhone('01000000000');
      expect(adminUser, isNotNull);
      expect(adminUser!.isAdmin, isTrue);

      final pendingStaff = await deps.userRepository.getPendingStaffRequests();
      expect(pendingStaff.length, 1);
      expect(pendingStaff.first.name, 'د. هاني عبد الرحيم');

      final activeRequests = await deps.bloodRequestRepository.getActiveRequests();
      expect(activeRequests.length, 2);

      final pendingRequests =
          await deps.bloodRequestRepository.getPendingRequests();
      expect(pendingRequests.length, 1);
      expect(pendingRequests.first.hospitalName, 'مستشفى كوم أمبو المركزي');

      final req1 = await deps.bloodRequestRepository.getRequestById('req_1');
      expect(req1, isNotNull);
      // Derived from seeded confirmed donation don_req1_seed
      expect(req1!.unitsCollected, 1);

      final demoNotifications =
          await deps.notificationRepository.getNotificationsForUser('user_demo_1');
      expect(demoNotifications.length, 4);

      // Calling create again on the same directory does not duplicate seeded rows.
      await deps.hiveService.close();
      deps = await AppDependencies.create(testDirectory: tempDir.path);
      final hospitalsAfterReopen = await deps.hospitalRepository.getAllHospitals();
      expect(hospitalsAfterReopen.length, 6);
    });

    test('derives unitsCollected dynamically when donations are added or cancelled',
        () async {
      final now = DateTime.now();
      final newReq = BloodRequestModel(
        id: 'req_custom_1',
        hospitalId: 'hosp_1',
        hospitalName: 'مستشفى أسوان الجامعي',
        bloodType: 'O-',
        unitsRequired: 3,
        urgency: 'critical',
        contactName: 'د. طارق',
        contactPhone: '01011112222',
        createdBy: 'user_demo_1',
        status: 'active',
        createdAt: now,
        expiresAt: now.add(const Duration(hours: 4)),
      );
      await deps.bloodRequestRepository.createRequest(newReq);

      var loaded = await deps.bloodRequestRepository.getRequestById('req_custom_1');
      expect(loaded!.unitsCollected, 0);

      final donation = DonationModel(
        id: 'don_custom_1',
        requestId: 'req_custom_1',
        donorId: 'user_demo_1',
        status: 'confirmed',
        verificationCode: 'ASW-DONOR-9001',
        createdAt: now,
      );
      await deps.donationRepository.createDonation(donation);

      loaded = await deps.bloodRequestRepository.getRequestById('req_custom_1');
      expect(loaded!.unitsCollected, 1);

      await deps.donationRepository
          .updateDonation(donation.copyWith(status: 'cancelled'));
      loaded = await deps.bloodRequestRepository.getRequestById('req_custom_1');
      expect(loaded!.unitsCollected, 0);
    });

    test('notifications repository marks read and deletes persistently', () async {
      final created = NotificationModel(
        id: 'notif_test_1',
        userId: 'user_demo_1',
        type: 'general',
        title: 'اختبار',
        body: 'رسالة اختبار',
        createdAt: DateTime.now(),
      );
      await deps.notificationRepository.createNotification(created);
      await deps.notificationRepository.markAsRead('notif_test_1');

      var list =
          await deps.notificationRepository.getNotificationsForUser('user_demo_1');
      final found = list.firstWhere((n) => n.id == 'notif_test_1');
      expect(found.isRead, isTrue);

      await deps.notificationRepository.deleteNotification('notif_test_1');
      list =
          await deps.notificationRepository.getNotificationsForUser('user_demo_1');
      expect(list.any((n) => n.id == 'notif_test_1'), isFalse);
    });
  });

  group('AuthProvider & ThemeProvider Persistence', () {
    test('registers user, rejects duplicate phone, logs in, persists session, and logs out',
        () async {
      final auth = AuthProvider(
        authRepository: deps.authRepository,
        userRepository: deps.userRepository,
        settingsRepository: deps.settingsRepository,
      );

      final registered = await auth.register(
        name: 'كريم محمد علي حسن',
        phone: '01099887766',
        password: 'secret123',
        bloodType: 'A+',
        city: 'مدينة أسوان',
        area: 'طريق السادات',
        age: 26,
        weightKg: 75,
      );
      expect(registered, isTrue);
      expect(auth.isLoggedIn, isTrue);
      expect(auth.currentUser!.phone, '01099887766');
      expect(auth.currentUser!.passwordHash, isNot('secret123'));
      expect(auth.status, ViewStatus.data);

      // Duplicate phone fails with friendly message
      final duplicate = await auth.register(
        name: 'شخص آخر بنفس الرقم',
        phone: '01099887766',
        password: 'secret123',
        bloodType: 'O+',
        city: 'كوم أمبو',
        area: 'كوم أمبو',
        age: 28,
        weightKg: 70,
      );
      expect(duplicate, isFalse);
      expect(auth.errorMessage, contains('مسجل بالفعل'));

      // Simulate app restart with a fresh AuthProvider reading the same Hive boxes
      final restartedAuth = AuthProvider(
        authRepository: deps.authRepository,
        userRepository: deps.userRepository,
        settingsRepository: deps.settingsRepository,
      );
      await restartedAuth.restoreSession();
      expect(restartedAuth.isLoggedIn, isTrue);
      expect(restartedAuth.currentUser!.name, 'كريم محمد علي حسن');

      // Logout clears session
      await restartedAuth.logout();
      expect(restartedAuth.isLoggedIn, isFalse);
      expect(restartedAuth.status, ViewStatus.empty);

      // Wrong password fails
      final wrongPass = await restartedAuth.login(
        phone: '01099887766',
        password: 'wrong',
      );
      expect(wrongPass, isFalse);
      expect(restartedAuth.errorMessage, contains('غير صحيحة'));

      // Correct password succeeds
      final validLogin = await restartedAuth.login(
        phone: '01099887766',
        password: 'secret123',
      );
      expect(validLogin, isTrue);
      expect(restartedAuth.isLoggedIn, isTrue);
    });

    test('persists theme mode and onboarding flag in Hive settings', () async {
      final themeProvider = ThemeProvider(deps.settingsRepository);
      expect(themeProvider.isDarkMode, isFalse);

      await themeProvider.toggleTheme(true);
      expect(themeProvider.isDarkMode, isTrue);

      final reloadedTheme = ThemeProvider(deps.settingsRepository);
      expect(reloadedTheme.isDarkMode, isTrue);

      final auth = AuthProvider(
        authRepository: deps.authRepository,
        userRepository: deps.userRepository,
        settingsRepository: deps.settingsRepository,
      );
      expect(auth.onboardingSeen, isFalse);
      await auth.markOnboardingSeen();
      expect(deps.settingsRepository.isOnboardingSeen(), isTrue);
    });
  });
}
