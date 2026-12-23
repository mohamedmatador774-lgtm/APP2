import '../../core/security/password_hasher.dart';
import '../../models/blood_request_model.dart';
import '../../models/donation_model.dart';
import '../../models/hospital_model.dart';
import '../../models/notification_model.dart';
import '../../models/user_model.dart';
import '../repositories/blood_request_repository.dart';
import '../repositories/donation_repository.dart';
import '../repositories/hospital_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/user_repository.dart';

/// Populates realistic Aswan Governorate data on the very first run,
/// guarded by the `seeded_v1` flag in [SettingsRepository].
class SeedData {
  SeedData._();

  static const String _coordsMigrationKey = 'hospitals_coords_v3';

  static const Map<String, ({double lat, double lng, String address})>
      _verifiedHospitalCoords = {
    'hosp_1': (
      lat: 24.08647,
      lng: 32.90747,
      address: 'شارع كسر الحجر، طريق المطار، أسوان',
    ),
    'hosp_2': (
      lat: 24.10346,
      lng: 32.92538,
      address: 'حي الصداقة الجديدة، أسوان',
    ),
    'hosp_3': (
      lat: 24.06260,
      lng: 32.88477,
      address: 'شارع التأمين الصحي، نجع المحطة، طريق السادات، أسوان',
    ),
    'hosp_4': (
      lat: 24.48484,
      lng: 32.94877,
      address: 'منطقة السبعين، طريق القاهرة - أسوان، كوم أمبو',
    ),
    'hosp_5': (
      lat: 24.41189,
      lng: 32.92929,
      address: 'الطريق الزراعي الرئيسي، مدينة دراو، أسوان',
    ),
    'hosp_6': (
      lat: 24.07614,
      lng: 32.89314,
      address: 'طريق السادات، بجوار المسلة الناقصة، أسوان',
    ),
  };

  static Future<void> _migrateHospitalCoordsIfNeeded({
    required SettingsRepository settings,
    required HospitalRepository hospitals,
  }) async {
    if (settings.getString(_coordsMigrationKey) == 'true') return;
    for (final entry in _verifiedHospitalCoords.entries) {
      final existing = await hospitals.getHospitalById(entry.key);
      if (existing != null) {
        await hospitals.saveHospital(
          existing.copyWith(
            latitude: entry.value.lat,
            longitude: entry.value.lng,
            address: entry.value.address,
          ),
        );
      }
    }
    await settings.setString(_coordsMigrationKey, 'true');
  }

  static Future<void> ensureSeeded({
    required SettingsRepository settings,
    required UserRepository users,
    required HospitalRepository hospitals,
    required BloodRequestRepository requests,
    required DonationRepository donations,
    required NotificationRepository notifications,
  }) async {
    if (settings.isSeeded()) {
      await _migrateHospitalCoordsIfNeeded(
        settings: settings,
        hospitals: hospitals,
      );
      return;
    }

    final now = DateTime.now();

    // 1. Hospitals in Aswan (6 hospitals with verified GPS coordinates)
    final seedHospitals = <HospitalModel>[
      const HospitalModel(
        id: 'hosp_1',
        name: 'مستشفى أسوان الجامعي',
        address: 'شارع كسر الحجر، طريق المطار، أسوان',
        latitude: 24.08647,
        longitude: 32.90747,
        phone: '0972304500',
        workingHours: 'متاح بنك دم 24 ساعة',
        has24hBank: true,
        stock: {
          'O-': 2,
          'B+': 14,
          'O+': 52,
          'A+': 38,
          'A-': 8,
          'B-': 4,
          'AB+': 10,
          'AB-': 3,
        },
        stockStatus: 'مستقر',
        stockPercent: 78,
        distanceKm: 2.4,
        isVerified: true,
        urgentBloodTypes: ['O-'],
        requiredUnits: 3,
      ),
      const HospitalModel(
        id: 'hosp_2',
        name: 'مستشفى أسوان التخصصي (الصداقة)',
        address: 'حي الصداقة الجديدة، أسوان',
        latitude: 24.10346,
        longitude: 32.92538,
        phone: '0972451200',
        workingHours: 'متاح بنك دم 24 ساعة',
        has24hBank: true,
        stock: {
          'O+': 22,
          'B-': 1,
          'A-': 6,
          'AB+': 11,
          'A+': 15,
          'O-': 3,
          'B+': 9,
          'AB-': 2,
        },
        stockStatus: 'متوسط',
        stockPercent: 51,
        distanceKm: 4.1,
        isVerified: true,
        urgentBloodTypes: ['A+'],
        requiredUnits: 2,
      ),
      const HospitalModel(
        id: 'hosp_3',
        name: 'مستشفى التأمين الصحي',
        address: 'شارع التأمين الصحي، نجع المحطة، طريق السادات، أسوان',
        latitude: 24.06260,
        longitude: 32.88477,
        phone: '0972315600',
        workingHours: 'متاح بنك دم 24 ساعة',
        has24hBank: true,
        stock: {
          'A+': 19,
          'O+': 24,
          'B+': 12,
          'B-': 3,
          'O-': 4,
          'A-': 5,
          'AB+': 7,
          'AB-': 2,
        },
        stockStatus: 'متوسط',
        stockPercent: 58,
        distanceKm: 3.0,
        isVerified: true,
        urgentBloodTypes: ['B-'],
        requiredUnits: 2,
      ),
      const HospitalModel(
        id: 'hosp_4',
        name: 'مستشفى كوم أمبو المركزي',
        address: 'منطقة السبعين، طريق القاهرة - أسوان، كوم أمبو',
        latitude: 24.48484,
        longitude: 32.94877,
        phone: '0973710200',
        workingHours: 'عمل مستمر 24 ساعة',
        has24hBank: true,
        stock: {
          'A+': 12,
          'O+': 18,
          'B+': 10,
          'O-': 2,
          'A-': 3,
          'B-': 2,
          'AB+': 4,
          'AB-': 1,
        },
        stockStatus: 'متوسط',
        stockPercent: 48,
        distanceKm: 42.0,
        isVerified: true,
        urgentBloodTypes: ['A+'],
        requiredUnits: 4,
      ),
      const HospitalModel(
        id: 'hosp_5',
        name: 'مستشفى دراو المركزي',
        address: 'الطريق الزراعي الرئيسي، مدينة دراو، أسوان',
        latitude: 24.41189,
        longitude: 32.92929,
        phone: '0973510400',
        workingHours: '8:00 ص - 10:00 م',
        has24hBank: false,
        stock: {
          'A+': 14,
          'O+': 20,
          'B+': 8,
          'O-': 3,
          'A-': 4,
          'B-': 2,
          'AB+': 5,
          'AB-': 1,
        },
        stockStatus: 'متوسط',
        stockPercent: 55,
        distanceKm: 18.0,
        isVerified: true,
        urgentBloodTypes: [],
        requiredUnits: 0,
      ),
      const HospitalModel(
        id: 'hosp_6',
        name: 'بنك دم مستشفى الحميات',
        address: 'طريق السادات، بجوار المسلة الناقصة، أسوان',
        latitude: 24.07614,
        longitude: 32.89314,
        phone: '0972321100',
        workingHours: 'متاح بنك دم 24 ساعة',
        has24hBank: true,
        stock: {
          'A+': 5,
          'O+': 8,
          'B-': 1,
          'O-': 0,
          'A-': 2,
          'B+': 4,
          'AB+': 3,
          'AB-': 0,
        },
        stockStatus: 'حرج',
        stockPercent: 29,
        distanceKm: 3.6,
        isVerified: true,
        urgentBloodTypes: ['O-', 'B-'],
        requiredUnits: 3,
      ),
    ];

    for (final hospital in seedHospitals) {
      await hospitals.saveHospital(hospital);
    }

    // 2. Users (Demo donor, Admin, Pending staff, and Aswan donors across all types)
    UserModel buildUser({
      required String id,
      required String name,
      required String phone,
      required String password,
      String role = 'donor',
      required String bloodType,
      required String city,
      required String area,
      int age = 27,
      double weightKg = 74.0,
      DateTime? lastDonationDate,
      bool isAvailable = true,
      bool isVerified = true,
      String staffApprovalStatus = 'none',
      String staffTitle = '',
      String staffLicense = '',
      String staffHospital = '',
      double distanceKm = 2.0,
    }) {
      final salt = PasswordHasher.generateSalt();
      final hash = PasswordHasher.hash(password, salt);
      return UserModel(
        id: id,
        name: name,
        phone: phone,
        passwordHash: hash,
        passwordSalt: salt,
        role: role,
        bloodType: bloodType,
        city: city,
        area: area,
        age: age,
        weightKg: weightKg,
        lastDonationDate: lastDonationDate,
        isAvailable: isAvailable,
        isVerified: isVerified,
        staffApprovalStatus: staffApprovalStatus,
        staffTitle: staffTitle,
        staffLicense: staffLicense,
        staffHospital: staffHospital,
        distanceKm: distanceKm,
        createdAt: now.subtract(const Duration(days: 30)),
      );
    }

    final seedUsers = <UserModel>[
      buildUser(
        id: 'user_demo_1',
        name: 'أحمد مصطفى التوني',
        phone: '01012345678',
        password: '12345678',
        bloodType: 'O-',
        city: 'مدينة أسوان',
        area: 'طريق السادات',
        age: 26,
        weightKg: 74.0,
        lastDonationDate: DateTime(2024, 1, 15),
        isAvailable: true,
        isVerified: true,
        distanceKm: 1.5,
      ),
      buildUser(
        id: 'user_admin_1',
        name: 'د. طارق محمود إدارة',
        phone: '01000000000',
        password: 'admin1234',
        role: 'admin',
        bloodType: 'O+',
        city: 'مدينة أسوان',
        area: 'طريق السادات',
        age: 38,
        weightKg: 80.0,
        isAvailable: false,
        isVerified: true,
        staffApprovalStatus: 'approved',
        staffTitle: 'مدير مركز بنوك الدم الإقليمي',
        staffHospital: 'بنك الدم الإقليمي بأسوان',
        distanceKm: 1.0,
      ),
      buildUser(
        id: 'user_staff_pending_1',
        name: 'د. هاني عبد الرحيم',
        phone: '01055566677',
        password: '12345678',
        bloodType: 'A+',
        city: 'دراو',
        area: 'دراو',
        age: 34,
        weightKg: 78.0,
        lastDonationDate: now.subtract(const Duration(days: 150)),
        isAvailable: true,
        isVerified: false,
        staffApprovalStatus: 'pending',
        staffTitle: 'نائب جراحة العظام',
        staffLicense: 'نقابة الأطباء #84102',
        staffHospital: 'مستشفى دراو المركزي',
        distanceKm: 16.0,
      ),
      buildUser(
        id: 'donor_1',
        name: 'محمود كامل عبد الرحمن',
        phone: '01098765432',
        password: '12345678',
        bloodType: 'O-',
        city: 'مدينة أسوان',
        area: 'منطقة أطلس',
        age: 29,
        weightKg: 76.0,
        lastDonationDate: now.subtract(const Duration(days: 120)),
        distanceKm: 1.8,
      ),
      buildUser(
        id: 'donor_2',
        name: 'عمر حسن عبد الله',
        phone: '01011223344',
        password: '12345678',
        bloodType: 'O-',
        city: 'دراو',
        area: 'دراو',
        age: 31,
        weightKg: 79.0,
        lastDonationDate: now.subtract(const Duration(days: 180)),
        distanceKm: 14.0,
      ),
      buildUser(
        id: 'donor_3',
        name: 'أمل سيد علي',
        phone: '01123456789',
        password: '12345678',
        bloodType: 'A+',
        city: 'مدينة أسوان',
        area: 'طريق السادات',
        age: 25,
        weightKg: 62.0,
        lastDonationDate: now.subtract(const Duration(days: 150)),
        distanceKm: 2.4,
      ),
      buildUser(
        id: 'donor_4',
        name: 'يوسف مصطفى النوبي',
        phone: '01234567890',
        password: '12345678',
        bloodType: 'B+',
        city: 'كوم أمبو',
        area: 'كوم أمبو',
        age: 28,
        weightKg: 75.0,
        lastDonationDate: now.subtract(const Duration(days: 130)),
        distanceKm: 40.0,
      ),
      buildUser(
        id: 'donor_5',
        name: 'رامي قاسم حسن',
        phone: '01077889900',
        password: '12345678',
        bloodType: 'A-',
        city: 'نصر النوبة',
        area: 'نصر النوبة',
        age: 32,
        weightKg: 82.0,
        lastDonationDate: now.subtract(const Duration(days: 200)),
        distanceKm: 45.0,
      ),
      buildUser(
        id: 'donor_6',
        name: 'مروان زكريا محمد',
        phone: '01555443322',
        password: '12345678',
        bloodType: 'B-',
        city: 'إدفو',
        area: 'إدفو',
        age: 30,
        weightKg: 77.0,
        lastDonationDate: now.subtract(const Duration(days: 210)),
        distanceKm: 105.0,
      ),
      buildUser(
        id: 'donor_7',
        name: 'سيف رجب إبراهيم',
        phone: '01144556677',
        password: '12345678',
        bloodType: 'AB+',
        city: 'المحمودية',
        area: 'المحمودية',
        age: 24,
        weightKg: 71.0,
        lastDonationDate: now.subtract(const Duration(days: 140)),
        distanceKm: 3.1,
      ),
      buildUser(
        id: 'donor_8',
        name: 'كريم صالح أحمد',
        phone: '01288990011',
        password: '12345678',
        bloodType: 'AB-',
        city: 'مدينة أسوان',
        area: 'منطقة أطلس',
        age: 27,
        weightKg: 73.0,
        lastDonationDate: now.subtract(const Duration(days: 365)),
        distanceKm: 2.7,
      ),
      buildUser(
        id: 'donor_9',
        name: 'فادي ناصر محمود',
        phone: '01033445566',
        password: '12345678',
        bloodType: 'O+',
        city: 'مدينة أسوان',
        area: 'طريق السادات',
        age: 28,
        weightKg: 81.0,
        lastDonationDate: now.subtract(const Duration(days: 100)),
        distanceKm: 1.2,
      ),
    ];

    for (final user in seedUsers) {
      await users.createUser(user);
    }

    // 3. Blood Requests (Active University O-, Active Specialist A+, Pending Kom Ombo A+)
    final seedRequests = <BloodRequestModel>[
      BloodRequestModel(
        id: 'req_1',
        hospitalId: 'hosp_1',
        hospitalName: 'مستشفى أسوان الجامعي',
        bloodType: 'O-',
        unitsRequired: 3,
        urgency: 'critical',
        contactName: 'د. أحمد ناصر',
        contactPhone: '0972304500',
        notes: 'حالة حادث سير حرجة تتطلب تدخلاً جراحياً عاجلاً الآن',
        createdBy: 'user_admin_1',
        status: 'active',
        createdAt: now.subtract(const Duration(minutes: 15)),
        expiresAt: now.add(const Duration(minutes: 42)),
        locationAddress: 'شارع كسر الحجر، أسوان',
        department: 'قسم الطوارئ والجراحة العامة',
        doctorName: 'د. أحمد ناصر',
        patientRoom: 'عناية مركزة - سرير 12',
        distanceKm: 2.4,
      ),
      BloodRequestModel(
        id: 'req_2',
        hospitalId: 'hosp_2',
        hospitalName: 'مستشفى أسوان التخصصي (الصداقة)',
        bloodType: 'A+',
        unitsRequired: 2,
        urgency: 'urgent',
        contactName: 'د. محمد كامل',
        contactPhone: '0972451200',
        notes: 'مطلوب وحدات دم لقسم العمليات الجراحية خلال 24 ساعة.',
        createdBy: 'user_admin_1',
        status: 'active',
        createdAt: now.subtract(const Duration(minutes: 40)),
        expiresAt: now.add(const Duration(hours: 23)),
        locationAddress: 'حي الصداقة الجديدة، أسوان',
        department: 'قسم العمليات الجراحية',
        doctorName: 'د. محمد كامل',
        patientRoom: 'قسم العمليات - غرفة 4',
        distanceKm: 4.1,
      ),
      BloodRequestModel(
        id: 'req_3',
        hospitalId: 'hosp_4',
        hospitalName: 'مستشفى كوم أمبو المركزي',
        bloodType: 'A+',
        unitsRequired: 4,
        urgency: 'critical',
        contactName: 'د. إبراهيم خليل',
        contactPhone: '0973710200',
        notes: 'حادث تصادم طريق زراعي - نزيف حاد',
        createdBy: 'user_staff_pending_1',
        status: 'pending',
        createdAt: now.subtract(const Duration(minutes: 8)),
        expiresAt: now.add(const Duration(hours: 3)),
        locationAddress: 'كوم أمبو - 42 كم من أسوان',
        department: 'قسم الطوارئ والجراحة',
        doctorName: 'د. إبراهيم خليل',
        patientRoom: 'غرفة الطوارئ 2',
        distanceKm: 42.0,
      ),
    ];

    for (final request in seedRequests) {
      await requests.createRequest(request);
    }

    // 4. Donations:
    // - 1 confirmed donation for req_1 (so req_1 shows 1 of 3 collected while demo user can still respond)
    // - 2 historical completed donations for demo user (matching _5 screenshot)
    final seedDonations = <DonationModel>[
      DonationModel(
        id: 'don_req1_seed',
        requestId: 'req_1',
        donorId: 'donor_1',
        status: 'confirmed',
        verificationCode: 'ASW-DONOR-8941',
        hospitalName: 'مستشفى أسوان الجامعي',
        department: 'قسم الطوارئ والجراحة العامة',
        donationType: 'دم كامل (450 مل)',
        createdAt: now.subtract(const Duration(minutes: 10)),
      ),
      DonationModel(
        id: 'don_hist_1',
        requestId: '',
        donorId: 'user_demo_1',
        status: 'completed',
        verificationCode: 'ASW-DONOR-1001',
        hospitalName: 'مستشفى أسوان الجامعي',
        department: 'قسم بنك الدم الإقليمي • وحدة رقم 4',
        donationType: 'دم كامل (450 مل)',
        createdAt: DateTime(2024, 1, 15),
      ),
      DonationModel(
        id: 'don_hist_2',
        requestId: '',
        donorId: 'user_demo_1',
        status: 'completed',
        verificationCode: 'ASW-DONOR-1002',
        hospitalName: 'مستشفى الصداقة التخصصي',
        department: 'حملة التبرع الميدانية • كورنيش النيل',
        donationType: 'صفائح دموية',
        createdAt: DateTime(2023, 10, 10),
      ),
    ];

    for (final donation in seedDonations) {
      await donations.createDonation(donation);
    }

    // 5. Notifications for demo donor (the 4 types shown in _9)
    final seedNotifications = <NotificationModel>[
      NotificationModel(
        id: 'notif_1',
        userId: 'user_demo_1',
        type: 'criticalRequest',
        title: 'نداء دم عاجل يطابق فصيلتك (O-) بمستشفى أسوان الجامعي!',
        body:
            'حالة حرجة بحاجة إلى 3 أكياس دم O- في طوارئ الجراحة. أنت متبرع مؤهل ويبعد المستشفى عنك 2.4 كم فقط.',
        isRead: false,
        relatedRequestId: 'req_1',
        hospitalName: 'مستشفى أسوان الجامعي',
        distanceText: '2.4 كم',
        createdAt: now.subtract(const Duration(minutes: 10)),
      ),
      NotificationModel(
        id: 'notif_2',
        userId: 'user_demo_1',
        type: 'thanks',
        title: 'شكراً لك! تم استخدام تبرعك السابق بنجاح',
        body:
            'تبرعك الأخير ساهم في إنقاذ حياة مريض في قسم الأطفال بمستشفى الصداقة التخصصي بأسوان. جهودك تصنع فارقاً حقيقياً.',
        isRead: true,
        hospitalName: 'مستشفى الصداقة التخصصي',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      NotificationModel(
        id: 'notif_3',
        userId: 'user_demo_1',
        type: 'medicalUpdate',
        title: 'أصبحت مؤهلاً للتبرع مجدداً اليوم!',
        body:
            'مرت 90 يوماً على آخر تبرع، يمكنك الآن المساعدة وتجديد نشاط دورتك الدموية والحفاظ على صحة شرايينك.',
        isRead: true,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      NotificationModel(
        id: 'notif_4',
        userId: 'user_demo_1',
        type: 'fieldCampaign',
        title: 'حافلة بنك الدم الإقليمي أمام حديقة فريال',
        body:
            'بنك الدم الإقليمي بأسوان متواجد اليوم بكورنيش النيل أمام حديقة فريال من 4:00 عصراً إلى 10:00 مساءً لاستقبال المتبرعين.',
        isRead: true,
        hospitalName: 'حديقة فريال، طريق الكورنيش',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
    ];

    await notifications.createNotifications(seedNotifications);
    await settings.setSeeded(true);
    await settings.setString(_coordsMigrationKey, 'true');
  }
}
