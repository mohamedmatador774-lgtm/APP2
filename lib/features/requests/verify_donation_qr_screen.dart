import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/donations_provider.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/empty_view.dart';

/// Hospital / Admin QR Verification Screen:
/// Scans a donor's QR pass (or accepts manual code entry) to mark the donation
/// as physically completed, update request progress, and notify requester + donor.
class VerifyDonationQrScreen extends StatefulWidget {
  const VerifyDonationQrScreen({super.key});

  @override
  State<VerifyDonationQrScreen> createState() => _VerifyDonationQrScreenState();
}

class _VerifyDonationQrScreenState extends State<VerifyDonationQrScreen> {
  final MobileScannerController _scannerController = MobileScannerController(
    autoStart: false,
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  final TextEditingController _codeController = TextEditingController();
  bool _isProcessing = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_startScannerSafely());
      }
    });
  }

  Future<void> _startScannerSafely() async {
    try {
      await _scannerController.stop();
    } catch (_) {
      // Ignore if not previously started.
    }
    if (!mounted) return;
    try {
      await _scannerController.start();
    } catch (_) {
      // MobileScanner value notifier & errorBuilder handle displaying the error.
    }
  }

  Future<void> _scanFromGalleryImage() async {
    if (_isProcessing) return;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null || !mounted) return;
      final capture = await _scannerController.analyzeImage(
        picked.path,
        formats: const [BarcodeFormat.qrCode],
      );
      if (!mounted) return;
      final codes = capture?.barcodes ?? const <Barcode>[];
      String? found;
      for (final b in codes) {
        final raw = b.rawValue;
        if (raw != null && raw.trim().isNotEmpty) {
          found = raw.trim();
          break;
        }
      }
      if (found == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.error,
              content: Text('لم يتم العثور على رمز QR واضح في الصورة المختارة'),
            ),
          );
        return;
      }
      await _verifyCode(found);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.error,
            content: Text('تعذر قراءة رمز QR من الصورة'),
          ),
        );
    }
  }

  String _describeScannerError(MobileScannerException error) {
    switch (error.errorCode) {
      case MobileScannerErrorCode.permissionDenied:
        return 'يرجى منح التطبيق صلاحية استخدام الكاميرا من الإعدادات أو السماح عند الطلب';
      case MobileScannerErrorCode.unsupported:
        return 'ميزة مسح الكاميرا المباشر غير مدعومة على هذا الجهاز';
      case MobileScannerErrorCode.controllerAlreadyInitialized:
        return 'الكاميرا قيد التشغيل بالفعل، اضغط إعادة تشغيل الكاميرا';
      default:
        final details = error.errorDetails?.message;
        if (details != null && details.isNotEmpty) {
          return 'تعذر تشغيل الكاميرا: $details';
        }
        return 'تعذر فتح الكاميرا المباشرة على هذا الجهاز';
    }
  }

  @override
  void dispose() {
    unawaited(_scannerController.stop().catchError((_) {}));
    _scannerController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verifyCode(String rawCode) async {
    if (_isProcessing) return;
    final authProvider = context.read<AuthProvider?>();
    final donationsProvider = context.read<DonationsProvider?>();
    final requestsProvider = context.read<RequestsProvider?>();
    final adminProvider = context.read<AdminProvider?>();
    final verifier = authProvider?.currentUser;

    if (verifier == null || donationsProvider == null) return;

    setState(() => _isProcessing = true);
    final result = await donationsProvider.verifyDonationByCode(
      rawCode: rawCode,
      verifier: verifier,
    );

    if (result.success) {
      await Future.wait([
        if (requestsProvider != null) requestsProvider.reload(),
        if (adminProvider != null) adminProvider.reload(),
      ]);
    }

    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (!result.success) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.error,
            content: Text(result.message),
          ),
        );
      return;
    }

    _codeController.clear();
    await _showVerificationSuccessDialog(result);
  }

  Future<void> _showVerificationSuccessDialog(
    DonationVerificationResult result,
  ) async {
    final theme = Theme.of(context);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.verified_rounded,
                color: AppColors.success,
                size: 28,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'تم اعتماد التبرع بنجاح',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('المتبرع: ${result.donorName}'),
              if (result.bloodType.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text('الفصيلة: ${result.bloodType}'),
              ],
              const SizedBox(height: 4),
              Text('المستشفى: ${result.hospitalName}'),
              if (result.unitsRequired > 0) ...[
                const Divider(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.successContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تقدم البلاغ: ${result.unitsCollected} من ${result.unitsRequired} أكياس',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        result.remainingUnits > 0
                            ? 'متبقي ${result.remainingUnits} ${result.remainingUnits == 1 ? 'كيس' : 'أكياس'} لاكتمال الحالة'
                            : 'اكتمل الاحتياج وتم إغلاق البلاغ تلقائياً',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.onSuccessContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'تم إرسال إشعار التحديث لصاحب البلاغ والمتبرع.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(100, 42),
              ),
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('تم'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = context.watch<AuthProvider?>();
    final donationsProvider = context.watch<DonationsProvider?>();
    final currentUser = authProvider?.currentUser;

    final canAccess =
        currentUser != null && (currentUser.isAdmin || currentUser.isVerifiedStaff);

    if (!canAccess) {
      return Scaffold(
        appBar: AppBar(title: const Text('تأكيد تبرع (QR)')),
        body: EmptyView(
          icon: Icons.lock_outline_rounded,
          title: 'هذه الشاشة مخصصة للأطباء الموثقين والإدارة فقط',
          actionLabel: 'العودة للرئيسية',
          onAction: () => context.go('/home'),
        ),
      );
    }

    final pendingList = donationsProvider?.pendingReservations ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('مسح كود المتبرع (QR)'),
        actions: [
          IconButton(
            tooltip: 'تشغيل/إيقاف الفلاش',
            icon: Icon(
              _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
            ),
            onPressed: () {
              _scannerController.toggleTorch();
              setState(() => _torchOn = !_torchOn);
            },
          ),
          IconButton(
            tooltip: 'تبديل الكاميرا',
            icon: const Icon(Icons.cameraswitch_outlined),
            onPressed: () => _scannerController.switchCamera(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withAlpha(110),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.qr_code_scanner_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'وجّه الكاميرا نحو رمز QR على هاتف المتبرع فور إتمام التبرع لاعتماد الكيس وإبلاغ طالب الدم.',
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 250,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(
                      controller: _scannerController,
                      errorBuilder: (context, error, child) {
                        return Container(
                          color: const Color(0xFF141414),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.videocam_off_rounded,
                                color: Colors.white70,
                                size: 36,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _describeScannerError(error),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: _startScannerSafely,
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(120, 40),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                    ),
                                    label: const Text(
                                      'إعادة تشغيل الكاميرا',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: _scanFromGalleryImage,
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(120, 40),
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(
                                        color: Colors.white54,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.photo_library_outlined,
                                      size: 18,
                                    ),
                                    label: const Text(
                                      'مسح صورة من المعرض',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                      onDetect: (capture) {
                        if (_isProcessing) return;
                        for (final barcode in capture.barcodes) {
                          final value = barcode.rawValue;
                          if (value != null && value.trim().isNotEmpty) {
                            _verifyCode(value);
                            break;
                          }
                        }
                      },
                    ),
                    IgnorePointer(
                      child: Center(
                        child: Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 2.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_isProcessing)
                      Container(
                        color: Colors.black54,
                        child: const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _isProcessing ? null : _scanFromGalleryImage,
              icon: const Icon(Icons.qr_code_2_rounded, size: 20),
              label: const Text('مسح رمز QR من صورة محفوظة بالمعرض'),
            ),
            const SizedBox(height: 18),
            Text(
              'أو أدخل كود التحقق يدوياً',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeController,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      hintText: 'ASW-DONOR-1234',
                      prefixIcon: Icon(Icons.confirmation_number_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _isProcessing
                      ? null
                      : () => _verifyCode(_codeController.text),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(88, 50),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  child: const Text('اعتماد'),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'تصريحات بانتظار المسح بالمستشفى',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${pendingList.length}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (pendingList.isEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child: const Text(
                  'لا توجد تصريحات حجز معلقة بانتظار المسح حالياً',
                  textAlign: TextAlign.center,
                ),
              )
            else
              ...pendingList.map((d) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: theme.colorScheme.outline),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.qr_code_2_rounded,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.verificationCode,
                              textDirection: TextDirection.ltr,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            Text(
                              d.hospitalName.isNotEmpty
                                  ? d.hospitalName
                                  : 'مستشفى أسوان',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: _isProcessing
                            ? null
                            : () => _verifyCode(d.verificationCode),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(96, 40),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                        child: const Text('تأكيد التبرع'),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
