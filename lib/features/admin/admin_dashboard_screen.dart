
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const Color _primary = Color(0xFFAF101A);
const Color _background = Color(0xFFFCF9F8);
const Color _surface = Colors.white;
const Color _text = Color(0xFF1B1C1C);
const Color _muted = Color(0xFF757575);
const Color _border = Color(0xFFE8E2E1);
const Color _green = Color(0xFF11651D);
const Color _redLight = Color(0xFFFFDAD6);

// بيانات طلب الاستغاثة
class EmergencyRequest {
  final String hospital;
  final String department;
  final String distance;
  final String bloodType;
  final String quantity;
  final String reason;

  const EmergencyRequest({
    required this.hospital,
    required this.department,
    required this.distance,
    required this.bloodType,
    required this.quantity,
    required this.reason,
  });
}

// بيانات طلب اعتماد الكادر
class VerificationRequest {
  final String name;
  final String license;
  final String job;
  final String hospital;

  const VerificationRequest({
    required this.name,
    required this.license,
    required this.job,
    required this.hospital,
  });
}

// بيانات فصيلة الدم
class BloodStock {
  final String type;
  final String quantity;
  final bool isLow;

  const BloodStock({
    required this.type,
    required this.quantity,
    this.isLow = false,
  });
}

// بيانات مخزون المستشفى
class HospitalInventory {
  final String name;
  final String location;
  final String status;
  final Color statusColor;
  final List<BloodStock> bloodStocks;

  const HospitalInventory({
    required this.name,
    required this.location,
    required this.status,
    required this.statusColor,
    required this.bloodStocks,
  });
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  // قائمة طلبات الاستغاثة
  final List<EmergencyRequest> _emergencyRequests = [
    const EmergencyRequest(
      hospital: 'مستشفى كوم أمبو المركزي',
      department: 'قسم الطوارئ والجراحة',
      distance: '42 كم من أسوان',
      bloodType: 'A+',
      quantity: '4 أكياس كرات دم حمراء',
      reason: 'حادث تصادم - نزيف حاد',
    ),
  ];

  // قائمة طلبات اعتماد الكوادر
  final List<VerificationRequest> _verificationRequests = [
    const VerificationRequest(
      name: 'د. هاني سليم عبد الرحيم',
      license: 'نقابة الأطباء #84102',
      job: 'نائب جراحة العظام',
      hospital: 'مستشفى دراو المركزي',
    ),
    const VerificationRequest(
      name: 'د. أحمد محمد حسن',
      license: 'نقابة الأطباء #84115',
      job: 'أخصائي تحاليل طبية',
      hospital: 'مستشفى أسوان الجامعي',
    ),
  ];

  // بيانات مخزون المستشفيات
  final List<HospitalInventory> _hospitals = [
    const HospitalInventory(
      name: 'مستشفى أسوان الجامعي',
      location: 'بنك الدم الرئيسي • مدينة أسوان الجديدة',
      status: 'مستقر (78%)',
      statusColor: _green,
      bloodStocks: [
        BloodStock(type: 'A+', quantity: '38 كيس'),
        BloodStock(type: 'O+', quantity: '52 كيس'),
        BloodStock(type: 'B+', quantity: '14 كيس'),
        BloodStock(type: 'O-', quantity: '2 كيس', isLow: true),
      ],
    ),
    HospitalInventory(
      name: 'مستشفى الصداقة التخصصي',
      location: 'حي جنوب • أسوان',
      status: 'متوسط (51%)',
      statusColor: const Color(0xFFB56A12),
      bloodStocks: const [
        BloodStock(type: 'AB+', quantity: '11 كيس'),
        BloodStock(type: 'A-', quantity: '6 أكياس'),
        BloodStock(type: 'B-', quantity: '1 كيس', isLow: true),
        BloodStock(type: 'O+', quantity: '22 كيس'),
      ],
    ),
    const HospitalInventory(
      name: 'بنك دم مستشفى الحميات',
      location: 'طريق السادات • أسوان',
      status: 'حرج (29%)',
      statusColor: _primary,
      bloodStocks: [
        BloodStock(type: 'A+', quantity: '5 أكياس', isLow: true),
        BloodStock(type: 'O+', quantity: '8 أكياس'),
        BloodStock(type: 'B-', quantity: '1 كيس', isLow: true),
        BloodStock(type: 'O-', quantity: '0 كيس', isLow: true),
      ],
    ),
  ];

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // اعتماد أو رفض طلب الاستغاثة
  void _handleEmergency(int index, bool approved) {
    setState(() {
      _emergencyRequests.removeAt(index);
    });

    _showMessage(
      approved
          ? 'تم اعتماد طلب الاستغاثة بنجاح'
          : 'تم رفض طلب الاستغاثة',
    );
  }

  // اعتماد أو رفض طلب الكادر
  void _handleVerification(int index, bool approved) {
    setState(() {
      _verificationRequests.removeAt(index);
    });

    _showMessage(
      approved
          ? 'تم اعتماد طلب الكادر بنجاح'
          : 'تم رفض طلب الكادر',
    );
  }

  // Dialog تأكيد بث تنبيه الطوارئ
  Future<void> _confirmEmergencyBroadcast() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: _primary),
              SizedBox(width: 8),
              Expanded(child: Text('تأكيد بث تنبيه الطوارئ')),
            ],
          ),
          content: const Text(
            'هل أنت متأكد من بث تنبيه طوارئ عام لجميع متبرعي محافظة أسوان؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _primary,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('تأكيد البث'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (confirmed == true) {
      _showMessage('تم تأكيد بث التنبيه تجريبيًا');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _background,
        body: SafeArea(
          child: Column(
            children: [
              _header(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1050),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _pageTitle(),
                          const SizedBox(height: 16),

                          _statsSection(),
                          const SizedBox(height: 26),

                          _sectionTitle(
                            'طلبات الاستغاثة بانتظار الاعتماد',
                            trailing:
                                '${_emergencyRequests.length} طلب فوري',
                            alert: true,
                          ),
                          const SizedBox(height: 12),
                          _emergencySection(),

                          const SizedBox(height: 26),

                          _sectionTitle(
                            'طلبات اعتماد الكوادر والمراكز',
                            trailing:
                                '${_verificationRequests.length} بانتظار المراجعة',
                          ),
                          const SizedBox(height: 12),
                          _verificationSection(),

                          const SizedBox(height: 26),

                          _sectionTitle(
                            'حالة مخزون بنوك دم المحافظة',
                            trailing: 'عرض تفصيلي',
                          ),
                          const SizedBox(height: 12),
                          _inventorySection(),

                          const SizedBox(height: 26),

                          _sectionTitle('إجراءات الإدارة السريعة'),
                          const SizedBox(height: 12),
                          _quickActions(),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _bottomNavigation(),
            ],
          ),
        ),
      ),
    );
  }

  // Header
  Widget _header() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      decoration: const BoxDecoration(
        color: _surface,
        border: Border(bottom: BorderSide(color: _border)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _redLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.favorite,
              color: _primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'نبض الحياة - أسوان',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _text,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'لوحة تحكم الإدارة',
                  style: TextStyle(fontSize: 12, color: _muted),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => context.push('/notifications'),
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: _text,
            ),
          ),
          const CircleAvatar(
            radius: 19,
            backgroundColor: _redLight,
            child: Icon(Icons.person, color: _primary),
          ),
        ],
      ),
    );
  }

  // Page title
  Widget _pageTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'لوحة التحكم والمتابعة الميدانية',
          style: TextStyle(
            color: _primary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            const Expanded(
              child: Text(
                'مؤشرات بنوك الدم بأسوان',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: _text,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF0EDED),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'تحديث: منذ 3 دقائق',
                style: TextStyle(fontSize: 10, color: _muted),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Statistics cards
  Widget _statsSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 700;
        final cardWidth = wide
            ? (constraints.maxWidth - 36) / 4
            : (constraints.maxWidth - 12) / 2;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: cardWidth,
              child: _statCard(
                title: 'المتبرعون المسجلون',
                value: '3,420',
                subtitle: '+12% نمو هذا الشهر',
                icon: Icons.groups_outlined,
                color: _green,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _statCard(
                title: 'استغاثات نشطة',
                value: '04',
                subtitle: 'حالات حرجة',
                icon: Icons.emergency_outlined,
                color: _primary,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _statCard(
                title: 'عجز فصائل حرج',
                value: 'O-   B-',
                subtitle: 'تنبيه بنقص حاد بالرصيد',
                icon: Icons.bloodtype_outlined,
                color: _primary,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _statCard(
                title: 'المنظومة الطبية',
                value: '12',
                subtitle: 'مستشفى ومركز معتمد',
                icon: Icons.local_hospital_outlined,
                color: _green,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 145),
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: _muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            value,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: color == _primary ? _primary : _text,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Section title
  Widget _sectionTitle(
    String title, {
    String? trailing,
    bool alert = false,
  }) {
    return Row(
      children: [
        if (alert) ...[
          Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: _primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _text,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: alert ? _primary : _muted,
            ),
          ),
      ],
    );
  }

  // Emergency requests list and empty state
  Widget _emergencySection() {
    if (_emergencyRequests.isEmpty) {
      return _emptyState(
        icon: Icons.check_circle_outline,
        message: 'لا توجد طلبات استغاثة بانتظار الاعتماد',
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _emergencyRequests.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _emergencyCard(_emergencyRequests[index], index);
      },
    );
  }

  // Emergency request card
  Widget _emergencyCard(EmergencyRequest request, int index) {
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _border),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 5,
              decoration: const BoxDecoration(
                color: _primary,
                borderRadius: BorderRadius.horizontal(
                  right: Radius.circular(13),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          request.hospital,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: _text,
                          ),
                        ),
                        _tag('حالة حرجة', _redLight, _primary),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${request.department} • ${request.distance}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: _muted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _background,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: _primary,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Text(
                              request.bloodType,
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'مطلوب: ${request.quantity}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _text,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'السبب: ${request.reason}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: _muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 13),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _actionButton(
                          label: 'اعتماد وبث النداء',
                          icon: Icons.campaign_outlined,
                          color: _primary,
                          onPressed: () => _handleEmergency(index, true),
                        ),
                        _actionButton(
                          label: 'رفض الطلب',
                          icon: Icons.close,
                          color: _primary,
                          outlined: true,
                          onPressed: () => _handleEmergency(index, false),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Verification requests list and empty state
  Widget _verificationSection() {
    if (_verificationRequests.isEmpty) {
      return _emptyState(
        icon: Icons.verified_user_outlined,
        message: 'لا توجد طلبات اعتماد بانتظار المراجعة',
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _verificationRequests.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _verificationCard(_verificationRequests[index], index);
      },
    );
  }

  // Verification card
  Widget _verificationCard(VerificationRequest request, int index) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0EDED),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.badge_outlined,
                  color: _primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _text,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      request.license,
                      style: const TextStyle(
                        fontSize: 11,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${request.job} • ${request.hospital}',
            style: const TextStyle(fontSize: 12, color: _muted),
          ),
          const SizedBox(height: 8),
          const Text(
            'مرفق كارنيه النقابة وترخيص مزاولة المهنة',
            style: TextStyle(
              fontSize: 11,
              color: _green,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Divider(height: 24, color: _border),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _actionButton(
                label: 'توثيق وتفعيل الصلاحيات',
                icon: Icons.verified_outlined,
                color: _green,
                onPressed: () => _handleVerification(index, true),
              ),
              _actionButton(
                label: 'رفض',
                icon: Icons.close,
                color: _primary,
                outlined: true,
                onPressed: () => _handleVerification(index, false),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Inventory list using ListView.builder
  Widget _inventorySection() {
    return Container(
      decoration: _cardDecoration(),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _hospitals.length,
        separatorBuilder: (_, __) =>
            const Divider(height: 1, color: _border),
        itemBuilder: (context, index) {
          return HospitalInventoryCard(
            hospitalName: _hospitals[index].name,
            location: _hospitals[index].location,
            status: _hospitals[index].status,
            statusColor: _hospitals[index].statusColor,
            bloodStocks: _hospitals[index].bloodStocks,
          );
        },
      ),
    );
  }

  // Quick actions
  Widget _quickActions() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _confirmEmergencyBroadcast,
            style: FilledButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.campaign_outlined),
            label: const Text(
              'بث تنبيه طوارئ عام لكافة متبرعي أسوان',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              _showMessage('تم تجهيز طلب تصدير التقرير تجريبيًا');
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: _primary,
              side: const BorderSide(color: _primary),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.download_outlined),
            label: const Text(
              'تصدير تقرير التبرعات والمخزون الشهري (PDF / Excel)',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  // Empty state widget
  Widget _emptyState({
    required IconData icon,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 28,
      ),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Icon(icon, size: 42, color: _green),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: _muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Reusable action button
  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    bool outlined = false,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: outlined ? Colors.white : color,
        foregroundColor: outlined ? color : Colors.white,
        side: BorderSide(
          color: outlined ? color.withValues(alpha: 0.5) : color,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        shape: const StadiumBorder(),
      ),
      icon: Icon(icon, size: 17),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // Status tag
  Widget _tag(String label, Color background, Color foreground) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }

  // Bottom navigation
  Widget _bottomNavigation() {
    final items = [
      [Icons.home_outlined, 'الرئيسية', '/home'],
      [Icons.search, 'البحث', '/search'],
      [Icons.map_outlined, 'الخريطة', '/map'],
      [Icons.assignment_outlined, 'الطلبات', '/requests'],
      [Icons.person_outline, 'حسابي', '/profile'],
    ];

    return Container(
      height: 66,
      decoration: const BoxDecoration(
        color: _surface,
        border: Border(top: BorderSide(color: _border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.map((item) {
          final active = item[1] == 'الطلبات';

          return InkWell(
            onTap: () => context.go(item[2] as String),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 7,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    item[0] as IconData,
                    size: 22,
                    color: active ? _primary : _muted,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item[1] as String,
                    style: TextStyle(
                      fontSize: 10,
                      color: active ? _primary : _muted,
                      fontWeight:
                          active ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: _border),
    );
  }
}

// Reusable hospital inventory widget
class HospitalInventoryCard extends StatelessWidget {
  final String hospitalName;
  final String location;
  final String status;
  final Color statusColor;
  final List<BloodStock> bloodStocks;

  const HospitalInventoryCard({
    super.key,
    required this.hospitalName,
    required this.location,
    required this.status,
    required this.statusColor,
    required this.bloodStocks,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  hospitalName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _text,
                  ),
                ),
              ),
              _statusTag(),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            location,
            style: const TextStyle(fontSize: 11, color: _muted),
          ),
          const SizedBox(height: 12),
          Row(
            children: bloodStocks.map((stock) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.only(left: 5),
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 3,
                  ),
                  decoration: BoxDecoration(
                    color: stock.isLow
                        ? const Color(0xFFFFF0EF)
                        : _background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: stock.isLow ? _redLight : _border,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        stock.type,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: stock.isLow ? _primary : _text,
                        ),
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          stock.quantity,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: stock.isLow ? _primary : _green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          if (hospitalName == 'بنك دم مستشفى الحميات') ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0EF),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.warning_amber,
                    color: _primary,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'بحاجة لسيارة نقل دم تعويضية من البنك الإقليمي المركزي خلال ساعتين',
                      style: TextStyle(
                        fontSize: 11,
                        color: _primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusTag() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: statusColor,
        ),
      ),
    );
  }
}
