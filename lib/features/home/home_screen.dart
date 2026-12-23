import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/state/view_state.dart';
import '../../models/blood_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/donations_provider.dart';
import '../../providers/donors_search_provider.dart';
import '../../providers/hospitals_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/hospital_request_card.dart';
import '../../widgets/loading_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _bloodFilters = [
    'الكل',
    'O- (حرج)',
    'A+',
    'B-',
    'AB+',
    'O+',
  ];

  static const List<String> _locationOptions = [
    'أسوان، مصر',
    ...AppConstants.aswanCities,
  ];

  String _selectedBloodFilter = 'الكل';
  String _selectedLocation = 'أسوان، مصر';

  List<BloodRequestModel> _filterRequests(List<BloodRequestModel> requests) {
    return requests.where((req) {
      final matchesBlood = _selectedBloodFilter == 'الكل' ||
          req.bloodType == _selectedBloodFilter.replaceAll(' (حرج)', '').trim();
      final matchesLocation = _selectedLocation == 'أسوان، مصر' ||
          req.hospitalName.contains(_selectedLocation) ||
          req.locationAddress.contains(_selectedLocation);
      return matchesBlood && matchesLocation;
    }).toList();
  }

  Future<void> _handleRefresh() async {
    final requestsProvider = context.read<RequestsProvider?>();
    final donorsProvider = context.read<DonorsSearchProvider?>();
    final donationsProvider = context.read<DonationsProvider?>();
    final hospitalsProvider = context.read<HospitalsProvider?>();
    final notificationsProvider = context.read<NotificationsProvider?>();

    await Future.wait([
      if (requestsProvider != null) requestsProvider.reload(),
      if (donorsProvider != null) donorsProvider.reload(),
      if (donationsProvider != null) donationsProvider.reload(),
      if (hospitalsProvider != null) hospitalsProvider.reload(),
      if (notificationsProvider != null) notificationsProvider.reload(),
    ]);

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('تم تحديث البلاغات الفورية في أسوان'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _showLocationPickerSheet(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'اختر النطاق الجغرافي في أسوان',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _locationOptions.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: isDark ? AppColors.darkBorder : AppColors.divider,
                    ),
                    itemBuilder: (_, index) {
                      final city = _locationOptions[index];
                      final isSelected = city == _selectedLocation;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                        leading: Icon(
                          Icons.location_on_outlined,
                          color: isSelected
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textSecondary),
                        ),
                        title: Text(
                          city,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontSize: 14.5,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? AppColors.primary : null,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                              )
                            : null,
                        onTap: () {
                          setState(() {
                            _selectedLocation = city;
                          });
                          Navigator.pop(sheetContext);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEligibilityGuideSheet(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    const guidelines = [
      (
        icon: Icons.cake_outlined,
        title: 'العمر المناسب',
        subtitle: 'أن يتراوح عمر المتبرع بين 18 و 60 عاماً.',
      ),
      (
        icon: Icons.monitor_weight_outlined,
        title: 'الوزن الصحي',
        subtitle: 'ألا يقل وزن المتبرع عن 50 كجم لضمان السلامة.',
      ),
      (
        icon: Icons.calendar_today_outlined,
        title: 'المدة بين التبرعات',
        subtitle: 'مرور 90 يوماً على الأقل منذ آخر عملية تبرع بالدم.',
      ),
      (
        icon: Icons.favorite_border_rounded,
        title: 'الحالة الصحية العامة',
        subtitle: 'التمتع بصحة جيدة وخلو الضغط والهيموجلوبين من المشاكل.',
      ),
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.successContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.health_and_safety_rounded,
                        color: AppColors.success,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'دليل أهلية التبرع بالدم',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'شروط سريعة للتأكد من جاهزيتك قبل التوجه للمستشفى',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...guidelines.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceContainer
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.divider,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(item.icon, color: AppColors.success, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  item.subtitle,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      context.push('/compatibility');
                    },
                    icon: const Icon(Icons.sync_alt_rounded, size: 18),
                    label: const Text('استعراض دليل توافق الفصائل'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _shareRequestSummary(BuildContext context, BloodRequestModel req) {
    final shareText =
        'نداء دم عاجل (${req.bloodType}) في ${req.hospitalName} - المطلوب ${req.unitsNeeded} أكياس دم. ${req.locationAddress}';
    Clipboard.setData(ClipboardData(text: shareText));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('تم نسخ تفاصيل نداء ${req.hospitalName} للمشاركة'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authProvider = context.watch<AuthProvider?>();
    final requestsProvider = context.watch<RequestsProvider?>();
    final donationsProvider = context.watch<DonationsProvider?>();
    final donorsProvider = context.watch<DonorsSearchProvider?>();
    final notificationsProvider = context.watch<NotificationsProvider?>();

    final currentUser = authProvider?.currentUser;
    final activeRequests = requestsProvider?.activeRequests ?? const [];
    final unreadNotifs = notificationsProvider?.unreadCount ?? 0;
    final filteredRequests = _filterRequests(activeRequests);

    final firstName = currentUser == null
        ? 'زائر الطوارئ'
        : currentUser.name.trim().split(RegExp(r'\s+')).first;
    final isAvailable = currentUser?.isAvailable ?? false;

    final areasCount = donorsProvider != null && donorsProvider.coveredAreasCount > 0
        ? '${donorsProvider.coveredAreasCount}'
        : '${AppConstants.aswanCities.length}';
    final successCount = '${donationsProvider?.totalCompletedOrConfirmed ?? 0}';
    final donorsCount = '${donorsProvider?.totalRegisteredDonors ?? 0}';

    return Scaffold(
      appBar: _buildAppBar(theme, isDark, unreadNotifs),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _handleRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGreetingRow(
                theme,
                isDark,
                firstName: firstName,
                isGuest: currentUser == null,
                isAvailable: isAvailable,
                onToggleAvailability: () async {
                  if (authProvider == null || !authProvider.isLoggedIn) {
                    context.push('/login-register?tab=login');
                    return;
                  }
                  await authProvider.toggleAvailability(!isAvailable);
                },
              ),
              const SizedBox(height: 16),
              if (currentUser?.isVerifiedStaff == true) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppColors.successContainer,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.success.withAlpha(110)),
                  ),
                  child: ListTile(
                    onTap: () => context.push('/verify-donation'),
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.success,
                      child: Icon(
                        Icons.qr_code_scanner_rounded,
                        color: Colors.white,
                      ),
                    ),
                    title: const Text(
                      'بوابة الطبيب الموثق: مسح كود متبرع (QR)',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: AppColors.onSuccessContainer,
                      ),
                    ),
                    subtitle: Text(
                      'اعتماد التبرعات الفعلية في ${currentUser!.staffHospital.isNotEmpty ? currentUser.staffHospital : 'المستشفى'}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.onSuccessContainer,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: AppColors.success,
                    ),
                  ),
                ),
              ],
              _buildHeroBanner(theme),
              const SizedBox(height: 22),
              _buildStatsSection(
                theme,
                isDark,
                areasCount: areasCount,
                successCount: successCount,
                donorsCount: donorsCount,
              ),
              const SizedBox(height: 22),
              _buildQuickServicesSection(theme, isDark),
              const SizedBox(height: 22),
              _buildBloodFilterSection(theme, isDark),
              const SizedBox(height: 22),
              _buildUrgentRequestsSection(
                theme,
                isDark,
                requestsProvider: requestsProvider,
                filteredRequests: filteredRequests,
              ),
              const SizedBox(height: 8),
              _buildEligibilityBanner(theme, isDark),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    ThemeData theme,
    bool isDark,
    int unreadNotifs,
  ) {
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 14,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      surfaceTintColor: Colors.transparent,
      title: Row(
        children: [
          Flexible(
            flex: 3,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: InkWell(
                onTap: () => _showLocationPickerSheet(context),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 17,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          _selectedLocation,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 17,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  AppConstants.appNameArabic,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 16.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'الإشعارات',
          onPressed: () => context.push('/notifications'),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none_rounded, size: 25),
              if (unreadNotifs > 0)
                PositionedDirectional(
                  end: 1,
                  top: 1,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color:
                            isDark ? AppColors.darkSurface : AppColors.surface,
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 6),
      ],
    );
  }

  Widget _buildGreetingRow(
    ThemeData theme,
    bool isDark, {
    required String firstName,
    required bool isGuest,
    required bool isAvailable,
    required VoidCallback onToggleAvailability,
  }) {
    final secondaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final statusColor = isGuest
        ? AppColors.primary
        : (isAvailable ? AppColors.success : secondaryColor);
    final statusLabel =
        isGuest ? 'تسجيل الدخول' : (isAvailable ? 'متصل الآن' : 'غير متاح');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'أهلاً بك، $firstName 👋',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'مستعد لإنقاذ حياة اليوم في أسوان؟',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: secondaryColor,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onToggleAvailability,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  statusLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroBanner(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.heroGradientEnd],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(65),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(42),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.emergency_rounded, color: Colors.white, size: 13),
                SizedBox(width: 5),
                Text(
                  'نداء مجتمعي عاجل',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'أنقذ حياة، تبرع بالدم اليوم',
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'كل قطرة تفرق، انضم إلى شبكة المتبرعين في أسوان لدعم بنوك الدم ومستشفيات المحافظة.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withAlpha(232),
              height: 1.45,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/search'),
                    icon: const Icon(Icons.volunteer_activism_outlined, size: 18),
                    label: const Text(
                      'تبرع الآن',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/create-request'),
                    icon: const Icon(
                      Icons.notifications_active_outlined,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'اطلب دم عاجل',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white.withAlpha(20),
                      side: BorderSide(
                        color: Colors.white.withAlpha(180),
                        width: 1.2,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(
    ThemeData theme,
    bool isDark, {
    required String areasCount,
    required String successCount,
    required String donorsCount,
  }) {
    final secondaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'إحصائيات المنظومة الحية',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sync_rounded, size: 14, color: secondaryColor),
                const SizedBox(width: 4),
                Text(
                  'محدث فورياً',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: secondaryColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatMiniCard(
                  icon: Icons.location_city_rounded,
                  value: areasCount,
                  label: 'منطقة مغطاة',
                  iconBgColor: isDark
                      ? AppColors.darkPrimaryContainer
                      : AppColors.primaryContainer,
                  iconColor: AppColors.primary,
                  valueColor: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatMiniCard(
                  icon: Icons.check_circle_outline_rounded,
                  value: successCount,
                  label: 'عملية ناجحة',
                  iconBgColor: AppColors.successContainer,
                  iconColor: AppColors.success,
                  valueColor:
                      isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatMiniCard(
                  icon: Icons.group_outlined,
                  value: donorsCount,
                  label: 'متبرع مسجل',
                  iconBgColor: isDark
                      ? AppColors.darkPrimaryContainer
                      : AppColors.primaryContainer,
                  iconColor: AppColors.primary,
                  valueColor: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickServicesSection(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'خدمات سريعة',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _QuickServiceTile(
                  icon: Icons.search_rounded,
                  label: 'بحث عن فصيلة',
                  iconBgColor: isDark
                      ? AppColors.darkPrimaryContainer
                      : AppColors.primaryContainer,
                  iconColor: AppColors.primary,
                  onTap: () => context.go('/search'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickServiceTile(
                  icon: Icons.map_outlined,
                  label: 'خريطة المشافي',
                  iconBgColor: isDark
                      ? AppColors.darkSurfaceContainer
                      : AppColors.surfaceVariant,
                  iconColor:
                      isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  onTap: () => context.go('/map'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickServiceTile(
                  icon: Icons.swap_horiz_rounded,
                  label: 'توافق الفصائل',
                  iconBgColor: isDark
                      ? AppColors.darkSurfaceContainer
                      : AppColors.surfaceVariant,
                  iconColor:
                      isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  onTap: () => context.push('/compatibility'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickServiceTile(
                  icon: Icons.emergency_rounded,
                  label: 'طلب استغاثة',
                  iconBgColor: AppColors.primary,
                  iconColor: Colors.white,
                  isHighlighted: true,
                  onTap: () => context.push('/create-request'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBloodFilterSection(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'الفصائل الأكثر طلباً',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => context.go('/search'),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  'عرض الكل',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _bloodFilters.map((type) {
              final isSelected = _selectedBloodFilter == type;
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedBloodFilter = type;
                    });
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (isDark
                              ? AppColors.darkPrimaryContainer
                              : AppColors.primaryContainer)
                          : (isDark ? AppColors.darkSurface : AppColors.surface),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : (isDark ? AppColors.darkBorder : AppColors.border),
                        width: isSelected ? 1.4 : 1.0,
                      ),
                    ),
                    child: Text(
                      type,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: isSelected
                            ? AppColors.primary
                            : (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary),
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildUrgentRequestsSection(
    ThemeData theme,
    bool isDark, {
    required RequestsProvider? requestsProvider,
    required List<BloodRequestModel> filteredRequests,
  }) {
    final status = requestsProvider?.status ?? ViewStatus.data;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'طلبات استغاثة عاجلة في أسوان',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkPrimaryContainer
                    : AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${filteredRequests.length} بلاغ الآن',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (status == ViewStatus.loading)
          const LoadingView(message: 'جاري تحميل طلبات الاستغاثة...')
        else if (status == ViewStatus.error)
          ErrorView(
            message: requestsProvider?.errorMessage ?? 'تعذر تحميل البلاغات',
            onRetry: () => requestsProvider?.reload(),
          )
        else if (filteredRequests.isEmpty)
          EmptyView(
            icon: Icons.check_circle_outline_rounded,
            title: 'لا توجد بلاغات عاجلة مطابقة حالياً',
            subtitle: 'يمكنك عرض جميع الفصائل أو تغيير النطاق الجغرافي.',
            actionLabel: 'عرض كل الفصائل',
            onAction: () {
              setState(() {
                _selectedBloodFilter = 'الكل';
                _selectedLocation = 'أسوان، مصر';
              });
            },
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredRequests.length,
            itemBuilder: (context, index) {
              final req = filteredRequests[index];
              return HospitalRequestCard(
                request: req,
                onDonatePressed: () => context.push('/request-details/${req.id}'),
                onTap: () => context.push('/request-details/${req.id}'),
                onSharePressed: () => _shareRequestSummary(context, req),
                onDirectionsPressed: () => context.go('/map'),
              );
            },
          ),
      ],
    );
  }

  Widget _buildEligibilityBanner(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.successContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.health_and_safety_outlined,
              color: AppColors.success,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'هل أنت مؤهل للتبرع؟',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'راجع الشروط الصحية البسيطة وتأكد من سلامتك قبل الانطلاق.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _showEligibilityGuideSheet(context),
            child: Text(
              'اقرأ الدليل',
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatMiniCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color iconBgColor;
  final Color iconColor;
  final Color valueColor;

  const _StatMiniCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconBgColor,
    required this.iconColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                color: valueColor,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color:
                  isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              fontSize: 10.5,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _QuickServiceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconBgColor;
  final Color iconColor;
  final VoidCallback onTap;
  final bool isHighlighted;

  const _QuickServiceTile({
    required this.icon,
    required this.label,
    required this.iconBgColor,
    required this.iconColor,
    required this.onTap,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isHighlighted
        ? (isDark
            ? AppColors.darkPrimaryContainer
            : AppColors.primaryContainer)
        : (isDark ? AppColors.darkSurface : AppColors.surface);

    final borderColor = isHighlighted
        ? AppColors.primary.withAlpha(85)
        : (isDark ? AppColors.darkBorder : AppColors.border);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isHighlighted
                      ? AppColors.primary
                      : (isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary),
                  fontWeight: isHighlighted ? FontWeight.w800 : FontWeight.w600,
                  fontSize: 11,
                  height: 1.25,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
