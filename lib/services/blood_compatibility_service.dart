import '../core/constants.dart';

/// Immutable blood type compatibility metadata.
class BloodCompatibilityInfo {
  final String type;
  final String role;
  final String description;
  final List<String> canGive;
  final List<String> canReceive;

  const BloodCompatibilityInfo({
    required this.type,
    required this.role,
    required this.description,
    required this.canGive,
    required this.canReceive,
  });
}

/// Centralized medical reference data for blood type compatibility.
class BloodCompatibilityService {
  BloodCompatibilityService._();

  static const Map<String, BloodCompatibilityInfo> data = {
    'O-': BloodCompatibilityInfo(
      type: 'O-',
      role: 'المتبرع العام الشامل',
      description: 'أثمن فصيلة في غرف الطوارئ وعمليات الحوادث بأسوان.',
      canGive: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
      canReceive: ['O-'],
    ),
    'O+': BloodCompatibilityInfo(
      type: 'O+',
      role: 'الفصيلة الأكثر انتشاراً',
      description: 'تغذي الغالبية العظمى من المرضى حاملي عامل ريسوس الموجب.',
      canGive: ['O+', 'A+', 'B+', 'AB+'],
      canReceive: ['O+', 'O-'],
    ),
    'A-': BloodCompatibilityInfo(
      type: 'A-',
      role: 'فصيلة نادرة وعالية الأهمية',
      description: 'مطلوبة بانتظام في أقسام الأورام وجراحات القلب.',
      canGive: ['A+', 'A-', 'AB+', 'AB-'],
      canReceive: ['A-', 'O-'],
    ),
    'A+': BloodCompatibilityInfo(
      type: 'A+',
      role: 'فصيلة شائعة ومؤثرة',
      description: 'تغطي حاجة نسبة كبيرة من مرضى الجراحة والباطنة.',
      canGive: ['A+', 'AB+'],
      canReceive: ['A+', 'A-', 'O+', 'O-'],
    ),
    'B-': BloodCompatibilityInfo(
      type: 'B-',
      role: 'فصيلة عاجلة ونادرة',
      description: 'تحتاج لمتابعة مستمرة بمخزون بنوك الدم بأسوان.',
      canGive: ['B+', 'B-', 'AB+', 'AB-'],
      canReceive: ['B-', 'O-'],
    ),
    'B+': BloodCompatibilityInfo(
      type: 'B+',
      role: 'فصيلة هامة للجراحات',
      description: 'تُستخدم بكثرة في عمليات الطوارئ والباطنة.',
      canGive: ['B+', 'AB+'],
      canReceive: ['B+', 'B-', 'O+', 'O-'],
    ),
    'AB-': BloodCompatibilityInfo(
      type: 'AB-',
      role: 'أندر فصيلة دم',
      description: 'من أندر الفصائل ويتم التنسيق الفوري لمسجليها عند الطلب.',
      canGive: ['AB+', 'AB-'],
      canReceive: ['AB-', 'A-', 'B-', 'O-'],
    ),
    'AB+': BloodCompatibilityInfo(
      type: 'AB+',
      role: 'المستقبل العام الشامل',
      description: 'يمكن لصاحب هذه الفصيلة استقبال الدم من جميع الفصائل الأخرى.',
      canGive: ['AB+'],
      canReceive: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
    ),
  };

  static BloodCompatibilityInfo infoFor(String bloodType) {
    return data[bloodType] ?? data['O-']!;
  }

  static bool canDonate(String donor, String recipient) {
    final info = data[donor];
    if (info == null) return false;
    return info.canGive.contains(recipient);
  }

  static List<String> get orderedTypes => AppConstants.bloodTypes;
}
