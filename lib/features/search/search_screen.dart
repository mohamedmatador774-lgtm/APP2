// lib/features/search/search_screen.dart
//
// شاشة "البحث عن متبرعين" (_3) — route: /search
//
// الملف self-contained عمداً (مفيش imports غير material) عشان يشتغل ويعدّي
// flutter analyze قبل الدمج. كل نقطة محتاجة مراجعة مع الريبو موسومة بـ:
//   // INTEGRATION:
// ابحثي عن الكلمة دي في الملف وهتلاقي كل نقاط الدمج.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// INTEGRATION: لو الريبو فيه ملف للـ route names (AppRoutes مثلاً) استخدميه بدل الثوابت دي.
const String _kCreateRequestRoute = '/create-request';

// INTEGRATION: لو الـ ThemeData في الريبو بيحدد خط Cairo خلاص، الثابت ده
// مش بيضر (نفس الخط). لو بتستخدمي google_fonts بدّلي _cairo() بـ GoogleFonts.cairo().
const String _kFontFamily = 'Cairo';

TextStyle _cairo(
  Color color,
  double size, {
  FontWeight weight = FontWeight.w500,
  double? height,
}) {
  return TextStyle(
    fontFamily: _kFontFamily,
    color: color,
    fontSize: size,
    fontWeight: weight,
    height: height,
  );
}

/// يحوّل النص لاتجاه LTR داخل جملة RTL، عشان "O-" ما تتعكسش وتبان "-O".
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

// ───────────────────────────────────────────────────────────────────────────
// الشاشة
// ───────────────────────────────────────────────────────────────────────────

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  static const String routeName = '/search';

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // الاختيارات الحالية في الفلتر (لسه ما اتطبقتش لحد الضغط على "ابحث الآن").
  String _governorate = SearchMockData.defaultGovernorate;
  String _draftBloodType = 'O-';
  String _draftArea = SearchMockData.allAreasLabel;

  // الفلتر المطبّق فعلياً على النتائج المعروضة.
  late String _appliedGovernorate;
  late String _appliedBloodType;
  late String _appliedArea;
  late List<SearchDonor> _results;

  @override
  void initState() {
    super.initState();
    _commitFilters();
  }

  void _commitFilters() {
    _appliedGovernorate = _governorate;
    _appliedBloodType = _draftBloodType;
    _appliedArea = _draftArea;
    // INTEGRATION: استبدلي السطر ده باستدعاء الـ repository/provider/bloc الفعلي.
    _results = SearchMockData.search(
      governorate: _appliedGovernorate,
      bloodType: _appliedBloodType,
      area: _appliedArea,
    );
  }

  void _onGovernorateChanged(String? value) {
    if (value == null) return;
    setState(() {
      _governorate = value;
      _draftArea = SearchMockData.allAreasLabel;
    });
  }

  void _onAreaChanged(String? value) {
    if (value == null) return;
    setState(() => _draftArea = value);
  }

  void _onBloodTypeSelected(String bloodType) {
    setState(() => _draftBloodType = bloodType);
  }

  void _onSearch() => setState(_commitFilters);

  void _openCreateRequest() {
    // INTEGRATION: لو المشروع بيستخدم go_router خليها context.push('/create-request').
    context.push(_kCreateRequestRoute);
  }

  Future<void> _onRequestDonation(SearchDonor donor) async {
    final colors = _SearchColors.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'تأكيد طلب التبرع',
            style: _cairo(colors.textPrimary, 18, weight: FontWeight.w800),
          ),
          content: Text(
            'هل تريد إرسال طلب تبرع بفصيلة ${_ltr(donor.bloodType)} '
            'إلى المتبرع ${donor.initials}؟',
            style: _cairo(colors.textSecondary, 14, height: 1.6),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'إلغاء',
                style: _cairo(colors.textSecondary, 14,
                    weight: FontWeight.w700),
              ),
            ),
            _PrimaryButton(
              label: 'تأكيد الطلب',
              compact: true,
              colors: colors,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    // INTEGRATION: هنا مكان استدعاء إرسال الطلب الحقيقي (API / provider).
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: colors.primary,
          content: Text(
            'تم إرسال طلب التبرع إلى المتبرع ${donor.initials}',
            style: _cairo(Colors.white, 14, weight: FontWeight.w600),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = _SearchColors.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        // INTEGRATION: لو الشاشة جوه shell فيه Scaffold + BottomNavigationBar
        // (الرئيسية/البحث/الخريطة/الطلبات/حسابي)، شيلي الـ Scaffold ده واستبدليه بـ Material/ColoredBox.
        backgroundColor: colors.background,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  _SearchHeader(
                    colors: colors,
                    // TODO(search): اربطيه بشاشة الإشعارات لما تتوفر.
                    onBellTap: () {},
                  ),
                  Expanded(
                    // العنصر الأول = الفلتر + الرسائل، والباقي = كروت المتبرعين (lazy).
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: _results.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) return _buildTopSection(colors);
                        final donor = _results[index - 1];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _DonorCard(
                            donor: donor,
                            colors: colors,
                            onRequest: () => _onRequestDonation(donor),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopSection(_SearchColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        _buildIntro(c),
        const SizedBox(height: 24),
        _buildFilterCard(c),
        const SizedBox(height: 16),
        if (_results.isNotEmpty) ...[
          _buildResultBanner(c),
          const SizedBox(height: 12),
        ],
        _buildPrivacyCard(c),
        const SizedBox(height: 24),
        _buildListHeader(c),
        const SizedBox(height: 12),
        if (_results.isEmpty) _buildEmptyState(c),
      ],
    );
  }

  Widget _buildIntro(_SearchColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.volunteer_activism, color: c.primary, size: 20),
            const SizedBox(width: 6),
            Text(
              'شبكة المتطوعين',
              style: _cairo(c.primary, 13, weight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'ابحث عن منقذ حياة',
          style: _cairo(c.textPrimary, 28, weight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'ابحث عن المتبرعين المتطوعين في منطقتك بأسوان بسهولة وسرعة.',
          style: _cairo(c.textSecondary, 15, height: 1.6),
        ),
      ],
    );
  }

  Widget _buildFilterCard(_SearchColors c) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LabeledDropdown(
            label: 'المحافظة / المدينة',
            icon: Icons.location_city_rounded,
            value: _governorate,
            items: SearchMockData.governorates,
            onChanged: _onGovernorateChanged,
            colors: c,
          ),
          const SizedBox(height: 16),
          _LabeledDropdown(
            label: 'المنطقة / الحي السكني',
            icon: Icons.near_me_outlined,
            value: _draftArea,
            items: SearchMockData.areasFor(_governorate),
            onChanged: _onAreaChanged,
            colors: c,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'فصيلة الدم المطلوبة',
                  style: _cairo(c.textPrimary, 13, weight: FontWeight.w600),
                ),
              ),
              Text(
                '${_ltr(_draftBloodType)} محددة حالياً',
                style: _cairo(c.primary, 11, weight: FontWeight.w700),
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
            children: SearchMockData.bloodTypes
                .map(
                  (type) => _BloodTypeChip(
                    label: type,
                    selected: type == _draftBloodType,
                    colors: c,
                    onTap: () => _onBloodTypeSelected(type),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          _PrimaryButton(
            label: 'ابحث الآن',
            icon: Icons.search_rounded,
            colors: c,
            onPressed: _onSearch,
          ),
        ],
      ),
    );
  }

  Widget _buildResultBanner(_SearchColors c) {
    final count = _results.length;
    final place = _appliedArea == SearchMockData.allAreasLabel
        ? 'محافظة $_appliedGovernorate'
        : '$_appliedArea، $_appliedGovernorate';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.successBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.successBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: c.successFg.withAlpha(46),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_circle_rounded, color: c.successFg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _foundTitle(count),
                  style: _cairo(c.successFg, 18, weight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_foundBody(count)} لفصيلة ${_ltr(_appliedBloodType)} '
                  'في $place.',
                  style: _cairo(c.textSecondary, 14, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard(_SearchColors c) {
    return Material(
      color: c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, color: c.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'لأسباب تتعلق بالخصوصية، يتم الاحتفاظ بتفاصيل المتبرع آمنة. '
                    'يرجى نشر طلب لإخطارهم فوراً.',
                    style: _cairo(c.textSecondary, 12.5, height: 1.7),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: c.border),
          InkWell(
            onTap: _openCreateRequest,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.campaign_outlined, color: c.primary, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'نشر طلب استغاثة',
                    style: _cairo(c.primary, 13, weight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListHeader(_SearchColors c) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'المتبرعون الجاهزون بالقرب منك',
            style: _cairo(c.textPrimary, 17, weight: FontWeight.w800),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: c.mutedBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'تم التحقق طبياً',
            style: _cairo(c.textSecondary, 11, weight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(_SearchColors c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: c.primary.withAlpha(30),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.search_off_rounded, color: c.primary, size: 36),
          ),
          const SizedBox(height: 16),
          Text(
            'لا يوجد متبرعون مطابقون حالياً',
            textAlign: TextAlign.center,
            style: _cairo(c.textPrimary, 16, weight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'جرّب تغيير الفصيلة أو المنطقة، أو انشر طلب استغاثة '
            'ليصل لأقرب المتطوعين.',
            textAlign: TextAlign.center,
            style: _cairo(c.textSecondary, 13, height: 1.7),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
// Widgets محلية
// INTEGRATION: لو الريبو فيه BloodTypeChip / DonorCard / PrimaryButton مشتركين،
// امسحي النسخ المحلية (_BloodTypeChip / _DonorCard / _PrimaryButton) واستخدمي
// الأصلية. الأسماء المحلية بـ underscore فمش هتتعارض مع الـ imports.
// ───────────────────────────────────────────────────────────────────────────

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({required this.colors, required this.onBellTap});

  final _SearchColors colors;
  final VoidCallback onBellTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Row(
        children: [
          Icon(Icons.location_on_outlined, color: colors.primary, size: 28),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'نبض الحياة - أسوان',
                style: _cairo(colors.primary, 20, weight: FontWeight.w800),
              ),
              Text(
                'شبكة التبرع المركزية',
                style: _cairo(colors.textSecondary, 11),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: onBellTap,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(Icons.notifications_none_rounded,
                    color: colors.textPrimary),
                PositionedDirectional(
                  top: 0,
                  end: 2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colors.primary,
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
    required this.colors,
  });

  final String label;
  final IconData icon;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final _SearchColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: _cairo(colors.textPrimary, 13, weight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: colors.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Icon(icon, color: colors.primary, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    dropdownColor: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: colors.textSecondary,
                    ),
                    style: _cairo(colors.textPrimary, 15,
                        weight: FontWeight.w600),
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

/// شريحة اختيار فصيلة الدم (قابلة للتحديد).
class _BloodTypeChip extends StatelessWidget {
  const _BloodTypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.colors,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final _SearchColors colors;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : colors.textPrimary;

    return Material(
      color: selected ? colors.primary : colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? colors.primary : colors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                textDirection: TextDirection.ltr,
                style: _cairo(foreground, 15, weight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// بادج صغير لفصيلة الدم داخل كارت المتبرع.
class _BloodTypeBadge extends StatelessWidget {
  const _BloodTypeBadge({required this.label, required this.colors});

  final String label;
  final _SearchColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colors.primary.withAlpha(32),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'فصيلة ${_ltr(label)}',
        style: _cairo(colors.primary, 11, weight: FontWeight.w700),
      ),
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge({required this.colors});

  final _SearchColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.successBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: colors.successFg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'متاح الآن',
            style: _cairo(colors.successFg, 11, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _DonorCard extends StatelessWidget {
  const _DonorCard({
    required this.donor,
    required this.colors,
    required this.onRequest,
  });

  final SearchDonor donor;
  final _SearchColors colors;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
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
                    _InitialsAvatar(initials: donor.initials, colors: colors),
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
                                'المتبرع: ${donor.initials}',
                                style: _cairo(colors.textPrimary, 16,
                                    weight: FontWeight.w800),
                              ),
                              _BloodTypeBadge(
                                label: donor.bloodType,
                                colors: colors,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.place_outlined,
                                  size: 15, color: colors.textSecondary),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${donor.area}، ${donor.governorate} '
                                  '• يبعد ${donor.distanceLabel} كم',
                                  overflow: TextOverflow.ellipsis,
                                  style: _cairo(colors.textSecondary, 12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _AvailabilityBadge(colors: colors),
                  ],
                ),
                Divider(height: 24, color: colors.border),
                Row(
                  children: [
                    Icon(Icons.history_rounded,
                        size: 18, color: colors.successFg),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: 'آخر تبرع: ',
                          style: _cairo(colors.textSecondary, 12),
                          children: [
                            TextSpan(
                              text: donor.lastDonationLabel,
                              style: _cairo(colors.textPrimary, 12,
                                  weight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _PrimaryButton(
                      label: 'طلب تبرع',
                      icon: Icons.send_rounded,
                      compact: true,
                      colors: colors,
                      onPressed: onRequest,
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
            child: Container(width: 4, color: colors.primary),
          ),
        ],
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.initials, required this.colors});

  final String initials;
  final _SearchColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.mutedBackground,
        shape: BoxShape.circle,
        border: Border.all(color: colors.border),
      ),
      child: Text(
        initials,
        style: _cairo(colors.textPrimary, 13, weight: FontWeight.w700),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    required this.colors,
    this.icon,
    this.compact = false,
  });

  final String label;
  final VoidCallback onPressed;
  final _SearchColors colors;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = ElevatedButton.styleFrom(
      backgroundColor: colors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      minimumSize: Size(compact ? 0 : double.infinity, compact ? 40 : 56),
      padding: EdgeInsets.symmetric(horizontal: compact ? 18 : 24),
      shape: const StadiumBorder(),
      textStyle: _cairo(
        Colors.white,
        compact ? 13 : 16,
        weight: FontWeight.w700,
      ),
    );

    if (icon == null) {
      return ElevatedButton(
        style: style,
        onPressed: onPressed,
        child: Text(label),
      );
    }

    return ElevatedButton.icon(
      style: style,
      onPressed: onPressed,
      icon: Icon(icon, size: compact ? 16 : 20),
      label: Text(label),
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
// الألوان (Light / Dark)
// INTEGRATION: لو عندكم AppColors أو ColorScheme معرّف في الثيم، اربطي الحقول
// دي بيه بدل القيم الثابتة.
// ───────────────────────────────────────────────────────────────────────────

class _SearchColors {
  const _SearchColors({
    required this.primary,
    required this.background,
    required this.surface,
    required this.mutedBackground,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.successBg,
    required this.successBorder,
    required this.successFg,
  });

  factory _SearchColors.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? _dark : _light;
  }

  final Color primary;
  final Color background;
  final Color surface;
  final Color mutedBackground;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color successBg;
  final Color successBorder;
  final Color successFg;

  static const _SearchColors _light = _SearchColors(
    primary: Color(0xFFD62D2D),
    background: Color(0xFFFFFAFA),
    surface: Colors.white,
    mutedBackground: Color(0xFFF3EEEE),
    border: Color(0xFFEADDDD),
    textPrimary: Color(0xFF1F1A1A),
    textSecondary: Color(0xFF6B6262),
    successBg: Color(0xFFEAF7EE),
    successBorder: Color(0xFFBFE3C8),
    successFg: Color(0xFF1B7A3A),
  );

  static const _SearchColors _dark = _SearchColors(
    primary: Color(0xFFE53935),
    background: Color(0xFF121212),
    surface: Color(0xFF1E1E1E),
    mutedBackground: Color(0xFF2A2A2A),
    border: Color(0xFF333333),
    textPrimary: Color(0xFFF2F2F2),
    textSecondary: Color(0xFFB0B0B0),
    successBg: Color(0xFF14301C),
    successBorder: Color(0xFF245A33),
    successFg: Color(0xFF6FD58A),
  );
}

// ───────────────────────────────────────────────────────────────────────────
// Model + Mock data (placeholder منظم)
// INTEGRATION: انقلي الجزء ده لملف الـ mock/model المشترك، واستبدلي
// SearchDonor بالـ DonorModel الحقيقي، وSearchMockData.search بالـ repository.
// ───────────────────────────────────────────────────────────────────────────

class SearchDonor {
  const SearchDonor({
    required this.id,
    required this.initials,
    required this.bloodType,
    required this.governorate,
    required this.area,
    required this.distanceKm,
    required this.lastDonationMonths,
    this.isAvailable = true,
  });

  final String id;
  final String initials;
  final String bloodType;
  final String governorate;
  final String area;
  final double distanceKm;
  final int lastDonationMonths;
  final bool isAvailable;

  String get distanceLabel => distanceKm == distanceKm.roundToDouble()
      ? distanceKm.toInt().toString()
      : distanceKm.toStringAsFixed(1);

  String get lastDonationLabel {
    final m = lastDonationMonths;
    if (m == 1) return 'منذ شهر';
    if (m == 2) return 'منذ شهرين';
    if (m <= 10) return 'منذ $m أشهر';
    return 'منذ $m شهرًا';
  }
}

class SearchMockData {
  SearchMockData._();

  static const String allAreasLabel = 'كل المناطق';
  static const String defaultGovernorate = 'أسوان';

  static const List<String> bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  static const List<String> governorates = [defaultGovernorate];

  static const Map<String, List<String>> areasByGovernorate = {
    defaultGovernorate: [
      'طريق السادات',
      'منطقة أطلس',
      'دراو',
      'كوم أمبو',
      'إدفو',
      'نصر النوبة',
    ],
  };

  static List<String> areasFor(String governorate) =>
      [allAreasLabel, ...?areasByGovernorate[governorate]];

  static const List<SearchDonor> donors = [
    SearchDonor(
      id: 'd01',
      initials: 'م. ك.',
      bloodType: 'O-',
      governorate: 'أسوان',
      area: 'منطقة أطلس',
      distanceKm: 1.8,
      lastDonationMonths: 4,
    ),
    SearchDonor(
      id: 'd02',
      initials: 'ع. ج.',
      bloodType: 'O-',
      governorate: 'أسوان',
      area: 'دراو',
      distanceKm: 14,
      lastDonationMonths: 6,
    ),
    SearchDonor(
      id: 'd03',
      initials: 'أ. س.',
      bloodType: 'O-',
      governorate: 'أسوان',
      area: 'طريق السادات',
      distanceKm: 0.9,
      lastDonationMonths: 3,
    ),
    SearchDonor(
      id: 'd04',
      initials: 'ط. د.',
      bloodType: 'O-',
      governorate: 'أسوان',
      area: 'كوم أمبو',
      distanceKm: 40,
      lastDonationMonths: 4,
    ),
    SearchDonor(
      id: 'd05',
      initials: 'ب. ل.',
      bloodType: 'O-',
      governorate: 'أسوان',
      area: 'إدفو',
      distanceKm: 105,
      lastDonationMonths: 2,
      isAvailable: false,
    ),
    SearchDonor(
      id: 'd06',
      initials: 'ن. ح.',
      bloodType: 'A+',
      governorate: 'أسوان',
      area: 'طريق السادات',
      distanceKm: 2.4,
      lastDonationMonths: 5,
    ),
    SearchDonor(
      id: 'd07',
      initials: 'ي. م.',
      bloodType: 'A+',
      governorate: 'أسوان',
      area: 'كوم أمبو',
      distanceKm: 42,
      lastDonationMonths: 8,
    ),
    SearchDonor(
      id: 'd08',
      initials: 'ر. ق.',
      bloodType: 'A-',
      governorate: 'أسوان',
      area: 'كوم أمبو',
      distanceKm: 41,
      lastDonationMonths: 6,
    ),
    SearchDonor(
      id: 'd09',
      initials: 'ه. ع.',
      bloodType: 'B+',
      governorate: 'أسوان',
      area: 'منطقة أطلس',
      distanceKm: 2.1,
      lastDonationMonths: 4,
    ),
    SearchDonor(
      id: 'd10',
      initials: 'د. ع.',
      bloodType: 'B+',
      governorate: 'أسوان',
      area: 'طريق السادات',
      distanceKm: 1.5,
      lastDonationMonths: 10,
    ),
    SearchDonor(
      id: 'd11',
      initials: 'م. ز.',
      bloodType: 'B-',
      governorate: 'أسوان',
      area: 'إدفو',
      distanceKm: 105,
      lastDonationMonths: 7,
    ),
    SearchDonor(
      id: 'd12',
      initials: 'س. ر.',
      bloodType: 'AB+',
      governorate: 'أسوان',
      area: 'دراو',
      distanceKm: 15,
      lastDonationMonths: 9,
    ),
    SearchDonor(
      id: 'd13',
      initials: 'ك. ص.',
      bloodType: 'AB-',
      governorate: 'أسوان',
      area: 'منطقة أطلس',
      distanceKm: 2.7,
      lastDonationMonths: 12,
    ),
    SearchDonor(
      id: 'd14',
      initials: 'ف. ن.',
      bloodType: 'O+',
      governorate: 'أسوان',
      area: 'طريق السادات',
      distanceKm: 1.2,
      lastDonationMonths: 3,
    ),
    SearchDonor(
      id: 'd15',
      initials: 'ح. ب.',
      bloodType: 'O+',
      governorate: 'أسوان',
      area: 'نصر النوبة',
      distanceKm: 45,
      lastDonationMonths: 5,
    ),
  ];

  /// المتاحين فقط، مطابقين للفصيلة والمنطقة، مرتبين بالأقرب.
  static List<SearchDonor> search({
    required String governorate,
    required String bloodType,
    required String area,
  }) {
    final results = donors
        .where(
          (d) =>
              d.isAvailable &&
              d.governorate == governorate &&
              d.bloodType == bloodType &&
              (area == allAreasLabel || d.area == area),
        )
        .toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return results;
  }
}