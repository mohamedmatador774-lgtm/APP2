import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/state/view_state.dart';
import '../../core/theme_provider.dart';
import '../../models/blood_request_model.dart';
import '../../models/hospital_model.dart';
import '../../models/user_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/requests_provider.dart';
import '../../services/export_service.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedTab = 0; // 0: Dashboard, 1: Admins/Staff, 2: Admin Account
  final _userSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AdminProvider?>()?.reload();
    });
  }

  @override
  void dispose() {
    _userSearchController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? AppColors.error : null,
        ),
      );
  }

  Future<void> _handleEmergency(
    BloodRequestModel request,
    bool approved,
  ) async {
    final adminProvider = context.read<AdminProvider?>();
    final requestsProvider = context.read<RequestsProvider?>();
    if (adminProvider == null) return;

    final ok = approved
        ? await adminProvider.approveRequest(request)
        : await adminProvider.rejectRequest(request);
    await requestsProvider?.reload();
    if (!mounted) return;

    _showMessage(
      ok
          ? (approved
              ? 'تم اعتماد طلب الاستغاثة وبث الإشعارات للمتبرعين'
              : 'تم رفض طلب الاستغاثة وإخطار مُنشئه')
          : (adminProvider.errorMessage ?? 'تعذر تنفيذ العملية'),
      isError: !ok,
    );
  }

  Future<void> _handleVerification(UserModel user, bool approved) async {
    final adminProvider = context.read<AdminProvider?>();
    if (adminProvider == null) return;

    String rejectReason = '';
    if (!approved) {
      final reasonCtrl = TextEditingController();
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('رفض طلب الاعتماد الطبي'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'أدخل سبب الرفض ليظهر للطبيب ${user.name} (اختياري):',
                  style: Theme.of(dialogContext).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: reasonCtrl,
                  decoration: const InputDecoration(
                    hintText: 'مثال: صورة كارنيه النقابة غير واضحة',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(110, 42),
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('تأكيد الرفض'),
              ),
            ],
          );
        },
      );
      rejectReason = reasonCtrl.text.trim();
      reasonCtrl.dispose();
      if (confirmed != true || !mounted) return;
    }

    final ok = approved
        ? await adminProvider.approveStaff(user)
        : await adminProvider.rejectStaff(user, reason: rejectReason);
    if (!mounted) return;

    _showMessage(
      ok
          ? (approved
              ? 'تم توثيق وتفعيل صلاحيات ${user.name}'
              : 'تم رفض طلب اعتماد ${user.name}')
          : (adminProvider.errorMessage ?? 'تعذر تنفيذ العملية'),
      isError: !ok,
    );
  }

  void _showStaffDocumentPreview(UserModel user) {
    if (user.staffDocument.isEmpty) {
      _showMessage('لا توجد صورة مرفقة لهذا الطلب', isError: true);
      return;
    }
    try {
      final bytes = base64Decode(user.staffDocument);
      showDialog<void>(
        context: context,
        builder: (dialogContext) {
          final theme = Theme.of(dialogContext);
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.badge_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'إثبات الصفة الطبية - ${user.name}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(dialogContext),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 320,
                      width: double.infinity,
                      child: InteractiveViewer(
                        minScale: 0.8,
                        maxScale: 4.0,
                        child: Image.memory(
                          bytes,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'رقم القيد: ${user.staffLicense} • اسحب بإصبعيك للتكبير',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (_) {
      _showMessage('تعذر عرض صورة المستند المرفقة', isError: true);
    }
  }

  Future<void> _openCreateAdminDialog(AdminProvider admin) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final titleCtrl = TextEditingController(text: 'مشرف إدارة مركزية');
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Text('إضافة مشرف إدارة جديد'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'الاسم الكامل *',
                          hintText: 'مثال: م. طارق محمود إدارة',
                        ),
                        validator: (v) => (v == null || v.trim().length < 4)
                            ? 'أدخل اسماً صحيحاً'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'رقم الهاتف المحمول *',
                          hintText: '01000000001',
                        ),
                        validator: (v) {
                          if (v == null ||
                              !RegExp(r'^01[0-9]{9}$').hasMatch(v.trim())) {
                            return 'رقم من 11 رقم يبدأ بـ 01';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: passwordCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'كلمة المرور *',
                          hintText: '6 أحرف على الأقل',
                        ),
                        validator: (v) => (v == null || v.length < 6)
                            ? '6 أحرف على الأقل'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'المسمى الإداري',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(120, 42),
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setDialogState(() => saving = true);
                          final err = await admin.createAdminAccount(
                            name: nameCtrl.text,
                            phone: phoneCtrl.text,
                            password: passwordCtrl.text,
                            title: titleCtrl.text,
                          );
                          if (!dialogContext.mounted) return;
                          if (err != null) {
                            setDialogState(() => saving = false);
                            _showMessage(err, isError: true);
                            return;
                          }
                          Navigator.pop(dialogContext);
                          _showMessage('تم إنشاء حساب المشرف بنجاح');
                        },
                  child: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('إنشاء المشرف'),
                ),
              ],
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
    passwordCtrl.dispose();
    titleCtrl.dispose();
  }

  Future<void> _confirmPromoteUser(AdminProvider admin, UserModel user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('ترقية مستخدم إلى مشرف'),
        content: Text(
          'هل تريد منح ${user.name} (${user.phone}) صلاحيات الإدارة المركزية (أدمن)؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(110, 42),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('ترقية لأدمن'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final ok = await admin.promoteToAdmin(user);
    if (!mounted) return;
    _showMessage(
      ok
          ? 'تمت ترقية ${user.name} إلى مشرف إدارة بنجاح'
          : (admin.errorMessage ?? 'تعذر ترقية المستخدم'),
      isError: !ok,
    );
  }

  Future<void> _confirmRevokeAdmin(
    AdminProvider admin,
    UserModel target,
    String currentAdminId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('سحب صلاحية الإشراف'),
        content: Text(
          'هل تريد سحب صلاحيات الإدارة من ${target.name}؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(110, 42),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('تأكيد السحب'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final ok = await admin.revokeAdmin(target, currentAdminId: currentAdminId);
    if (!mounted) return;
    _showMessage(
      ok
          ? 'تم سحب صلاحية الإشراف من ${target.name}'
          : (admin.errorMessage ?? 'تعذر تنفيذ العملية'),
      isError: !ok,
    );
  }

  Future<void> _confirmAdminLogout(AuthProvider? authProvider) async {
    if (authProvider == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('تسجيل الخروج'),
        content: const Text('هل تريد تسجيل الخروج من حساب الإدارة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(96, 42),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('خروج'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await authProvider.logout();
    if (mounted) {
      context.go('/login-register?tab=login');
    }
  }

  Future<void> _confirmEmergencyBroadcast() async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              const Expanded(child: Text('تأكيد بث تنبيه الطوارئ')),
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
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(110, 42),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('تأكيد البث'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final adminProvider = context.read<AdminProvider?>();
    if (adminProvider == null) return;

    final sentCount = await adminProvider.broadcastEmergencyAlert(
      title: 'تنبيه طوارئ عام ببنوك دم أسوان',
      body:
          'نداء عاجل من الإدارة المركزية: توجد حاجة فورية للتبرع بالدم في بنوك الدم الإقليمية بأسوان.',
    );

    if (!mounted) return;
    _showMessage('تم بث التنبيه العام بنجاح إلى $sentCount متبرع');
  }

  Future<void> _openExportReportSheet(AdminProvider admin) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final isDark = theme.brightness == Brightness.dark;
        bool exportingPdf = false;
        bool exportingCsv = false;

        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color:
                              isDark ? AppColors.darkBorder : AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'تصدير تقرير التبرعات والمخزون الشهري',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'اختر صيغة التقرير لحفظه أو مشاركته مباشرة من البيانات الحالية:',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: exportingPdf || exportingCsv
                          ? null
                          : () async {
                              setModalState(() => exportingPdf = true);
                              try {
                                await ExportService.exportAdminPdf(
                                  totalDonors: admin.totalDonorsCount,
                                  activeRequestsCount: admin.activeRequestsCount,
                                  pendingRequestsCount:
                                      admin.pendingRequests.length,
                                  hospitals: admin.hospitals,
                                );
                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                              } catch (_) {
                                setModalState(() => exportingPdf = false);
                                if (mounted) {
                                  _showMessage(
                                    'تعذر إنشاء ملف PDF، حاول مرة أخرى',
                                    isError: true,
                                  );
                                }
                              }
                            },
                      icon: exportingPdf
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.picture_as_pdf_rounded),
                      label: const Text('تصدير ومشاركة تقرير PDF'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: exportingPdf || exportingCsv
                          ? null
                          : () async {
                              setModalState(() => exportingCsv = true);
                              try {
                                await ExportService.exportAdminCsv(
                                  totalDonors: admin.totalDonorsCount,
                                  activeRequestsCount: admin.activeRequestsCount,
                                  pendingRequestsCount:
                                      admin.pendingRequests.length,
                                  hospitals: admin.hospitals,
                                  activeRequests: admin.activeRequests,
                                );
                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                              } catch (_) {
                                setModalState(() => exportingCsv = false);
                                if (mounted) {
                                  _showMessage(
                                    'تعذر إنشاء ملف Excel، حاول مرة أخرى',
                                    isError: true,
                                  );
                                }
                              }
                            },
                      icon: exportingCsv
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.table_chart_outlined),
                      label: const Text('تصدير ومشاركة جدول Excel (CSV)'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authProvider = context.watch<AuthProvider?>();
    final adminProvider = context.watch<AdminProvider?>();
    final notificationsProvider = context.watch<NotificationsProvider?>();

    if (authProvider != null && !authProvider.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('لوحة تحكم الإدارة')),
        body: EmptyView(
          icon: Icons.lock_outline_rounded,
          title: 'هذه الصفحة مخصصة لحسابات الإدارة فقط',
          actionLabel: 'العودة للرئيسية',
          onAction: () => context.go('/home'),
        ),
      );
    }

    final status = adminProvider?.status ?? ViewStatus.loading;
    final pendingRequests =
        adminProvider?.pendingRequests ?? const <BloodRequestModel>[];
    final pendingStaff = adminProvider?.pendingStaff ?? const <UserModel>[];
    final hospitals = adminProvider?.hospitals ?? const <HospitalModel>[];
    final unreadCount = notificationsProvider?.unreadCount ?? 0;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _header(theme, isDark, unreadCount),
            Expanded(
              child: status == ViewStatus.loading
                  ? const LoadingView(
                      message: 'جاري تحميل مؤشرات لوحة التحكم...',
                    )
                  : status == ViewStatus.error
                      ? ErrorView(
                          message: adminProvider?.errorMessage ??
                              'تعذر تحميل بيانات لوحة التحكم',
                          onRetry: () => adminProvider?.reload(),
                        )
                      : RefreshIndicator(
                          color: theme.colorScheme.primary,
                          onRefresh: () async {
                            await adminProvider?.reload();
                          },
                          child: _selectedTab == 0
                              ? _buildDashboardTab(
                                  theme,
                                  isDark,
                                  adminProvider!,
                                  pendingRequests,
                                  pendingStaff,
                                  hospitals,
                                )
                              : _selectedTab == 1
                                  ? _buildAdminsManagementTab(
                                      theme,
                                      adminProvider!,
                                      authProvider?.currentUser,
                                    )
                                  : _buildAdminAccountTab(
                                      theme,
                                      authProvider,
                                    ),
                        ),
            ),
            _bottomNavigation(theme),
          ],
        ),
      ),
    );
  }

  Widget _header(ThemeData theme, bool isDark, int unreadCount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: theme.colorScheme.primary.withAlpha(55),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/logo_mark.jpg',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appNameArabic,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'لوحة تحكم الإدارة المركزية',
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'مسح كود تبرع (QR)',
            onPressed: () => context.push('/verify-donation'),
            icon: Icon(
              Icons.qr_code_scanner_rounded,
              color: theme.colorScheme.primary,
            ),
          ),
          IconButton(
            onPressed: () => context.push('/notifications'),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.notifications_none_rounded,
                  color: theme.colorScheme.onSurface,
                ),
                if (unreadCount > 0)
                  PositionedDirectional(
                    end: 0,
                    top: 0,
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
          InkWell(
            onTap: () => setState(() => _selectedTab = 2),
            borderRadius: BorderRadius.circular(20),
            child: CircleAvatar(
              radius: 19,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.shield_outlined,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardTab(
    ThemeData theme,
    bool isDark,
    AdminProvider adminProvider,
    List<BloodRequestModel> pendingRequests,
    List<UserModel> pendingStaff,
    List<HospitalModel> hospitals,
  ) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _pageTitle(theme),
              const SizedBox(height: 16),
              _statsSection(theme, adminProvider),
              const SizedBox(height: 26),
              _sectionTitle(
                theme,
                'طلبات الاستغاثة بانتظار الاعتماد',
                trailing: '${pendingRequests.length} طلب فوري',
                alert: true,
              ),
              const SizedBox(height: 12),
              _emergencySection(theme, isDark, pendingRequests),
              const SizedBox(height: 26),
              _sectionTitle(
                theme,
                'طلبات اعتماد الكوادر والمراكز',
                trailing: '${pendingStaff.length} بانتظار المراجعة',
              ),
              const SizedBox(height: 12),
              _verificationSection(theme, pendingStaff),
              const SizedBox(height: 26),
              _sectionTitle(
                theme,
                'حالة مخزون بنوك دم المحافظة',
                trailing: '${hospitals.length} مراكز',
              ),
              const SizedBox(height: 12),
              _inventorySection(theme, isDark, hospitals),
              const SizedBox(height: 26),
              _sectionTitle(theme, 'إجراءات الإدارة السريعة'),
              const SizedBox(height: 12),
              _quickActions(theme, adminProvider),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  String _normalizeArabic(String input) {
    return input
        .trim()
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
  }

  Widget _buildAdminsManagementTab(
    ThemeData theme,
    AdminProvider admin,
    UserModel? currentAdmin,
  ) {
    final query = _normalizeArabic(_userSearchController.text);
    final filteredCandidates = admin.nonAdminUsers.where((u) {
      if (query.isEmpty) return true;
      return _normalizeArabic(u.name).contains(query) ||
          u.phone.contains(query) ||
          _normalizeArabic(u.staffHospital).contains(query);
    }).toList();

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'إدارة المشرفين والصلاحيات',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'إنشاء حساب مشرف جديد أو ترقية أحد المستخدمين لإدارة المنظومة',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => _openCreateAdminDialog(admin),
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text(
                  'إنشاء حساب مشرف جديد',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 22),
              _sectionTitle(
                theme,
                'المشرفون الحاليون',
                trailing: '${admin.admins.length} مشرف',
              ),
              const SizedBox(height: 10),
              ...admin.admins.map((item) {
                final isSelf = item.id == currentAdmin?.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: _cardDecoration(theme),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Icon(
                          Icons.shield_rounded,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item.phone} • ${item.staffTitle.isNotEmpty ? item.staffTitle : 'إدارة مركزية'}',
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      if (isSelf)
                        _tag(
                          theme,
                          'حسابك الحالي',
                          AppColors.successContainer,
                          AppColors.success,
                        )
                      else
                        TextButton(
                          onPressed: () => _confirmRevokeAdmin(
                            admin,
                            item,
                            currentAdmin?.id ?? '',
                          ),
                          child: const Text('سحب الصلاحية'),
                        ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 22),
              _sectionTitle(
                theme,
                'ترقية مستخدم أو طبيب إلى مشرف',
                trailing: '${filteredCandidates.length} حساب',
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _userSearchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'ابحث بالاسم أو رقم الهاتف للترقية...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              if (filteredCandidates.isEmpty)
                _emptyState(
                  theme,
                  icon: Icons.person_search_outlined,
                  message: 'لا توجد حسابات مطابقة للبحث',
                )
              else
                ...filteredCandidates.map((candidate) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: _cardDecoration(theme),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                          child: Icon(
                            candidate.isVerifiedStaff
                                ? Icons.medical_services_outlined
                                : Icons.person_outline,
                            color: candidate.isVerifiedStaff
                                ? AppColors.success
                                : theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                candidate.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                candidate.isVerifiedStaff
                                    ? '${candidate.phone} • ${candidate.staffTitle} (${candidate.staffHospital})'
                                    : '${candidate.phone} • ${candidate.city}',
                                style: theme.textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _confirmPromoteUser(admin, candidate),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(84, 38),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          icon: const Icon(
                            Icons.admin_panel_settings_outlined,
                            size: 16,
                          ),
                          label: const Text('ترقية'),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminAccountTab(
    ThemeData theme,
    AuthProvider? authProvider,
  ) {
    final user = authProvider?.currentUser;
    final themeProvider = context.watch<ThemeProvider>();

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: _cardDecoration(theme),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Icon(
                        Icons.shield_rounded,
                        size: 30,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'إدارة نبض الحياة',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.phone ?? '',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          _tag(
                            theme,
                            'حساب إدارة مركزية (معزول عن حسابات المتبرعين)',
                            theme.colorScheme.primaryContainer,
                            theme.colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: _cardDecoration(theme),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.map_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      title: const Text('خريطة المستشفيات وبنوك الدم'),
                      subtitle: const Text('مراقبة المواقع والاحتياجات الميدانية'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/map'),
                    ),
                    Divider(height: 1, color: theme.colorScheme.outline),
                    ListTile(
                      leading: Icon(
                        Icons.notifications_none_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      title: const Text('الإشعارات والتنبيهات'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/notifications'),
                    ),
                    Divider(height: 1, color: theme.colorScheme.outline),
                    SwitchListTile(
                      secondary: Icon(
                        themeProvider.isDarkMode
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      title: const Text('الوضع الليلي'),
                      value: themeProvider.isDarkMode,
                      onChanged: (v) => themeProvider.toggleTheme(v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => _confirmAdminLogout(authProvider),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                  side: BorderSide(color: theme.colorScheme.error),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text(
                  'تسجيل الخروج من حساب الإدارة',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pageTitle(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'لوحة التحكم والمتابعة الميدانية',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: Text(
                'مؤشرات بنوك الدم بأسوان',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'بيانات حية',
                style: theme.textTheme.labelSmall,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statsSection(ThemeData theme, AdminProvider admin) {
    final lowTypes = admin.lowStockBloodTypes;
    final lowValue = lowTypes.isEmpty ? 'مستقر' : lowTypes.take(2).join('   ');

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
                theme,
                title: 'المتبرعون المسجلون',
                value: '${admin.totalDonorsCount}',
                subtitle: 'حساب متبرع نشط',
                icon: Icons.groups_outlined,
                color: AppColors.success,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _statCard(
                theme,
                title: 'استغاثات نشطة',
                value: admin.activeRequestsCount.toString().padLeft(2, '0'),
                subtitle: '${admin.pendingRequests.length} بانتظار الاعتماد',
                icon: Icons.emergency_outlined,
                color: theme.colorScheme.primary,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _statCard(
                theme,
                title: 'عجز فصائل حرج',
                value: lowValue,
                subtitle: lowTypes.isEmpty
                    ? 'الرصيد العام مستقر'
                    : 'تنبيه بنقص الرصيد',
                icon: Icons.bloodtype_outlined,
                color: lowTypes.isEmpty
                    ? AppColors.success
                    : theme.colorScheme.primary,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _statCard(
                theme,
                title: 'المنظومة الطبية',
                value: '${admin.hospitalsCount}',
                subtitle: 'مستشفى ومركز معتمد',
                icon: Icons.local_hospital_outlined,
                color: AppColors.success,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard(
    ThemeData theme, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 145),
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(theme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withAlpha(24),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
            ],
          ),
          const SizedBox(height: 15),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: color == theme.colorScheme.primary
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(
    ThemeData theme,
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
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: alert
                  ? theme.colorScheme.primary
                  : theme.textTheme.bodyMedium?.color,
            ),
          ),
      ],
    );
  }

  Widget _emergencySection(
    ThemeData theme,
    bool isDark,
    List<BloodRequestModel> requests,
  ) {
    if (requests.isEmpty) {
      return _emptyState(
        theme,
        icon: Icons.check_circle_outline,
        message: 'لا توجد طلبات استغاثة بانتظار الاعتماد',
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: requests.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) =>
          _emergencyCard(theme, isDark, requests[index]),
    );
  }

  Widget _emergencyCard(
    ThemeData theme,
    bool isDark,
    BloodRequestModel request,
  ) {
    return Container(
      decoration: _cardDecoration(theme),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: const BorderRadiusDirectional.horizontal(
                  start: Radius.circular(13),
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
                          request.hospitalName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        _tag(
                          theme,
                          request.urgencyLevel,
                          theme.colorScheme.primaryContainer,
                          theme.colorScheme.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${request.department} • ${request.distanceKm} كم من أسوان',
                      style: theme.textTheme.labelSmall,
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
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
                              color: theme.colorScheme.primary,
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
                                  'مطلوب: ${request.unitsRequired} أكياس دم',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  request.notes.isNotEmpty
                                      ? 'الملاحظات: ${request.notes}'
                                      : 'المسؤول: ${request.contactName} (${request.contactPhone})',
                                  style: theme.textTheme.labelSmall,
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
                          theme,
                          label: 'اعتماد وبث النداء',
                          icon: Icons.campaign_outlined,
                          color: theme.colorScheme.primary,
                          onPressed: () => _handleEmergency(request, true),
                        ),
                        _actionButton(
                          theme,
                          label: 'رفض الطلب',
                          icon: Icons.close,
                          color: theme.colorScheme.primary,
                          outlined: true,
                          onPressed: () => _handleEmergency(request, false),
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

  Widget _verificationSection(ThemeData theme, List<UserModel> staffRequests) {
    if (staffRequests.isEmpty) {
      return _emptyState(
        theme,
        icon: Icons.verified_user_outlined,
        message: 'لا توجد طلبات اعتماد بانتظار المراجعة',
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: staffRequests.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) =>
          _verificationCard(theme, staffRequests[index]),
    );
  }

  Widget _verificationCard(ThemeData theme, UserModel user) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: _cardDecoration(theme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.badge_outlined,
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
                      user.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.staffLicense.isNotEmpty
                          ? user.staffLicense
                          : user.phone,
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${user.staffTitle.isNotEmpty ? user.staffTitle : 'كادر طبي'} • ${user.staffHospital.isNotEmpty ? user.staffHospital : user.city}',
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 8),
          if (user.staffDocument.isNotEmpty) ...[
            InkWell(
              onTap: () => _showStaffDocumentPreview(user),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.memory(
                        base64Decode(user.staffDocument),
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.broken_image_outlined,
                          size: 30,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'مرفق صورة كارنيه النقابة / التكليف',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'اضغط لمعاينة وتكبير المستند قبل الاعتماد',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.zoom_in_rounded),
                  ],
                ),
              ),
            ),
          ] else ...[
            Text(
              'رقم القيد المرجعي: ${user.staffLicense.isNotEmpty ? user.staffLicense : 'غير مرفق بصورة'}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          Divider(height: 24, color: theme.colorScheme.outline),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _actionButton(
                theme,
                label: 'توثيق وتفعيل الصلاحيات',
                icon: Icons.verified_outlined,
                color: AppColors.success,
                onPressed: () => _handleVerification(user, true),
              ),
              _actionButton(
                theme,
                label: 'رفض',
                icon: Icons.close,
                color: theme.colorScheme.primary,
                outlined: true,
                onPressed: () => _handleVerification(user, false),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _inventorySection(
    ThemeData theme,
    bool isDark,
    List<HospitalModel> hospitals,
  ) {
    if (hospitals.isEmpty) {
      return _emptyState(
        theme,
        icon: Icons.local_hospital_outlined,
        message: 'لا توجد بيانات مخزون للمستشفيات',
      );
    }

    return Container(
      decoration: _cardDecoration(theme),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: hospitals.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: theme.colorScheme.outline),
        itemBuilder: (context, index) {
          return HospitalInventoryCard(hospital: hospitals[index]);
        },
      ),
    );
  }

  Widget _quickActions(ThemeData theme, AdminProvider admin) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => context.push('/verify-donation'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.qr_code_scanner_rounded),
            label: const Text(
              'مسح وتأكيد كود تبرع متبرع (QR)',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _confirmEmergencyBroadcast,
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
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
            onPressed: () => _openExportReportSheet(admin),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.primary,
              side: BorderSide(color: theme.colorScheme.primary),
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

  Widget _emptyState(
    ThemeData theme, {
    required IconData icon,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: _cardDecoration(theme),
      child: Column(
        children: [
          Icon(icon, size: 42, color: AppColors.success),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton(
    ThemeData theme, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    bool outlined = false,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: outlined ? theme.colorScheme.surface : color,
        foregroundColor: outlined ? color : Colors.white,
        side: BorderSide(
          color: outlined ? color.withAlpha(140) : color,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: const StadiumBorder(),
      ),
      icon: Icon(icon, size: 17),
      label: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _tag(
    ThemeData theme,
    String label,
    Color background,
    Color foreground,
  ) {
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

  Widget _bottomNavigation(ThemeData theme) {
    final items = [
      (Icons.dashboard_outlined, Icons.dashboard_rounded, 'لوحة التحكم', 0),
      (
        Icons.admin_panel_settings_outlined,
        Icons.admin_panel_settings_rounded,
        'المشرفين',
        1,
      ),
      (Icons.map_outlined, Icons.map_rounded, 'الخريطة', -1),
      (Icons.shield_outlined, Icons.shield_rounded, 'حساب الإدارة', 2),
    ];

    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: theme.colorScheme.outline)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.map((item) {
          final isSelected = item.$4 == _selectedTab;
          final color = isSelected
              ? theme.colorScheme.primary
              : theme.textTheme.bodyMedium?.color;
          return InkWell(
            onTap: () {
              if (item.$4 == -1) {
                context.push('/map');
              } else {
                setState(() => _selectedTab = item.$4);
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isSelected ? item.$2 : item.$1,
                    size: 22,
                    color: color,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.$3,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: color,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w500,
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

  BoxDecoration _cardDecoration(ThemeData theme) {
    return BoxDecoration(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: theme.colorScheme.outline),
    );
  }
}

class HospitalInventoryCard extends StatelessWidget {
  final HospitalModel hospital;

  const HospitalInventoryCard({
    super.key,
    required this.hospital,
  });

  Color _statusColor(ThemeData theme) {
    switch (hospital.stockStatus) {
      case 'مستقر':
        return AppColors.success;
      case 'متوسط':
        return AppColors.warning;
      default:
        return theme.colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(theme);
    final stockEntries = hospital.stock.entries.take(4).toList();

    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  hospital.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${hospital.stockStatus} (${hospital.stockPercent}%)',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            hospital.address,
            style: theme.textTheme.labelSmall,
          ),
          const SizedBox(height: 12),
          Row(
            children: stockEntries.map((entry) {
              final isLow = entry.value <= 2;
              return Expanded(
                child: Container(
                  margin: const EdgeInsetsDirectional.only(end: 5),
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isLow
                        ? theme.colorScheme.primaryContainer.withAlpha(110)
                        : theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isLow
                          ? theme.colorScheme.primary.withAlpha(100)
                          : theme.colorScheme.outline,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        entry.key,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isLow
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${entry.value} كيس',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isLow
                                ? theme.colorScheme.primary
                                : AppColors.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          if (hospital.stockPercent <= 30) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withAlpha(120),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'بحاجة لسيارة نقل دم تعويضية من البنك الإقليمي المركزي خلال ساعتين',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.primary,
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
}
