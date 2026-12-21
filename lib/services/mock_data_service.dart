import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/donor_model.dart';
import '../models/hospital_model.dart';
import '../models/blood_request_model.dart';
import '../models/notification_model.dart';

class MockDataService extends ChangeNotifier {
  UserModel _currentUser = UserModel(
    id: 'user_1',
    name: 'أحمد مصطفى التوني',
    email: 'ahmed.touni@example.com',
    phone: '01012345678',
    bloodType: 'O-',
    city: 'مدينة أسوان',
    area: 'طريق السادات',
    isAvailable: true,
    isVerified: true,
    lastDonationDate: DateTime(2024, 1, 15),
    role: 'donor',
    chronicDiseases: const ['لا يوجد'],
    weightKg: 74.0,
    createdAt: DateTime(2023, 10, 1),
  );

  final List<DonorModel> _donors = [
    DonorModel(
      id: 'donor_1',
      name: 'محمود عبد الرحمن',
      bloodType: 'O-',
      city: 'مدينة أسوان',
      neighborhood: 'حي أطلس',
      phone: '01098765432',
      distanceKm: 1.2,
      isAvailable: true,
      lastDonationDate: '10 ديسمبر 2023',
      responseRatePercentage: 95,
    ),
    DonorModel(
      id: 'donor_2',
      name: 'سارة علي السيد',
      bloodType: 'A+',
      city: 'مدينة أسوان',
      neighborhood: 'المحمودية',
      phone: '01123456789',
      distanceKm: 2.8,
      isAvailable: true,
      lastDonationDate: '01 نوفمبر 2023',
      responseRatePercentage: 90,
    ),
    DonorModel(
      id: 'donor_3',
      name: 'عمر خالد منصور',
      bloodType: 'B+',
      city: 'كوم أمبو',
      neighborhood: 'وسط البلد',
      phone: '01234567890',
      distanceKm: 14.0,
      isAvailable: true,
      lastDonationDate: '20 أكتوبر 2023',
      responseRatePercentage: 88,
    ),
    DonorModel(
      id: 'donor_4',
      name: 'ياسر حسن عبد الله',
      bloodType: 'AB-',
      city: 'دراو',
      neighborhood: 'حي الشيخ هارون',
      phone: '01011223344',
      distanceKm: 18.0,
      isAvailable: true,
      lastDonationDate: '05 سبتمبر 2023',
      responseRatePercentage: 92,
    ),
    DonorModel(
      id: 'donor_5',
      name: 'مريم إبراهيم أحمد',
      bloodType: 'O+',
      city: 'مدينة أسوان',
      neighborhood: 'طريق السادات',
      phone: '01555443322',
      distanceKm: 3.5,
      isAvailable: false,
      lastDonationDate: '28 فبراير 2024',
      responseRatePercentage: 80,
    ),
    DonorModel(
      id: 'donor_6',
      name: 'خالد مصطفى النوبي',
      bloodType: 'A-',
      city: 'نصر النوبة',
      neighborhood: 'عنيبة',
      phone: '01077889900',
      distanceKm: 25.0,
      isAvailable: true,
      lastDonationDate: '12 يناير 2024',
      responseRatePercentage: 85,
    ),
  ];

  final List<HospitalModel> _hospitals = [
    HospitalModel(
      id: 'hosp_1',
      name: 'مستشفى أسوان الجامعي',
      address: 'طريق المطار، مدينة أسوان',
      phone: '0972304500',
      latitude: 24.0889,
      longitude: 32.8997,
      urgentBloodTypes: ['O-', 'A+', 'B-'],
      requiredUnits: 5,
      distanceKm: 2.4,
      isVerified: true,
      workingHours: 'عمل مستمر 24 ساعة',
    ),
    HospitalModel(
      id: 'hosp_2',
      name: 'مستشفى أسوان التخصصي (الصداقة)',
      address: 'الصداقة الجديدة، أسوان',
      phone: '0972451200',
      latitude: 24.0678,
      longitude: 32.9123,
      urgentBloodTypes: ['AB-', 'O+'],
      requiredUnits: 3,
      distanceKm: 4.1,
      isVerified: true,
      workingHours: 'عمل مستمر 24 ساعة',
    ),
    HospitalModel(
      id: 'hosp_3',
      name: 'مستشفى التأمين الصحي أسوان',
      address: 'حي شرق، مدينة أسوان',
      phone: '0972315600',
      latitude: 24.0945,
      longitude: 32.9050,
      urgentBloodTypes: ['B+'],
      requiredUnits: 2,
      distanceKm: 3.0,
      isVerified: true,
      workingHours: 'عمل مستمر 24 ساعة',
    ),
    HospitalModel(
      id: 'hosp_4',
      name: 'مستشفى كوم أمبو المركزي',
      address: 'شارع المستشفى، كوم أمبو',
      phone: '0973710200',
      latitude: 24.4756,
      longitude: 32.9472,
      urgentBloodTypes: ['O-'],
      requiredUnits: 4,
      distanceKm: 15.2,
      isVerified: true,
      workingHours: 'عمل مستمر 24 ساعة',
    ),
    HospitalModel(
      id: 'hosp_5',
      name: 'مستشفى حورس العام (إدفو)',
      address: 'مدينة إدفو، أسوان',
      phone: '0974700300',
      latitude: 24.9780,
      longitude: 32.8750,
      urgentBloodTypes: ['A-'],
      requiredUnits: 2,
      distanceKm: 85.0,
      isVerified: true,
      workingHours: 'عمل مستمر 24 ساعة',
    ),
  ];

  final List<BloodRequestModel> _bloodRequests = [
    BloodRequestModel(
      id: 'req_1',
      hospitalId: 'hosp_1',
      hospitalName: 'مستشفى أسوان الجامعي',
      bloodType: 'O-',
      unitsRequired: 2,
      unitsCollected: 0,
      urgency: 'critical',
      locationAddress: 'طوارئ الجراحة العامة - الدور الأرضي',
      contactName: 'د. أحمد ناصر',
      contactPhone: '01012345678',
      notes: 'حالة حادث سير حرجة بحاجة ماسة لدم O- قبل إجراء العملية الطارئة.',
      createdBy: 'user_admin_1',
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
      expiresAt: DateTime.now().add(const Duration(hours: 4)),
      doctorName: 'د. أحمد ناصر',
      patientRoom: 'غرفة العناية المركزة (3)',
      distanceKm: 2.4,
    ),
    BloodRequestModel(
      id: 'req_2',
      hospitalId: 'hosp_2',
      hospitalName: 'مستشفى أسوان التخصصي (الصداقة)',
      bloodType: 'A+',
      unitsRequired: 3,
      unitsCollected: 1,
      urgency: 'urgent',
      locationAddress: 'قسم الباطنة - العناية المتوسطة',
      contactName: 'د. محمد كامل',
      contactPhone: '01198765432',
      notes: 'مطلوب صفائح دموية A+ لمريضة أورام تتابع بالمركز.',
      createdBy: 'user_admin_1',
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      expiresAt: DateTime.now().add(const Duration(hours: 22)),
      doctorName: 'د. محمد كامل',
      patientRoom: 'غرفة 104',
      distanceKm: 4.1,
    ),
    BloodRequestModel(
      id: 'req_3',
      hospitalId: 'hosp_4',
      hospitalName: 'مستشفى كوم أمبو المركزي',
      bloodType: 'B-',
      unitsRequired: 4,
      unitsCollected: 2,
      urgency: 'critical',
      locationAddress: 'قسم الطوارئ والاستقبال',
      contactName: 'د. إبراهيم خليل',
      contactPhone: '01222334455',
      notes: 'نزيف حاد طارئ - يحتاج متبرعين بشكل فوري.',
      createdBy: 'user_admin_1',
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      expiresAt: DateTime.now().add(const Duration(hours: 2)),
      doctorName: 'د. إبراهيم خليل',
      patientRoom: 'غرفة الطوارئ 2',
      distanceKm: 15.2,
    ),
  ];

  List<NotificationModel> _notifications = [
    NotificationModel(
      id: 'notif_1',
      userId: 'user_1',
      title: '🚨 نداء دم عاجل يطابق فصيلتك (O-)',
      body: 'حالة حرجة بحاجة إلى كيسين دم O- في طوارئ الجراحة بمستشفى أسوان الجامعي (2.4 كم).',
      createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
      type: 'criticalRequest',
      isRead: false,
      relatedRequestId: 'req_1',
      hospitalName: 'مستشفى أسوان الجامعي',
      distanceText: '2.4 كم',
    ),
    NotificationModel(
      id: 'notif_2',
      userId: 'user_1',
      title: '❤️ شكراً لك! تبرعك ساهم في إنقاذ حياة',
      body: 'تبرعك الأخير ساهم في إنقاذ حياة مريض في قسم الأطفال بمستشفى الصداقة التخصصي بأسوان.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      type: 'thanks',
      isRead: true,
      hospitalName: 'مستشفى الصداقة التخصصي',
    ),
    NotificationModel(
      id: 'notif_3',
      userId: 'user_1',
      title: '📅 تذكير بموعد التبرع القادم',
      body: 'لقد مضى 90 يوماً على تبرعك الأخير. يمكنك الآن إعادة التبرع ومساعدة المرضى بأسوان.',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      type: 'medicalUpdate',
      isRead: true,
    ),
  ];

  // Getters
  UserModel get currentUser => _currentUser;
  List<DonorModel> get donors => List.unmodifiable(_donors);
  List<HospitalModel> get hospitals => List.unmodifiable(_hospitals);
  List<BloodRequestModel> get bloodRequests => List.unmodifiable(_bloodRequests);
  List<NotificationModel> get notifications => List.unmodifiable(_notifications);

  int get unreadNotificationsCount => _notifications.where((n) => !n.isRead).length;

  // Actions
  void toggleUserAvailability(bool isAvailable) {
    _currentUser = _currentUser.copyWith(isAvailable: isAvailable);
    notifyListeners();
  }

  void updateUserProfile(UserModel updatedUser) {
    _currentUser = updatedUser;
    notifyListeners();
  }

  void addBloodRequest(BloodRequestModel request) {
    _bloodRequests.insert(0, request);
    // Add corresponding notification
    _notifications.insert(
      0,
      NotificationModel(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        userId: _currentUser.id,
        title: '🚨 نداء جديد (${request.bloodType})',
        body: 'تم إضافة طلب دم جديد بمستشفى ${request.hospitalName}.',
        createdAt: DateTime.now(),
        type: 'criticalRequest',
        isRead: false,
        relatedRequestId: request.id,
        hospitalName: request.hospitalName,
      ),
    );
    notifyListeners();
  }

  void markNotificationAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllNotificationsAsRead() {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  BloodRequestModel? getRequestById(String id) {
    try {
      return _bloodRequests.firstWhere((req) => req.id == id);
    } catch (_) {
      return null;
    }
  }
}
