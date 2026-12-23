import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants.dart';
import '../../core/state/view_state.dart';
import '../../models/blood_request_model.dart';
import '../../models/donation_model.dart';
import '../../models/hospital_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/donations_provider.dart';
import '../../providers/hospitals_provider.dart';
import '../../providers/requests_provider.dart';
import '../../services/export_service.dart';
import '../../services/external_actions_service.dart';
import '../../widgets/loading_view.dart';

class QrScreen extends StatefulWidget {
  final String requestId;

  const QrScreen({super.key, required this.requestId});

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  final GlobalKey _qrCardBoundaryKey = GlobalKey();
  bool _isCancelling = false;
  bool _isExporting = false;

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    _showSnackBar('تم النسخ: $code');
  }

  Future<void> _saveQrAsImage(String code, String hospitalName) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final path = await ExportService.saveAndShareQrImage(
        _qrCardBoundaryKey,
        code: code,
        hospitalName: hospitalName,
      );
      if (!mounted) return;
      _showSnackBar(
        path != null
            ? 'تم تجهيز صورة تصريح التبرع للحفظ والمشاركة'
            : 'تعذر التقاط صورة التصريح حالياً',
      );
    } catch (_) {
      if (mounted) {
        _showSnackBar('حدث خطأ أثناء حفظ صورة التصريح');
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _openWalletPassSheet(
    BloodRequestModel request,
    String code,
  ) async {
    final donorName =
        context.read<AuthProvider?>()?.currentUser?.name ?? 'متبرع نبض الحياة';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final isDark = theme.brightness == Brightness.dark;
        bool savingPdf = false;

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
                  children: [
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkBorder : AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.heroGradientEnd,
                          ],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'بطاقة المتبرع الرقمية',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(45),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  request.bloodType,
                                  textDirection: TextDirection.ltr,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            donorName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'الوجهة: ${request.hospitalName}',
                            style: TextStyle(
                              color: Colors.white.withAlpha(225),
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                QrImageView(
                                  data: code,
                                  size: 64,
                                  backgroundColor: Colors.white,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'كود التحقق السريع',
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 11,
                                        ),
                                      ),
                                      Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: Text(
                                          code,
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _copyCode(code);
                            },
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: const Text('نسخ الكود'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: savingPdf
                                ? null
                                : () async {
                                    setModalState(() => savingPdf = true);
                                    try {
                                      await ExportService.exportPassAsPdf(
                                        _qrCardBoundaryKey,
                                        code: code,
                                        hospitalName: request.hospitalName,
                                      );
                                      if (sheetContext.mounted) {
                                        Navigator.pop(sheetContext);
                                      }
                                    } catch (_) {
                                      setModalState(() => savingPdf = false);
                                      if (mounted) {
                                        _showSnackBar(
                                          'تعذر تصدير البطاقة بصيغة PDF',
                                        );
                                      }
                                    }
                                  },
                            icon: savingPdf
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.picture_as_pdf_rounded,
                                    size: 18),
                            label: const Text('حفظ البطاقة (PDF)'),
                          ),
                        ),
                      ],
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

  Future<void> _confirmCancel(DonationModel? donation) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('تأكيد إلغاء الاستجابة'),
          content: const Text(
            'هل أنت متأكد من إلغاء استجابتك للتبرع؟ سيتم إعادة توجيه نداء الاستغاثة لمتبرع آخر في نطاق أسوان فوراً.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('تراجع'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
                minimumSize: const Size(110, 40),
              ),
              child: const Text('تأكيد الإلغاء'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    if (donation != null) {
      setState(() => _isCancelling = true);
      final donationsProvider = context.read<DonationsProvider?>();
      final requestsProvider = context.read<RequestsProvider?>();
      await donationsProvider?.cancelDonation(donation.id);
      await requestsProvider?.reload();
      if (!mounted) return;
      setState(() => _isCancelling = false);
    }

    _showSnackBar('تم إلغاء الاستجابة للتبرع');
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final donationsProvider = context.watch<DonationsProvider?>();
    final requestsProvider = context.watch<RequestsProvider?>();
    final hospitalsProvider = context.watch<HospitalsProvider?>();

    // Supports either a direct donationId (`don_...`) or a requestId (`req_...`)
    DonationModel? donation = donationsProvider?.getById(widget.requestId);
    if (donation == null && donationsProvider != null) {
      final matches = donationsProvider.allDonations.where(
        (d) => d.requestId == widget.requestId && d.status != 'cancelled',
      );
      if (matches.isNotEmpty) {
        donation = matches.first;
      }
    }

    final String? resolvedRequestId =
        donation?.requestId.isNotEmpty == true
            ? donation!.requestId
            : (donation == null ? widget.requestId : null);

    final BloodRequestModel? request = resolvedRequestId != null
        ? requestsProvider?.getById(resolvedRequestId)
        : null;
    final HospitalModel? hospital = request != null
        ? hospitalsProvider?.getById(request.hospitalId)
        : null;

    final isLoading = donationsProvider?.status == ViewStatus.loading ||
        requestsProvider?.status == ViewStatus.loading;

    final code = donation?.verificationCode ?? '';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'رجوع',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: Text(
          'تأكيد الاستجابة للتبرع',
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'مشاركة الاستجابة',
            onPressed: () {
              final hosp = request?.hospitalName ?? 'مستشفى أسوان';
              _showSnackBar('تمت مشاركة تصريح التبرع السريع إلى $hosp');
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: isLoading
          ? const LoadingView(message: 'جاري تحميل تصريح التبرع...')
          : (request == null || donation == null || donation.status == 'cancelled')
              ? _buildEmptyState(context, theme)
              : SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildConfirmationHeroCard(
                          theme,
                          isDark,
                          request,
                          donation,
                        ),
                        const SizedBox(height: 14),
                        _buildQrPassCard(theme, isDark, request, code),
                        const SizedBox(height: 14),
                        _buildDestinationCard(theme, request, hospital),
                        const SizedBox(height: 14),
                        _buildPreDonationGuidelinesCard(theme, isDark),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 50,
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => context.go('/home'),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: theme.colorScheme.onPrimary,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'العودة للرئيسية ومتابعة الحالة',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: theme.colorScheme.onPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (!donation.isCompleted)
                          Center(
                            child: TextButton.icon(
                              onPressed: _isCancelling
                                  ? null
                                  : () => _confirmCancel(donation),
                              icon: Icon(
                                Icons.cancel_outlined,
                                size: 18,
                                color: theme.textTheme.bodyMedium?.color,
                              ),
                              label: Text(
                                _isCancelling
                                    ? 'جاري إلغاء الاستجابة...'
                                    : 'إلغاء الاستجابة (في حال تعذر الحضور)',
                                style: theme.textTheme.labelMedium,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.qr_code_2_rounded,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'لا توجد بيانات متاحة لتصريح التبرع',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.go('/home'),
                child: const Text('العودة للرئيسية'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmationHeroCard(
    ThemeData theme,
    bool isDark,
    BloodRequestModel request,
    DonationModel donation,
  ) {
    final isCompleted = donation.countsTowardRequest;
    final Color accentColor = isCompleted
        ? (isDark ? AppColors.successContainer : AppColors.success)
        : theme.colorScheme.primary;
    final Color accentBg = isCompleted
        ? (isDark
            ? AppColors.success.withAlpha(42)
            : AppColors.successContainer)
        : theme.colorScheme.primaryContainer.withAlpha(140);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Column(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: accentBg,
                shape: BoxShape.circle,
                border: Border.all(
                  color: accentColor,
                  width: 2,
                ),
              ),
              child: Icon(
                isCompleted
                    ? Icons.verified_rounded
                    : Icons.qr_code_2_rounded,
                size: 38,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: accentBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isCompleted
                        ? Icons.check_circle_rounded
                        : Icons.schedule_rounded,
                    size: 15,
                    color: accentColor,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      isCompleted
                          ? 'تم اعتماد التبرع الفعلي بالمستشفى'
                          : 'تصريح توجه • بانتظار مسح الكود بالمستشفى',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isCompleted
                  ? 'شكراً لك! تم تأكيد تبرعك وإنقاذ حياة'
                  : 'تم حجز موعد تبرعك • أبرز الـ QR عند الوصول',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              isCompleted
                  ? 'تم مسح الكود في ${request.hospitalName} وإضافة الكيس إلى رصيد الحالة بنجاح.'
                  : 'لن يُخصم الكيس من الاحتياج الفعلي لـ${request.hospitalName} إلا بعد مسح رمز الـ QR من طبيب أو مسؤول بنك الدم عند التبرع.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQrPassCard(
    ThemeData theme,
    bool isDark,
    BloodRequestModel request,
    String code,
  ) {
    return RepaintBoundary(
      key: _qrCardBoundaryKey,
      child: Card(
        child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.qr_code_scanner_rounded,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'بطاقة المتبرع الرقمية',
                        style: theme.textTheme.labelSmall,
                      ),
                      Text(
                        'تصريح الدخول السريع',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onPrimary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'مسار طوارئ نشط',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Divider(
              height: 24,
              color: theme.colorScheme.outline.withAlpha(140),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.outline.withAlpha(130),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.primary.withAlpha(80),
                        width: 1.5,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        QrImageView(
                          data: code,
                          version: QrVersions.auto,
                          size: 176,
                          errorCorrectionLevel: QrErrorCorrectLevel.H,
                          backgroundColor: AppColors.surface,
                          eyeStyle: const QrEyeStyle(
                            eyeShape: QrEyeShape.square,
                            color: AppColors.textPrimary,
                          ),
                          dataModuleStyle: const QrDataModuleStyle(
                            dataModuleShape: QrDataModuleShape.square,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.surface,
                              width: 2.5,
                            ),
                          ),
                          child: Icon(
                            Icons.bloodtype_rounded,
                            color: theme.colorScheme.onPrimary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: theme.colorScheme.outline.withAlpha(130),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.tag_rounded,
                          size: 18,
                          color: theme.textTheme.labelMedium?.color,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'كود التحقق:',
                                style: theme.textTheme.labelSmall,
                              ),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  code,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => _copyCode(code),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer
                                  .withAlpha(
                                isDark ? 180 : 140,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.copy_rounded,
                                  size: 15,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'نسخ',
                                  style: theme.textTheme.labelMedium?.copyWith(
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
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'أبرز هذا الرمز لموظف الاستقبال أو بنك الدم في ${request.hospitalName} لتخطي الانتظار وبدء الفحص الفوري.',
              style: theme.textTheme.labelMedium,
              textAlign: TextAlign.center,
            ),
            Divider(
              height: 24,
              color: theme.colorScheme.outline.withAlpha(140),
            ),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: _isExporting
                          ? null
                          : () => _saveQrAsImage(code, request.hospitalName),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.onSurface,
                        side: BorderSide(color: theme.colorScheme.outline),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isExporting)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            Icon(
                              Icons.download_rounded,
                              size: 18,
                              color: theme.colorScheme.onSurface,
                            ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'حفظ كصورة',
                              style: theme.textTheme.labelLarge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () => _openWalletPassSheet(request, code),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.onSurface,
                        side: BorderSide(color: theme.colorScheme.outline),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 18,
                            color: theme.colorScheme.onSurface,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'محفظة الهاتف',
                              style: theme.textTheme.labelLarge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildDestinationCard(
    ThemeData theme,
    BloodRequestModel request,
    HospitalModel? hospital,
  ) {
    final estimatedMinutes = (request.distanceKm * 3.3).round().clamp(4, 90);
    final lat = hospital?.latitude ?? 24.0889;
    final lng = hospital?.longitude ?? 32.8997;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 5,
              color: theme.colorScheme.primary,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.local_hospital_rounded,
                                    size: 16,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      'وجهة التبرع الطارئة',
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                request.hospitalName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                request.locationAddress,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: theme.colorScheme.primary.withAlpha(70),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'الفصيلة',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  request.bloodType,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _buildMetricTile(
                              theme,
                              icon: Icons.near_me_outlined,
                              label: 'المسافة المقدرة',
                              value:
                                  '${request.distanceKm} كم ($estimatedMinutes دقائق)',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildMetricTile(
                              theme,
                              icon: Icons.timer_outlined,
                              label: 'نافذة الوصول',
                              value: 'خلال 45 دقيقة',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: () =>
                                  ExternalActionsService.openDirections(
                                context,
                                latitude: lat,
                                longitude: lng,
                                label: request.hospitalName,
                              ),
                              style: ElevatedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.directions_rounded,
                                    size: 18,
                                    color: theme.colorScheme.onPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'فتح الخريطة الملاحية',
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: theme.colorScheme.onPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 44,
                            child: OutlinedButton(
                              onPressed: () => ExternalActionsService.dialPhone(
                                context,
                                request.contactPhone,
                              ),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.call_rounded,
                                    size: 17,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      request.doctorName,
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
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

  Widget _buildMetricTile(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 17,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: theme.textTheme.labelSmall),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreDonationGuidelinesCard(ThemeData theme, bool isDark) {
    final successColor = isDark ? AppColors.successContainer : AppColors.success;
    final successBg = isDark
        ? AppColors.success.withAlpha(42)
        : AppColors.successContainer;

    final items = [
      {
        'icon': Icons.water_drop_outlined,
        'text': 'شرب ما لا يقل عن 500 مل من الماء فوراً وقبل الوصول.',
      },
      {
        'icon': Icons.badge_outlined,
        'text': 'إحضار أصل بطاقة الرقم القومي (أو جواز السفر الساري).',
      },
      {
        'icon': Icons.bedtime_outlined,
        'text': 'تجنب المجهود البدني العنيف وتناول وجبة خفيفة غير دهنية.',
      },
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.health_and_safety_outlined,
                  size: 20,
                  color: successColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'إرشادات سريعة قبل سحب العينة',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: successBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        size: 14,
                        color: successColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item['text'] as String,
                        style: theme.textTheme.bodyMedium,
                      ),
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
}
