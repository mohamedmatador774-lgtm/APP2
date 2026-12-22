import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/theme_provider.dart';
import '../../models/donation_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/donations_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/blood_type_chip.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/primary_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _showAllDonations = false;

  String _formatArabicDate(DateTime date) {
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _openEditProfileSheet(
    BuildContext context,
    AuthProvider authProvider,
    UserModel user,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: user.name);
    final areaCtrl = TextEditingController(text: user.area);
    final ageCtrl = TextEditingController(text: user.age.toString());
    final weightCtrl = TextEditingController(
      text: user.weightKg.toStringAsFixed(0),
    );

    String selectedCity = AppConstants.aswanCities.contains(user.city)
        ? user.city
        : AppConstants.aswanCities.first;
    String selectedBloodType = AppConstants.bloodTypes.contains(user.bloodType)
        ? user.bloodType
        : 'O-';
    bool isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final isDark = theme.brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.border,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'تعديل البيانات الشخصية والطبية',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'الاسم الكامل *',
                          controller: nameCtrl,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'يرجى إدخال الاسم';
                            }
                            if (v.trim().split(RegExp(r'\s+')).length < 2) {
                              return 'يرجى إدخال الاسم ثنائياً على الأقل';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'المركز / المدينة *',
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: selectedCity,
                          isExpanded: true,
                          items: AppConstants.aswanCities
                              .map(
                                (city) => DropdownMenuItem(
                                  value: city,
                                  child: Text(city),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setModalState(() => selectedCity = val);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'المنطقة / الحي السكني',
                          hint: 'مثال: طريق السادات',
                          controller: areaCtrl,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                label: 'العمر *',
                                controller: ageCtrl,
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  final age = int.tryParse(v?.trim() ?? '');
                                  if (age == null || age < 18 || age > 60) {
                                    return 'من 18 إلى 60';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppTextField(
                                label: 'الوزن (كجم) *',
                                controller: weightCtrl,
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  final weight =
                                      double.tryParse(v?.trim() ?? '');
                                  if (weight == null || weight < 50) {
                                    return '50 كجم فأكثر';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('فصيلة الدم *', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppConstants.bloodTypes
                              .map(
                                (type) => BloodTypeChip(
                                  bloodType: type,
                                  isSelected: selectedBloodType == type,
                                  onTap: () => setModalState(
                                    () => selectedBloodType = type,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          text: 'حفظ التعديلات',
                          icon: Icons.check_rounded,
                          isLoading: isSaving,
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            setModalState(() => isSaving = true);

                            final updated = user.copyWith(
                              name: nameCtrl.text.trim(),
                              city: selectedCity,
                              area: areaCtrl.text.trim().isEmpty
                                  ? selectedCity
                                  : areaCtrl.text.trim(),
                              age: int.parse(ageCtrl.text.trim()),
                              weightKg: double.parse(weightCtrl.text.trim()),
                              bloodType: selectedBloodType,
                            );

                            final saved =
                                await authProvider.updateProfile(updated);
                            if (!sheetContext.mounted) return;
                            Navigator.pop(sheetContext);

                            if (!mounted) return;
                            ScaffoldMessenger.of(this.context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: saved
                                      ? AppColors.success
                                      : AppColors.error,
                                  content: Text(
                                    saved
                                        ? 'تم تحديث بياناتك الشخصية والطبية بنجاح'
                                        : 'تعذر حفظ التعديلات',
                                  ),
                                ),
                              );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    areaCtrl.dispose();
    ageCtrl.dispose();
    weightCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();
    final authProvider = context.watch<AuthProvider?>();
    final donationsProvider = context.watch<DonationsProvider?>();
    final notificationsProvider = context.watch<NotificationsProvider?>();

    final currentUser = authProvider?.currentUser;
    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('حسابي والملف الطبي')),
        body: EmptyView(
          icon: Icons.person_outline_rounded,
          title: 'سجّل الدخول لعرض ملفك الطبي',
          subtitle: 'يمكنك متابعة سجل تبرعاتك وحالتك الصحية بعد تسجيل الدخول.',
          actionLabel: 'تسجيل الدخول',
          onAction: () => context.go('/login-register?tab=login'),
        ),
      );
    }

    final userDonations =
        donationsProvider?.completedDonationsForDonor(currentUser.id) ??
            const [];
    final pendingReservations =
        donationsProvider?.activeReservationsForDonor(currentUser.id) ??
            const [];
    final totalDonationsCount = userDonations.length;
    final livesSavedCount = totalDonationsCount * 3;
    final visibleDonations = _showAllDonations
        ? userDonations
        : userDonations.take(2).toList();
    final unreadCount = notificationsProvider?.unreadCount ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('حسابي والملف الطبي'),
        actions: [
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined),
                if (unreadCount > 0)
                  PositionedDirectional(
                    end: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Profile Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(8),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: AppColors.primaryContainer,
                        child: Text(
                          currentUser.name.isNotEmpty
                              ? currentUser.name.substring(0, 1)
                              : 'أ',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (currentUser.isVerified)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.verified_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                currentUser.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: currentUser.isVerified
                                    ? AppColors.successContainer
                                    : AppColors.warningContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                currentUser.isAdmin
                                    ? 'إدارة النظام'
                                    : currentUser.isVerifiedStaff
                                        ? 'طبيب / كادر موثق'
                                        : currentUser.isPendingStaff
                                            ? 'كادر بانتظار التوثيق'
                                            : (currentUser.isVerified
                                                ? 'متبرع موثق'
                                                : 'متبرع مسجل'),
                                style: TextStyle(
                                  color: currentUser.isVerified
                                      ? AppColors.success
                                      : AppColors.onWarningContainer,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                currentUser.area.isNotEmpty
                                    ? '${currentUser.city}، ${currentUser.area}'
                                    : currentUser.city,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                currentUser.bloodType,
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            if (currentUser.bloodType == 'O-')
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'متبرع عام (Universal Donor)',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            if (currentUser.hasStaffApplication) ...[
              _buildStaffVerificationStatusCard(theme, isDark, currentUser),
              const SizedBox(height: 16),
            ],

            if (pendingReservations.isNotEmpty) ...[
              _buildPendingQrReservationsCard(
                context,
                theme,
                isDark,
                pendingReservations,
              ),
              const SizedBox(height: 16),
            ],

            // 2. Emergency Availability Switch Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.successContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.notifications_active_rounded,
                                color: AppColors.success,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'جاهز للتبرع في حالات الطوارئ',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'ستصلك تنبيهات الحالات الحرجة بمحافظة أسوان فوراً',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.textSecondary,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: currentUser.isAvailable,
                        activeTrackColor: AppColors.success,
                        onChanged: (val) =>
                            authProvider?.toggleAvailability(val),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: currentUser.isAvailable
                                  ? AppColors.success
                                  : AppColors.textDisabled,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            currentUser.isAvailable
                                ? 'نشط الآن في نطاق أسوان'
                                : 'غير متوفر حالياً',
                            style: TextStyle(
                              color: currentUser.isAvailable
                                  ? AppColors.success
                                  : AppColors.textDisabled,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'الوزن: ${currentUser.weightKg.toStringAsFixed(0)} كجم • ${currentUser.age} سنة',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 3. Key Stats Bento Grid (3 Cards)
            Row(
              children: [
                Expanded(
                  child: _ProfileStatBox(
                    title: 'إجمالي التبرعات',
                    value: '$totalDonationsCount',
                    subtitle: 'مرات تبرع',
                    valueColor: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ProfileStatBox(
                    title: 'أرواح أُنقذت',
                    value: '$livesSavedCount',
                    subtitle: 'شخص ساهمت فيهم',
                    valueColor: AppColors.success,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: currentUser.eligibleToDonate
                          ? AppColors.primaryContainer.withAlpha(100)
                          : AppColors.warningContainer,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (currentUser.eligibleToDonate
                                ? AppColors.primary
                                : AppColors.warning)
                            .withAlpha(100),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'حالة الأهلية',
                          style: TextStyle(
                            color: currentUser.eligibleToDonate
                                ? AppColors.primary
                                : AppColors.onWarningContainer,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Icon(
                          currentUser.eligibleToDonate
                              ? Icons.check_circle_rounded
                              : Icons.schedule_rounded,
                          color: currentUser.eligibleToDonate
                              ? AppColors.primary
                              : AppColors.onWarningContainer,
                          size: 22,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          currentUser.eligibleToDonate
                              ? 'مؤهل للتبرع'
                              : 'فترة راحة',
                          style: TextStyle(
                            color: currentUser.eligibleToDonate
                                ? AppColors.primary
                                : AppColors.onWarningContainer,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 4. Donation History List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(width: 4, height: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      'سجل التبرعات السابقة',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (userDonations.length > 2)
                  TextButton(
                    onPressed: () {
                      setState(() => _showAllDonations = !_showAllDonations);
                    },
                    child: Text(
                      _showAllDonations
                          ? 'إخفاء'
                          : 'عرض الكل ($totalDonationsCount)',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            if (visibleDonations.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                ),
                child: const Text(
                  'لا توجد تبرعات مسجلة حتى الآن. استجب لأول نداء إنقاذ لتظهر شهاداتك هنا.',
                  textAlign: TextAlign.center,
                ),
              )
            else
              ...visibleDonations.map(
                (donation) => _DonationHistoryCard(
                  donation: donation,
                  dateText: _formatArabicDate(donation.createdAt),
                  onTap: donation.requestId.isNotEmpty
                      ? () => context.push('/qr/${donation.id}')
                      : null,
                ),
              ),

            const SizedBox(height: 16),

            // 5. Quick Settings Actions Group
            Text(
              'إعدادات الحساب والشهادات',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                ),
              ),
              child: Column(
                children: [
                  if (currentUser.isAdmin) ...[
                    ListTile(
                      leading: const Icon(
                        Icons.admin_panel_settings_outlined,
                        color: AppColors.primary,
                      ),
                      title: const Text(
                        'لوحة تحكم الإدارة',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_left_rounded),
                      onTap: () => context.push('/admin'),
                    ),
                    const Divider(height: 1),
                  ],
                  ListTile(
                    leading: const Icon(
                      Icons.edit_outlined,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'تعديل البيانات الشخصية والطبية',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_left_rounded),
                    onTap: () => _openEditProfileSheet(
                      context,
                      authProvider!,
                      currentUser,
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.card_membership_rounded,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'سجل التبرع والشهادات الموثقة',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_left_rounded),
                    onTap: () {
                      setState(() => _showAllDonations = true);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'إجمالي التبرعات الموثقة: $totalDonationsCount',
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(
                      Icons.dark_mode_outlined,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'الوضع الليلي (Dark Mode)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    value: themeProvider.isDarkMode,
                    activeTrackColor: AppColors.primary,
                    onChanged: (val) => themeProvider.toggleTheme(val),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.error,
                    ),
                    title: const Text(
                      'تسجيل الخروج',
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.error,
                    ),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('تسجيل الخروج'),
                          content: const Text(
                            'هل أنت متأكد من رغبتك في تسجيل الخروج من تطبيق نبض الحياة؟',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('إلغاء'),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error,
                                minimumSize: const Size(110, 42),
                              ),
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await authProvider?.logout();
                                if (!context.mounted) return;
                                context.go('/login-register?tab=login');
                              },
                              child: const Text('تأكيد الخروج'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaffVerificationStatusCard(
    ThemeData theme,
    bool isDark,
    UserModel user,
  ) {
    final isApproved = user.isVerifiedStaff;
    final isPending = user.isPendingStaff;
    final Color accentColor = isApproved
        ? AppColors.success
        : (isPending ? AppColors.warning : theme.colorScheme.error);
    final Color containerColor = isApproved
        ? AppColors.successContainer
        : (isPending
            ? AppColors.warningContainer
            : theme.colorScheme.primaryContainer);
    final IconData icon = isApproved
        ? Icons.verified_user_rounded
        : (isPending ? Icons.hourglass_top_rounded : Icons.error_outline_rounded);
    final String title = isApproved
        ? 'حساب كادر طبي موثق'
        : (isPending
            ? 'طلب اعتماد الكادر الطبي قيد المراجعة'
            : 'تم رفض طلب الاعتماد الطبي');
    final String subtitle = isApproved
        ? 'يمكنك نشر بلاغات الاستغاثة فوراً مع شارة التوثيق الطبي.'
        : (isPending
            ? 'تراجع الإدارة المركزية رقم قيد النقابة وصورة الإثبات المرفقة.'
            : (user.staffNotes.isNotEmpty
                ? user.staffNotes
                : 'يرجى إعادة إرفاق صورة واضحة لكارنيه النقابة للمراجعة.'));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withAlpha(130)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${user.staffTitle.isNotEmpty ? user.staffTitle : 'كادر طبي'} • ${user.staffHospital.isNotEmpty ? user.staffHospital : user.city}',
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
          ),
          if (user.staffLicense.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'رقم القيد / الترخيص: ${user.staffLicense}',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (user.isVerifiedStaff) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.push('/verify-donation'),
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                label: const Text('مسح كود متبرع (QR) — استقبال المستشفى'),
              ),
            ),
          ],
          if (user.isRejectedStaff) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _openResubmitStaffDocSheet(context, user),
                icon: const Icon(Icons.upload_file_rounded, size: 18),
                label: const Text('إعادة رفع صورة كارنيه النقابة'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPendingQrReservationsCard(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    List<DonationModel> pendingReservations,
  ) {
    final latest = pendingReservations.first;
    return InkWell(
      onTap: () => context.push('/qr/${latest.id}'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withAlpha(110),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.primary.withAlpha(120),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.qr_code_2_rounded,
                color: theme.colorScheme.primary,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'تصريح تبرع نشط بانتظار المسح (${latest.verificationCode})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'أبرز الكود في ${latest.hospitalName.isNotEmpty ? latest.hospitalName : 'المستشفى'} لاعتماد التبرع الفعلي.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }

  Future<void> _openResubmitStaffDocSheet(
    BuildContext context,
    UserModel user,
  ) async {
    final authProvider = context.read<AuthProvider?>();
    if (authProvider == null) return;

    final licenseCtrl = TextEditingController(text: user.staffLicense);
    Uint8List? pickedBytes;
    String pickedBase64 = user.staffDocument;
    bool saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final isDark = theme.brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'إعادة تقديم إثبات الصفة الطبية',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'رقم قيد النقابة / الترخيص *',
                      hint: 'رقم القيد النقابي',
                      controller: licenseCtrl,
                    ),
                    const SizedBox(height: 12),
                    if (pickedBytes != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          pickedBytes!,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picker = ImagePicker();
                        final file = await picker.pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 900,
                          imageQuality: 65,
                        );
                        if (file == null) return;
                        final bytes = await file.readAsBytes();
                        setModalState(() {
                          pickedBytes = bytes;
                          pickedBase64 = base64Encode(bytes);
                        });
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(
                        pickedBytes == null
                            ? 'اختر صورة كارنيه النقابة'
                            : 'تغيير الصورة',
                      ),
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(
                      text: 'إرسال للمراجعة',
                      isLoading: saving,
                      onPressed: () async {
                        if (licenseCtrl.text.trim().length < 4 ||
                            pickedBase64.isEmpty) {
                          return;
                        }
                        setModalState(() => saving = true);
                        final ok = await authProvider.updateProfile(
                          user.copyWith(
                            staffLicense: licenseCtrl.text.trim(),
                            staffDocument: pickedBase64,
                            staffApprovalStatus: 'pending',
                            staffNotes: 'تمت إعادة إرفاق إثبات الصفة الطبية',
                          ),
                        );
                        if (!sheetContext.mounted) return;
                        Navigator.pop(sheetContext);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'تم إرسال المستند للمراجعة بنجاح'
                                    : 'تعذر إرسال الطلب',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    licenseCtrl.dispose();
  }
}

class _ProfileStatBox extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color valueColor;

  const _ProfileStatBox({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

class _DonationHistoryCard extends StatelessWidget {
  final DonationModel donation;
  final String dateText;
  final VoidCallback? onTap;

  const _DonationHistoryCard({
    required this.donation,
    required this.dateText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badgeText =
        donation.status == 'completed' ? 'شهادة شكر' : 'استجابة نشطة';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.local_hospital_rounded,
                        color: AppColors.primary,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          donation.hospitalName.isEmpty
                              ? 'مستشفى أسوان'
                              : donation.hospitalName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    donation.department,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 12,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$dateText • ',
                        style: const TextStyle(fontSize: 11),
                      ),
                      Flexible(
                        child: Text(
                          donation.donationType,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.successContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    color: AppColors.success,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    badgeText,
                    style: const TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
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
}
