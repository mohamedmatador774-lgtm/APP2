import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/blood_request_model.dart';
import '../../models/hospital_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/hospitals_provider.dart';
import '../../providers/requests_provider.dart';

enum _UrgencyOption {
  critical(
    label: 'حرج جداً (طوارئ وعناية مركزة)',
    subtitle: 'الاحتياج خلال أقل من 3 ساعات',
    shortLabel: 'حرج جداً',
  ),
  urgent24h(
    label: 'عاجل خلال 24 ساعة',
    subtitle: 'حالات العمليات الطارئة ونقل الدم الدوري',
    shortLabel: 'عاجل (24 ساعة)',
  ),
  scheduled(
    label: 'عملية مجدولة',
    subtitle: 'توفير رصيد مسبق قبل موعد الجراحة',
    shortLabel: 'عملية مجدولة',
  );

  final String label;
  final String subtitle;
  final String shortLabel;

  const _UrgencyOption({
    required this.label,
    required this.subtitle,
    required this.shortLabel,
  });
}

class CreateRequestScreen extends StatefulWidget {
  final String? initialBloodType;

  const CreateRequestScreen({
    super.key,
    this.initialBloodType,
  });

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contactNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();

  HospitalModel? _selectedHospital;
  late String _selectedBloodType;
  int _unitsCount = 3;
  _UrgencyOption _selectedUrgency = _UrgencyOption.critical;
  bool _isMedicallyConfirmed = true;
  bool _showHospitalError = false;
  bool _showConfirmationError = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialBloodType;
    _selectedBloodType =
        (initial != null && AppConstants.bloodTypes.contains(initial))
            ? initial
            : 'O-';
  }

  static const int _minUnits = 1;
  static const int _maxUnits = 6;

  static const Map<String, String> _bloodTypeNotes = {
    'A+': 'فصيلة A+ شائعة ومطلوبة لعمليات الجراحة والطوارئ',
    'A-': 'فصيلة A- نادرة نسبياً ومهمة لحالات الطوارئ والأورام',
    'B+': 'فصيلة B+ مطلوبة في حالات الجراحة ونقل الدم الدوري',
    'B-': 'فصيلة B- نادرة وتتطلب سرعة التنسيق مع المتبرعين',
    'AB+': 'فصيلة AB+ تستقبل من جميع الفصائل ومطلوبة للبلازما',
    'AB-': 'فصيلة AB- من أندر الفصائل في بنوك الدم',
    'O+': 'فصيلة O+ الأكثر طلباً وتُستخدم لجميع الفصائل الموجبة',
    'O-': 'فصيلة O- نادرة جداً ومانح عام لجميع الحالات الحرجة',
  };

  @override
  void dispose() {
    _contactNameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _unitsLabel(int count) {
    if (count == 1) return 'كيس';
    if (count == 2) return 'كيسان';
    return 'أكياس';
  }

  void _updateUnits(int delta) {
    final next = _unitsCount + delta;
    if (next < _minUnits || next > _maxUnits) return;
    HapticFeedback.selectionClick();
    setState(() => _unitsCount = next);
  }

  Future<void> _openHospitalPicker() async {
    final hospitalsProvider = context.read<HospitalsProvider?>();
    final hospitals = hospitalsProvider?.hospitals.isNotEmpty == true
        ? hospitalsProvider!.hospitals
        : AppConstants.hospitalList
            .asMap()
            .entries
            .map(
              (e) => HospitalModel(
                id: 'hosp_${e.key + 1}',
                name: e.value,
                address: 'محافظة أسوان',
                latitude: 24.0889,
                longitude: 32.8997,
                phone: '0972304500',
                distanceKm: 2.4,
              ),
            )
            .toList();

    final searchController = TextEditingController();
    final picked = await showModalBottomSheet<HospitalModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final isDark = theme.brightness == Brightness.dark;
        String query = '';

        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredHospitals = hospitals
                .where(
                  (h) =>
                      h.name.contains(query.trim()) ||
                      h.address.contains(query.trim()),
                )
                .toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.68,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkPrimaryContainer
                                : AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.local_hospital_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'اختر المستشفى أو بنك الدم',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'مستشفيات ومراكز محافظة أسوان المعتمدة',
                                style: theme.textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) => setModalState(() => query = value),
                      decoration: const InputDecoration(
                        hintText: 'ابحث باسم المستشفى أو المدينة...',
                        prefixIcon: Icon(Icons.search_rounded),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filteredHospitals.isEmpty
                        ? Center(
                            child: Text(
                              'لا توجد مستشفيات مطابقة للبحث',
                              style: theme.textTheme.bodyMedium,
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                            itemCount: filteredHospitals.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final hospital = filteredHospitals[index];
                              final isSelected =
                                  hospital.id == _selectedHospital?.id;
                              return InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => Navigator.pop(context, hospital),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? (isDark
                                            ? AppColors.darkPrimaryContainer
                                                .withAlpha(140)
                                            : AppColors.primaryContainer
                                                .withAlpha(140))
                                        : (isDark
                                            ? AppColors.darkSurfaceContainer
                                            : AppColors.background),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : (isDark
                                              ? AppColors.darkBorder
                                              : AppColors.border),
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.apartment_rounded,
                                        color: isSelected
                                            ? AppColors.primary
                                            : (isDark
                                                ? AppColors.darkTextSecondary
                                                : AppColors.textSecondary),
                                        size: 22,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              hospital.name,
                                              style: theme.textTheme.labelLarge
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: isSelected
                                                    ? AppColors.primary
                                                    : null,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${hospital.workingHours} • ${hospital.distanceKm} كم',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(fontSize: 11),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isSelected)
                                        const Icon(
                                          Icons.check_circle_rounded,
                                          color: AppColors.primary,
                                          size: 22,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    searchController.dispose();

    if (picked != null && mounted) {
      setState(() {
        _selectedHospital = picked;
        _showHospitalError = false;
      });
    }
  }

  void _showHelpDialog() {
    final theme = Theme.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'إرشادات نداء الاستغاثة',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _helpPoint(theme, 'تأكد من اختيار المستشفى الصحيح لتوجيه المتبرعين لبنك الدم التابع.'),
              const SizedBox(height: 8),
              _helpPoint(theme, 'احرص على كتابة رقم هاتف متاح للرد الفوري على المتطوعين.'),
              const SizedBox(height: 8),
              _helpPoint(theme, 'الحد الأقصى في النداء الواحد 6 أكياس لتسريع تغطية الحالة.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('فهمت'),
            ),
          ],
        );
      },
    );
  }

  Widget _helpPoint(ThemeData theme, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Icon(Icons.circle, size: 6, color: AppColors.primary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
        ),
      ],
    );
  }

  String get _urgencyCode {
    switch (_selectedUrgency) {
      case _UrgencyOption.critical:
        return 'critical';
      case _UrgencyOption.urgent24h:
        return 'urgent';
      case _UrgencyOption.scheduled:
        return 'scheduled';
    }
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final hasHospital = _selectedHospital != null;
    final hasConfirmed = _isMedicallyConfirmed;

    setState(() {
      _showHospitalError = !hasHospital;
      _showConfirmationError = !hasConfirmed;
    });

    if (!hasHospital || !isFormValid || !hasConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(
            !hasHospital
                ? 'يرجى اختيار المستشفى أو المركز الطبي أولاً'
                : !hasConfirmed
                    ? 'يرجى تأكيد الإقرار الطبي للمتابعة'
                    : 'يرجى استكمال بيانات التواصل المطلوبة بشكل صحيح',
            style: const TextStyle(fontFamily: 'Cairo', color: Colors.white),
          ),
        ),
      );
      return;
    }

    final authProvider = context.read<AuthProvider?>();
    final requestsProvider = context.read<RequestsProvider?>();
    if (authProvider == null || !authProvider.isLoggedIn) {
      context.push('/login-register?tab=login');
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isSubmitting = true);

    final hospital = _selectedHospital!;
    final now = DateTime.now();
    final expiresAt = switch (_selectedUrgency) {
      _UrgencyOption.critical => now.add(const Duration(hours: 3)),
      _UrgencyOption.urgent24h => now.add(const Duration(hours: 24)),
      _UrgencyOption.scheduled => now.add(const Duration(days: 3)),
    };

    final currentUser = authProvider.currentUser!;
    final isVerifiedStaff = currentUser.isVerifiedStaff;
    final newRequest = BloodRequestModel(
      id: 'req_${now.microsecondsSinceEpoch}',
      hospitalId: hospital.id,
      hospitalName: hospital.name,
      bloodType: _selectedBloodType,
      unitsRequired: _unitsCount,
      urgency: _urgencyCode,
      contactName: _contactNameController.text.trim(),
      contactPhone: _phoneController.text.trim(),
      notes: _notesController.text.trim(),
      createdBy: currentUser.id,
      status: isVerifiedStaff ? 'active' : 'pending',
      createdAt: now,
      expiresAt: expiresAt,
      locationAddress: hospital.address,
      doctorName: isVerifiedStaff
          ? '${currentUser.name} (${currentUser.staffTitle})'
          : _contactNameController.text.trim(),
      patientRoom: 'قسم الطوارئ والاستقبال',
      distanceKm: hospital.distanceKm,
    );

    final saved = await requestsProvider?.createRequest(newRequest) ?? false;
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!saved) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.error,
            content: Text(
              requestsProvider?.errorMessage ??
                  'تعذر حفظ طلب الاستغاثة، حاول مرة أخرى',
            ),
          ),
        );
      return;
    }

    _showConfirmationSheet(hospital.name, isAutoPublished: isVerifiedStaff);
  }

  void _showConfirmationSheet(
    String hospitalName, {
    bool isAutoPublished = false,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final isDark = theme.brightness == Brightness.dark;

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: AppColors.successContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'تم تسجيل طلب الاستغاثة بنجاح',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isAutoPublished
                      ? 'تم نشر النداء بصفتك كادر طبي موثق وتوجيهه فوراً للمتبرعين.'
                      : 'الطلب الآن بانتظار اعتماد إدارة بنك الدم قبل بثه للمتبرعين.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceContainer
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      _summaryRow(theme, 'المستشفى', hospitalName),
                      const Divider(height: 16),
                      _summaryRow(
                        theme,
                        'الفصيلة والكمية',
                        '$_selectedBloodType • $_unitsCount ${_unitsLabel(_unitsCount)}',
                      ),
                      const Divider(height: 16),
                      _summaryRow(
                        theme,
                        'درجة الخطورة',
                        _selectedUrgency.shortLabel,
                      ),
                      const Divider(height: 16),
                      _summaryRow(
                        theme,
                        'مسؤول الحالة',
                        '${_contactNameController.text.trim()} (${_phoneController.text.trim()})',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      context.go('/home');
                    },
                    child: const Text('العودة للرئيسية'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _summaryRow(ThemeData theme, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label:',
          style: theme.textTheme.labelMedium,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.surface,
            border: Border(
              bottom: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.border,
                width: 0.8,
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'رجوع',
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/home');
                      }
                    },
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'طلب استغاثة دم عاجل',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 13,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'محافظة أسوان والمدن المجاورة',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 11,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'إرشادات الطلب',
                    icon: Icon(
                      Icons.help_outline_rounded,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                    onPressed: _showHelpDialog,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildVerifiedAlertBanner(theme, isDark),
              const SizedBox(height: 14),
              _buildHospitalCard(theme, isDark),
              const SizedBox(height: 14),
              _buildBloodTypeCard(theme, isDark),
              const SizedBox(height: 14),
              _buildUnitsStepperCard(theme, isDark),
              const SizedBox(height: 14),
              _buildUrgencyCard(theme, isDark),
              const SizedBox(height: 14),
              _buildContactCard(theme, isDark),
              const SizedBox(height: 14),
              _buildNotesCard(theme, isDark),
              const SizedBox(height: 14),
              _buildConfirmationCard(theme, isDark),
              const SizedBox(height: 18),
              _buildSubmitSection(theme, isDark),
              const SizedBox(height: 16),
              _buildConcurrentAlertCard(theme, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerifiedAlertBanner(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkPrimaryContainer.withAlpha(150)
            : AppColors.softRoseSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primary.withAlpha(isDark ? 90 : 40),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.emergency_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'نداء استغاثة طبي معتمد',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isDark
                        ? AppColors.darkRoseAccent
                        : AppColors.primaryDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'سيتم بث إشعار فوري لجميع المتبرعين المسجلين في نطاق المستشفى المحددة فور تأكيد الطلب.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    height: 1.45,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.mutedRoseText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required bool isDark,
    required Widget child,
    Color? borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              borderColor ?? (isDark ? AppColors.darkBorder : AppColors.border),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withAlpha(8),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: child,
    );
  }

  Widget _buildSectionHeader(
    ThemeData theme, {
    required IconData icon,
    required String title,
    String? trailingText,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ),
        if (trailingText != null)
          Text(
            trailingText,
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
      ],
    );
  }

  Widget _buildHospitalCard(ThemeData theme, bool isDark) {
    final hasSelection = _selectedHospital != null;

    return _buildSectionCard(
      isDark: isDark,
      borderColor: _showHospitalError ? AppColors.error : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            theme,
            icon: Icons.local_hospital_outlined,
            title: 'المستشفى أو المركز الطبي',
            trailingText: 'إلزامي *',
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _openHospitalPicker,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceContainer
                    : AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _showHospitalError
                      ? AppColors.error
                      : (hasSelection
                          ? AppColors.primary.withAlpha(140)
                          : (isDark ? AppColors.darkBorder : AppColors.border)),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.domain_rounded,
                    size: 20,
                    color: hasSelection
                        ? AppColors.primary
                        : (isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _selectedHospital?.name ?? 'اختر المستشفى في نطاق أسوان...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        fontWeight:
                            hasSelection ? FontWeight.w700 : FontWeight.w500,
                        color: hasSelection
                            ? (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary)
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_showHospitalError) ...[
            const SizedBox(height: 6),
            Text(
              'يرجى تحديد المستشفى أو المركز الطبي',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.error,
                fontSize: 11.5,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.near_me_outlined,
                size: 14,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  hasSelection
                      ? 'تم ربط الطلب تلقائياً ببنك دم ${_selectedHospital!.name}'
                      : 'يتم تحديد بنك الدم التابع تلقائياً للتنسيق الفوري',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 11.5,
                    color: hasSelection
                        ? AppColors.success
                        : (isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary),
                    fontWeight:
                        hasSelection ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBloodTypeCard(ThemeData theme, bool isDark) {
    const firstRow = ['A+', 'A-', 'B+', 'B-'];
    const secondRow = ['AB+', 'AB-', 'O+', 'O-'];

    return _buildSectionCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            theme,
            icon: Icons.water_drop_outlined,
            title: 'فصيلة الدم المطلوبة',
            trailingText: 'حدد فصيلة',
          ),
          const SizedBox(height: 14),
          _buildBloodTypeRow(theme, isDark, firstRow),
          const SizedBox(height: 10),
          _buildBloodTypeRow(theme, isDark, secondRow),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 15,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _bloodTypeNotes[_selectedBloodType] ?? '',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isDark
                        ? AppColors.darkRoseAccent
                        : AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBloodTypeRow(
    ThemeData theme,
    bool isDark,
    List<String> types,
  ) {
    return Row(
      children: [
        for (int i = 0; i < types.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _buildBloodTypePill(theme, isDark, types[i]),
          ),
        ],
      ],
    );
  }

  Widget _buildBloodTypePill(
    ThemeData theme,
    bool isDark,
    String bloodType,
  ) {
    final isSelected = _selectedBloodType == bloodType;
    final bgColor = isSelected
        ? (isDark ? AppColors.darkPrimaryContainer : AppColors.primaryContainer)
        : (isDark ? AppColors.darkSurfaceContainer : AppColors.surface);
    final borderColor = isSelected
        ? AppColors.primary
        : (isDark ? AppColors.darkBorder : AppColors.border);
    final textColor = isSelected
        ? (isDark ? AppColors.darkRoseAccent : AppColors.primary)
        : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedBloodType = bloodType);
      },
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            bloodType,
            style: theme.textTheme.labelLarge?.copyWith(
              color: textColor,
              fontSize: 15,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnitsStepperCard(ThemeData theme, bool isDark) {
    final canDecrease = _unitsCount > _minUnits;
    final canIncrease = _unitsCount < _maxUnits;

    return _buildSectionCard(
      isDark: isDark,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.bloodtype_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'عدد الأكياس المطلوبة',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'الحد الأقصى لكل نداء $_maxUnits أكياس',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 11.5,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceContainer
                  : AppColors.background,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _stepperCircleButton(
                  icon: Icons.remove_rounded,
                  enabled: canDecrease,
                  isPrimary: false,
                  isDark: isDark,
                  onTap: () => _updateUnits(-1),
                ),
                SizedBox(
                  width: 58,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$_unitsCount',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        _unitsLabel(_unitsCount),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _stepperCircleButton(
                  icon: Icons.add_rounded,
                  enabled: canIncrease,
                  isPrimary: true,
                  isDark: isDark,
                  onTap: () => _updateUnits(1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepperCircleButton({
    required IconData icon,
    required bool enabled,
    required bool isPrimary,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final bgColor = isPrimary
        ? (enabled ? AppColors.primary : AppColors.primary.withAlpha(90))
        : (isDark ? AppColors.darkSurface : AppColors.surface);
    final iconColor = isPrimary
        ? Colors.white
        : (enabled
            ? (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)
            : AppColors.textDisabled);

    return Material(
      color: bgColor,
      shape: CircleBorder(
        side: isPrimary
            ? BorderSide.none
            : BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }

  Widget _buildUrgencyCard(ThemeData theme, bool isDark) {
    return _buildSectionCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            theme,
            icon: Icons.speed_rounded,
            title: 'درجة الاستعجال والخطورة',
          ),
          const SizedBox(height: 12),
          _buildUrgencyTile(
            theme,
            isDark,
            option: _UrgencyOption.critical,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'فوري',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _buildUrgencyTile(
            theme,
            isDark,
            option: _UrgencyOption.urgent24h,
            trailing: Icon(
              Icons.access_time_rounded,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(height: 10),
          _buildUrgencyTile(
            theme,
            isDark,
            option: _UrgencyOption.scheduled,
            trailing: const Icon(
              Icons.event_available_outlined,
              color: AppColors.success,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrgencyTile(
    ThemeData theme,
    bool isDark, {
    required _UrgencyOption option,
    required Widget trailing,
  }) {
    final isSelected = _selectedUrgency == option;

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedUrgency = option);
      },
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                  ? AppColors.darkPrimaryContainer.withAlpha(120)
                  : AppColors.softRoseSelected)
              : (isDark ? AppColors.darkSurfaceContainer : AppColors.surface),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDark ? AppColors.darkBorder : AppColors.border),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            _radioIndicator(isSelected, isDark),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: isSelected
                          ? (isDark
                              ? AppColors.darkRoseAccent
                              : AppColors.primaryDark)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    option.subtitle,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 11.5,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _radioIndicator(bool isSelected, bool isDark) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected
              ? AppColors.primary
              : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
          width: isSelected ? 2 : 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: isSelected
          ? Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }

  Widget _buildContactCard(ThemeData theme, bool isDark) {
    return _buildSectionCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            theme,
            icon: Icons.badge_outlined,
            title: 'بيانات التواصل ومسؤول الحالة',
          ),
          const SizedBox(height: 14),
          Text(
            'اسم مسؤول الحالة أو المرافق *',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _contactNameController,
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'يرجى إدخال اسم مسؤول الحالة أو المرافق';
              }
              return null;
            },
            decoration: const InputDecoration(
              hintText: 'مثال: د. محمود أسواني أو محمد إبراهيم',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'رقم الهاتف المباشر (واتساب ومكالمات) *',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textAlign: TextAlign.right,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(11),
              ],
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return 'يرجى إدخال رقم الهاتف المباشر';
                }
                if (trimmed.length < 11 || !trimmed.startsWith('01')) {
                  return 'أدخل رقم هاتف مصري صحيح مكون من 11 رقماً';
                }
                return null;
              },
              decoration: const InputDecoration(
                hintText: '01012345678',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'يجب أن يكون الهاتف متاحاً لاستقبال مكالمات المتبرعين فوراً',
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 11.5,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard(ThemeData theme, bool isDark) {
    return _buildSectionCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            theme,
            icon: Icons.notes_rounded,
            title: 'ملاحظات إضافية أو رقم غرفة العناية (اختياري)',
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesController,
            minLines: 3,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText:
                  'مثال: الحالة بالعناية المركزة الدور الثاني، مطلوب إحضار بطاقة الرقم القومي والتنسيق مع بنك الدم...',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationCard(ThemeData theme, bool isDark) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _isMedicallyConfirmed = !_isMedicallyConfirmed;
          if (_isMedicallyConfirmed) _showConfirmationError = false;
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _showConfirmationError
                ? AppColors.error
                : (isDark ? AppColors.darkBorder : AppColors.border),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: _isMedicallyConfirmed
                    ? AppColors.primary
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: _isMedicallyConfirmed
                      ? AppColors.primary
                      : (_showConfirmationError
                          ? AppColors.error
                          : AppColors.textSecondary),
                  width: 1.5,
                ),
              ),
              child: _isMedicallyConfirmed
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'أقر بأن الحالة مسجلة طبياً داخل المستشفى وتحتاج للدم بصورة عاجلة طبقاً لتقارير الأطباء المعالجين.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  height: 1.45,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitSection(ThemeData theme, bool isDark) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha(65),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.podcasts_rounded, size: 22),
                      const SizedBox(width: 10),
                      Text(
                        'نشر طلب الاستغاثة الفوري',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'سيتم إرسال إشعار فوري لمجتمع متطوعي نبض الحياة في أسوان',
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 11.5,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildConcurrentAlertCard(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkPrimaryContainer
                  : AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'نداء متزامن: مستشفى أسوان الجامعي',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'تم توفير كيسين فصيلة A+ منذ 18 دقيقة',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 11.5,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.successContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'نشط',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w800,
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
