import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/state/view_state.dart';
import '../../models/blood_request_model.dart';
import '../../models/hospital_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/donors_search_provider.dart';
import '../../providers/hospitals_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

String _ltr(String text) => '\u202A$text\u202C';

String _foundTitle(int n) {
  if (n == 1) return 'تم العثور على متبرع متاح!';
  if (n == 2) return 'تم العثور على متبرعين متاحين!';
  if (n <= 10) return 'تم العثور على $n متبرعين متاحين!';
  return 'تم العثور على $n متبرعًا متاحًا!';
}

String _foundBody(int n) {
  if (n == 1) return 'لقد وجدنا متبرعًا واحدًا مطابقًا';
  if (n == 2) return 'لقد وجدنا متبرعين مطابقين';
  if (n <= 10) return 'لقد وجدنا $n متبرعين مطابقين';
  return 'لقد وجدنا $n متبرعًا مطابقًا';
}

String _lastDonationLabel(DateTime? lastDonationDate) {
  if (lastDonationDate == null) return 'لم يتبرع من قبل';
  final days = DateTime.now().difference(lastDonationDate).inDays;
  if (days < 30) return 'منذ $days يوم';
  final months = (days / 30).floor();
  if (months == 1) return 'منذ شهر';
  if (months == 2) return 'منذ شهرين';
  if (months <= 10) return 'منذ $months أشهر';
  return 'منذ $months شهرًا';
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  static const String routeName = '/search';

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const String _allAreasLabel = 'كل المناطق';
  static const List<String> _governorates = [
    'أسوان',
    'كوم أمبو',
    'إدفو',
    'دراو',
    'نصر النوبة',
  ];

  static const Map<String, List<String>> _areasByGovernorate = {
    'أسوان': [
      'طريق السادات',
      'منطقة أطلس',
      'المحمودية',
      'دراو',
      'كوم أمبو',
      'إدفو',
      'نصر النوبة',
    ],
    'كوم أمبو': ['كوم أمبو'],
    'إدفو': ['إدفو'],
    'دراو': ['دراو'],
    'نصر النوبة': ['نصر النوبة'],
  };

  String _governorate = 'أسوان';
  String _draftBloodType = 'O-';
  String _draftArea = _allAreasLabel;

  String _appliedGovernorate = 'أسوان';
  String _appliedBloodType = 'O-';
  String _appliedArea = _allAreasLabel;

  final Set<String> _requestedDonorIds = {};

  List<String> _areasFor(String governorate) =>
      [_allAreasLabel, ...?_areasByGovernorate[governorate]];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _runSearch();
    });
  }

  Future<void> _runSearch() async {
    final provider = context.read<DonorsSearchProvider?>();
    if (provider == null) return;

    setState(() {
      _appliedGovernorate = _governorate;
      _appliedBloodType = _draftBloodType;
      _appliedArea = _draftArea;
    });

    await provider.search(
      bloodType: _appliedBloodType,
      city: _appliedGovernorate == 'أسوان' ? 'أسوان' : _appliedGovernorate,
      area: _appliedArea,
    );
  }

  void _onGovernorateChanged(String? value) {
    if (value == null) return;
    setState(() {
      _governorate = value;
      _draftArea = _allAreasLabel;
    });
  }

  void _onAreaChanged(String? value) {
    if (value == null) return;
    setState(() => _draftArea = value);
  }

  void _onBloodTypeSelected(String bloodType) {
    setState(() => _draftBloodType = bloodType);
  }

  void _openCreateRequest() {
    final encoded = Uri.encodeComponent(_draftBloodType);
    context.push('/create-request?bloodType=$encoded');
  }

  Future<void> _onRequestDonation(UserModel donor) async {
    final theme = Theme.of(context);
    final authProvider = context.read<AuthProvider?>();
    final notificationsProvider = context.read<NotificationsProvider?>();
    final hospitalsProvider = context.read<HospitalsProvider?>();
    final requestsProvider = context.read<RequestsProvider?>();

    if (authProvider == null || !authProvider.isLoggedIn) {
      context.push('/login-register?tab=login');
      return;
    }

    if (authProvider.currentUser!.id == donor.id) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('لا يمكنك إرسال طلب تبرع إلى حسابك الشخصي'),
          ),
        );
      return;
    }

    if (_requestedDonorIds.contains(donor.id)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('تم إرسال طلب تبرع لهذا المتبرع بالفعل في هذه الجلسة'),
          ),
        );
      return;
    }

    final hospitals = hospitalsProvider?.hospitals ?? const <HospitalModel>[];
    HospitalModel? selectedHospital =
        hospitals.isNotEmpty ? hospitals.first : null;
    final noteController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'إرسال طلب تبرع مباشر',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'سيتم توجيه المتبرع ${donor.abbreviatedName} (${_ltr(donor.bloodType)}) '
                  'للمستشفى المحدد مع إمكانية القبول وإصدار تصريح QR مباشرة.',
                  style: theme.textTheme.bodyMedium,
                ),
                if (hospitals.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    'المستشفى / بنك الدم:',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<HospitalModel>(
                    initialValue: selectedHospital,
                    isExpanded: true,
                    items: hospitals
                        .map(
                          (h) => DropdownMenuItem<HospitalModel>(
                            value: h,
                            child: Text(
                              h.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedHospital = val);
                      }
                    },
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'ملاحظة للمتبرع (اختياري)',
                    hintText: 'مثال: قسم الطوارئ - الدور الأول',
                  ),
                ),
              ],
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(120, 42),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('إرسال الطلب'),
            ),
          ],
        ),
      ),
    );

    final noteText = noteController.text.trim();
    noteController.dispose();

    if (confirmed != true || !mounted) return;

    final requester = authProvider.currentUser!;
    final now = DateTime.now();
    final hospital = selectedHospital;
    final hospitalName = hospital?.name ?? 'مستشفى أسوان الجامعي';
    final requestId = 'req_direct_${now.microsecondsSinceEpoch}';

    bool sent = false;
    final directRequest = BloodRequestModel(
      id: requestId,
      hospitalId: hospital?.id ?? 'hosp_1',
      hospitalName: hospitalName,
      bloodType: donor.bloodType,
      unitsRequired: 1,
      urgency: 'urgent',
      contactName: requester.name,
      contactPhone: requester.phone,
      notes: noteText.isNotEmpty
          ? noteText
          : 'طلب تبرع مباشر موجّه من ${requester.name}',
      createdBy: requester.id,
      status: 'active',
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 6)),
      locationAddress: hospital?.address ?? 'أسوان',
      department: 'طلب تبرع مباشر',
      doctorName: requester.name,
      patientRoom: 'التنسيق المباشر مع المرافق',
      distanceKm: hospital?.distanceKm ?? 2.4,
    );

    final createdRequest =
        await requestsProvider?.createRequest(directRequest) ?? false;

    sent = await notificationsProvider?.sendDirectDonationRequest(
          targetDonorId: donor.id,
          bloodType: donor.bloodType,
          requesterName: requester.name,
          requesterPhone: requester.phone,
          hospitalName: hospitalName,
          distanceText: hospital != null ? '${hospital.distanceKm} كم' : null,
          relatedRequestId: createdRequest ? requestId : null,
          note: noteText,
        ) ??
        false;

    if (!mounted) return;
    if (sent) {
      setState(() {
        _requestedDonorIds.add(donor.id);
      });
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor:
              sent ? theme.colorScheme.primary : theme.colorScheme.error,
          content: Text(
            sent
                ? 'تم إرسال طلب التبرع إلى ${donor.abbreviatedName} في $hospitalName'
                : 'تعذر إرسال طلب التبرع، حاول مرة أخرى',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final searchProvider = context.watch<DonorsSearchProvider?>();
    final notificationsProvider = context.watch<NotificationsProvider?>();

    final results = searchProvider?.donors ?? const <UserModel>[];
    final status = searchProvider?.status ?? ViewStatus.data;
    final unreadCount = notificationsProvider?.unreadCount ?? 0;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                _SearchHeader(
                  unreadCount: unreadCount,
                  onBellTap: () => context.push('/notifications'),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      _buildTopSection(theme, isDark, results, status),
                      if (status == ViewStatus.loading)
                        const LoadingView(
                          message: 'جاري البحث عن المتبرعين...',
                        )
                      else if (status == ViewStatus.error)
                        ErrorView(
                          message: searchProvider?.errorMessage ??
                              'تعذر البحث عن المتبرعين',
                          onRetry: _runSearch,
                        )
                      else if (results.isEmpty)
                        const EmptyView(
                          icon: Icons.search_off_rounded,
                          title: 'لا يوجد متبرعون مطابقون حالياً',
                          subtitle:
                              'جرّب تغيير الفصيلة أو المنطقة، أو انشر طلب استغاثة ليصل لأقرب المتطوعين.',
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: results.length,
                          itemBuilder: (context, index) {
                            final donor = results[index];
                            final alreadyRequested =
                                _requestedDonorIds.contains(donor.id);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _DonorResultCard(
                                donor: donor,
                                alreadyRequested: alreadyRequested,
                                onRequest: () => _onRequestDonation(donor),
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
        ),
      ),
    );
  }

  Widget _buildTopSection(
    ThemeData theme,
    bool isDark,
    List<UserModel> results,
    ViewStatus status,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        _buildIntro(theme),
        const SizedBox(height: 24),
        _buildFilterCard(theme, isDark),
        const SizedBox(height: 16),
        if (status == ViewStatus.data && results.isNotEmpty) ...[
          _buildResultBanner(theme, isDark, results.length),
          const SizedBox(height: 12),
        ],
        _buildPrivacyCard(theme, isDark),
        const SizedBox(height: 24),
        _buildListHeader(theme, isDark),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildIntro(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.volunteer_activism,
              color: theme.colorScheme.primary,
              size: 20,
            ),
            const SizedBox(width: 6),
            Text(
              'شبكة المتطوعين',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'ابحث عن منقذ حياة',
          style: theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'ابحث عن المتبرعين المتطوعين في منطقتك بأسوان بسهولة وسرعة.',
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildFilterCard(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LabeledDropdown(
            label: 'المحافظة / المدينة',
            icon: Icons.location_city_rounded,
            value: _governorate,
            items: _governorates,
            onChanged: _onGovernorateChanged,
          ),
          const SizedBox(height: 16),
          _LabeledDropdown(
            label: 'المنطقة / الحي السكني',
            icon: Icons.near_me_outlined,
            value: _draftArea,
            items: _areasFor(_governorate),
            onChanged: _onAreaChanged,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'فصيلة الدم المطلوبة',
                  style: theme.textTheme.labelLarge,
                ),
              ),
              Text(
                '${_ltr(_draftBloodType)} محددة حالياً',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: AppConstants.bloodTypes
                .map(
                  (type) => _SearchBloodChip(
                    label: type,
                    selected: type == _draftBloodType,
                    onTap: () => _onBloodTypeSelected(type),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _runSearch,
              icon: const Icon(Icons.search_rounded, size: 20),
              label: const Text('ابحث الآن'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultBanner(ThemeData theme, bool isDark, int count) {
    final place = _appliedArea == _allAreasLabel
        ? 'محافظة $_appliedGovernorate'
        : '$_appliedArea، $_appliedGovernorate';

    final successBg = isDark
        ? AppColors.success.withAlpha(38)
        : AppColors.successContainer;
    final successFg =
        isDark ? AppColors.successContainer : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: successBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: successFg.withAlpha(90)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: successFg.withAlpha(46),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_circle_rounded, color: successFg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _foundTitle(count),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: successFg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_foundBody(count)} لفصيلة ${_ltr(_appliedBloodType)} '
                  'في $place.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard(ThemeData theme, bool isDark) {
    return Material(
      color: theme.colorScheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shield_outlined,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'لأسباب تتعلق بالخصوصية، يتم الاحتفاظ بتفاصيل المتبرع آمنة. '
                    'يرجى نشر طلب لإخطارهم فوراً.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: theme.colorScheme.outline),
          InkWell(
            onTap: _openCreateRequest,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.campaign_outlined,
                    color: theme.colorScheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'نشر طلب استغاثة',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListHeader(ThemeData theme, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'المتبرعون الجاهزون بالقرب منك',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'تم التحقق طبياً',
            style: theme.textTheme.labelMedium,
          ),
        ),
      ],
    );
  }
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({
    required this.unreadCount,
    required this.onBellTap,
  });

  final int unreadCount;
  final VoidCallback onBellTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(bottom: BorderSide(color: theme.colorScheme.outline)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.location_on_outlined,
            color: theme.colorScheme.primary,
            size: 28,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appNameArabic,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'شبكة التبرع المركزية',
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onBellTap,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.notifications_none_rounded,
                  color: theme.colorScheme.onSurface,
                ),
                if (unreadCount > 0)
                  PositionedDirectional(
                    top: 0,
                    end: 2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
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

class _LabeledDropdown extends StatelessWidget {
  const _LabeledDropdown({
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    dropdownColor: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: theme.textTheme.bodyMedium?.color,
                    ),
                    style: theme.textTheme.titleMedium,
                    items: items
                        .map(
                          (item) => DropdownMenuItem<String>(
                            value: item,
                            child: Text(item),
                          ),
                        )
                        .toList(),
                    onChanged: onChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchBloodChip extends StatelessWidget {
  const _SearchBloodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground =
        selected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface;

    return Material(
      color: selected ? theme.colorScheme.primary : theme.colorScheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.outline,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: theme.colorScheme.onPrimary,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonorResultCard extends StatelessWidget {
  const _DonorResultCard({
    required this.donor,
    required this.alreadyRequested,
    required this.onRequest,
  });

  final UserModel donor;
  final bool alreadyRequested;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final successBg = isDark
        ? AppColors.success.withAlpha(38)
        : AppColors.successContainer;
    final successFg =
        isDark ? AppColors.successContainer : AppColors.success;

    final distanceLabel = donor.distanceKm == donor.distanceKm.roundToDouble()
        ? donor.distanceKm.toInt().toString()
        : donor.distanceKm.toStringAsFixed(1);

    final initials = donor.abbreviatedName;
    final place = donor.area.isNotEmpty ? '${donor.area}، ${donor.city}' : donor.city;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                        border: Border.all(color: theme.colorScheme.outline),
                      ),
                      child: Text(
                        initials,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'المتبرع: $initials',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withAlpha(32),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'فصيلة ${_ltr(donor.bloodType)}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.place_outlined,
                                size: 15,
                                color: theme.textTheme.bodyMedium?.color,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '$place • يبعد $distanceLabel كم',
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: successBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: successFg,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'متاح الآن',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: successFg,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Divider(height: 24, color: theme.colorScheme.outline),
                Row(
                  children: [
                    Icon(Icons.history_rounded, size: 18, color: successFg),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: 'آخر تبرع: ',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                          children: [
                            TextSpan(
                              text: _lastDonationLabel(donor.lastDonationDate),
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: alreadyRequested ? null : onRequest,
                      icon: Icon(
                        alreadyRequested
                            ? Icons.check_rounded
                            : Icons.send_rounded,
                        size: 16,
                      ),
                      label: Text(alreadyRequested ? 'تم الطلب' : 'طلب تبرع'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            child: Container(width: 4, color: theme.colorScheme.primary),
          ),
        ],
      ),
    );
  }
}
