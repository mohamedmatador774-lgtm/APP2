import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants.dart';
import '../../widgets/blood_type_chip.dart';
import '../../widgets/primary_button.dart';

class _BloodInfo {
  final String role;
  final String desc;
  final List<String> canGive;
  final List<String> canReceive;

  const _BloodInfo({
    required this.role,
    required this.desc,
    required this.canGive,
    required this.canReceive,
  });
}

class CompatibilityScreen extends StatefulWidget {
  const CompatibilityScreen({super.key});

  @override
  State<CompatibilityScreen> createState() => _CompatibilityScreenState();
}

class _CompatibilityScreenState extends State<CompatibilityScreen> {
  String _selectedType = 'O-';

  // Strongly typed compatibility data mapping
  final Map<String, _BloodInfo> _compatibilityData = {
    'O-': const _BloodInfo(
      role: 'المتبرع العام الشامل',
      desc: 'أثمن فصيلة في غرف الطوارئ وعمليات الحوادث بأسوان.',
      canGive: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
      canReceive: ['O-'],
    ),
    'O+': const _BloodInfo(
      role: 'الفصيلة الأكثر انتشاراً',
      desc: 'تغذي الغالبية العظمى من المرضى حاملي عامل ريسوس الموجب.',
      canGive: ['O+', 'A+', 'B+', 'AB+'],
      canReceive: ['O+', 'O-'],
    ),
    'A-': const _BloodInfo(
      role: 'فصيلة نادرة وعالية الأهمية',
      desc: 'مطلوبة بانتظام في أقسام الأورام وجراحات القلب.',
      canGive: ['A+', 'A-', 'AB+', 'AB-'],
      canReceive: ['A-', 'O-'],
    ),
    'A+': const _BloodInfo(
      role: 'فصيلة شائعة ومؤثرة',
      desc: 'تغطي حاجة نسبة كبيرة من مرضى الجراحة والباطنة.',
      canGive: ['A+', 'AB+'],
      canReceive: ['A+', 'A-', 'O+', 'O-'],
    ),
    'B-': const _BloodInfo(
      role: 'فصيلة عاجلة ونادرة',
      desc: 'تحتاج لمتابعة مستمرة بمخزون بنوك الدم بأسوان.',
      canGive: ['B+', 'B-', 'AB+', 'AB-'],
      canReceive: ['B-', 'O-'],
    ),
    'B+': const _BloodInfo(
      role: 'فصيلة هامة للجراحات',
      desc: 'تُستخدم بكثرة في عمليات الطوارئ والباطنة.',
      canGive: ['B+', 'AB+'],
      canReceive: ['B+', 'B-', 'O+', 'O-'],
    ),
    'AB-': const _BloodInfo(
      role: 'أندر فصيلة دم',
      desc: 'من أندر الفصائل ويتم التنسيق الفوري لمسجليها عند الطلب.',
      canGive: ['AB+', 'AB-'],
      canReceive: ['AB-', 'A-', 'B-', 'O-'],
    ),
    'AB+': const _BloodInfo(
      role: 'المستقبل العام الشامل',
      desc: 'يمكن لصاحب هذه الفصيلة استقبال الدم من جميع الفصائل الأخرى.',
      canGive: ['AB+'],
      canReceive: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
    ),
  };

  bool _canDonate(String donor, String recipient) {
    final info = _compatibilityData[donor];
    if (info == null) return false;
    return info.canGive.contains(recipient);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Safe lookup with fallback to O-
    final currentData = _compatibilityData[_selectedType] ?? _compatibilityData['O-']!;
    final canGive = currentData.canGive;
    final canReceive = currentData.canReceive;

    return Scaffold(
      appBar: AppBar(
        title: const Text('دليل توافق فصائل الدم'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.water_drop_rounded, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'كيف يعمل توافق فصائل الدم؟',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'يعتمد التوافق على وجود المستضدات وعامل ريسوس (+/-). حدد فصيلتك بالأسفل لمعرفة لمن تمنح ومن أين تستقبل عند الطوارئ.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Quick Selector Chips
            Text(
              'اختر فصيلة الدم للتحليل:',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.bloodTypes.map((type) {
                final isSelected = _selectedType == type;
                return BloodTypeChip(
                  bloodType: type,
                  isSelected: isSelected,
                  onTap: () {
                    setState(() {
                      _selectedType = type;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Prominent Featured Card for Selected Type
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withAlpha(100),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(20),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Card Header
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            _selectedType,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'فصيلة $_selectedType',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryContainer,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      currentData.role,
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              currentData.desc,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Split Compatibility Badges
                  Row(
                    children: [
                      // Can Give To
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurfaceContainer : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.volunteer_activism_rounded, color: AppColors.primary, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    'تمنح لـ:',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                children: canGive.map((t) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryContainer,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      t,
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Can Receive From
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurfaceContainer : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.healing_rounded, color: AppColors.success, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    'تستقبل من:',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                children: canReceive.map((t) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.successContainer,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      t,
                                      style: const TextStyle(
                                        color: AppColors.success,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      text: 'اطلب تبرع لهذه الفصيلة الآن',
                      icon: Icons.add_alert_rounded,
                      height: 42,
                      onPressed: () {
                        context.push('/create-request');
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Comprehensive Medical Compatibility Matrix Table
            Text(
              'جدول التوافق الشامل (المصفوفة الطبية)',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'العمود الرأسي: المتبرع • الصف الأفقي: المستقبل',
              style: theme.textTheme.labelMedium?.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 10),

            // 100% Robust Horizontally Scrollable Matrix Grid with explicit height (340)
            SizedBox(
              height: 340,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 420,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.border,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header Row
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurfaceContainer : AppColors.surfaceVariant,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 70,
                                child: Text('المتبرع/المستقبل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 9), textAlign: TextAlign.center),
                              ),
                              ...AppConstants.bloodTypes.map((t) => Expanded(
                                child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11), textAlign: TextAlign.center),
                              )),
                            ],
                          ),
                        ),
                        // Data Rows
                        ...AppConstants.bloodTypes.map((donor) {
                          final isHighlighted = donor == _selectedType;
                          return Container(
                            decoration: BoxDecoration(
                              color: isHighlighted
                                  ? AppColors.primaryContainer.withAlpha(isDark ? 80 : 180)
                                  : null,
                              border: Border(
                                top: BorderSide(
                                  color: isDark ? AppColors.darkBorder : AppColors.border,
                                  width: 0.5,
                                ),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 70,
                                  child: Text(
                                    donor,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                      color: isHighlighted ? AppColors.primary : null,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                ...AppConstants.bloodTypes.map((recipient) {
                                  final ok = _canDonate(donor, recipient);
                                  return Expanded(
                                    child: Center(
                                      child: ok
                                          ? const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 16)
                                          : Text('—', style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.textDisabled, fontSize: 11)),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Ministry of Health Standards Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.fact_check_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'شروط ومعايير التبرع بالدم (وزارة الصحة)',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _buildConditionRow(
                    theme,
                    isDark,
                    icon: Icons.calendar_month_rounded,
                    title: 'العمر المناسب',
                    desc: 'بين 18 إلى 60 عاماً للمتبرع المنتظم أو الجديد.',
                  ),
                  const SizedBox(height: 10),
                  _buildConditionRow(
                    theme,
                    isDark,
                    icon: Icons.monitor_weight_outlined,
                    title: 'الوزن والكتلة',
                    desc: 'ألا يقل وزن المتبرع عن 50 كجم لضمان سلامته.',
                  ),
                  const SizedBox(height: 10),
                  _buildConditionRow(
                    theme,
                    isDark,
                    icon: Icons.bloodtype_rounded,
                    title: 'نسبة الهيموجلوبين',
                    desc: 'لا تقل عن 13 للرجال و12 للسيدات قبل سحب العينة.',
                  ),
                  const SizedBox(height: 10),
                  _buildConditionRow(
                    theme,
                    isDark,
                    icon: Icons.timelapse_rounded,
                    title: 'الفترة بين التبرعات',
                    desc: 'فارق 3 أشهر على الأقل للرجال، و4 أشهر للسيدات.',
                  ),

                  const SizedBox(height: 14),

                  // Health Benefits Box
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.successContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.favorite_rounded, color: AppColors.success, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'فوائد صحية: يقلل التبرع الدوري من مخاطر أمراض القلب، ويحفز نخاع العظم لإنتاج خلايا دم جديدة، فضلاً عن إنقاذ حياة 3 أشخاص بأسوان!',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.onSuccessContainer,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Regional Blood Bank Contact Strip
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(40),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.domain_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'المركز الإقليمي لنقل الدم بأسوان',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'بجوار مستشفى الحميات • يعمل 24 ساعة يومياً',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white.withAlpha(220),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('جاري الاتصال بالمركز الإقليمي لنقل الدم بأسوان: 137'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.phone_rounded, size: 16),
                    label: const Text('اتصال'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      elevation: 0,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConditionRow(
    ThemeData theme,
    bool isDark, {
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceContainer : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
