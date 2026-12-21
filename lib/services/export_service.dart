import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../core/constants.dart';
import '../models/blood_request_model.dart';
import '../models/hospital_model.dart';

/// Generates and shares real PNG images, Arabic-rendered PDFs, and Excel CSV reports.
class ExportService {
  ExportService._();

  static Future<Directory> _exportDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/lifestream_exports');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Captures [boundaryKey] into a high-resolution PNG file and opens the share/save sheet.
  static Future<String?> saveAndShareQrImage(
    GlobalKey boundaryKey, {
    required String code,
    required String hospitalName,
  }) async {
    final boundary =
        boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return null;

    final pngBytes = byteData.buffer.asUint8List();
    final dir = await _exportDir();
    final safeCode = code.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final file = File('${dir.path}/LifeStream_Pass_$safeCode.png');
    await file.writeAsBytes(pngBytes, flush: true);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'image/png')],
      subject: 'تصريح التبرع السريع - $code',
      text: 'تصريح التبرع بالدم ($code) - $hospitalName',
    );
    return file.path;
  }

  /// Converts a captured widget image [boundaryKey] into a standalone PDF pass and shares it.
  static Future<String?> exportPassAsPdf(
    GlobalKey boundaryKey, {
    required String code,
    required String hospitalName,
  }) async {
    final boundary =
        boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return null;

    final pngBytes = byteData.buffer.asUint8List();
    final doc = pw.Document();
    final pdfImage = pw.MemoryImage(pngBytes);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (_) => pw.Center(
          child: pw.Image(pdfImage, fit: pw.BoxFit.contain),
        ),
      ),
    );

    final pdfBytes = await doc.save();
    final dir = await _exportDir();
    final safeCode = code.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final file = File('${dir.path}/LifeStream_WalletPass_$safeCode.pdf');
    await file.writeAsBytes(pdfBytes, flush: true);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/pdf')],
      subject: 'بطاقة المتبرع الرقمية - $code',
      text: 'بطاقة التبرع الرقمية ($code) إلى $hospitalName',
    );
    return file.path;
  }

  /// Exports a real UTF-8-BOM CSV file (Excel-compatible with Arabic) for Admin.
  static Future<String> exportAdminCsv({
    required int totalDonors,
    required int activeRequestsCount,
    required int pendingRequestsCount,
    required List<HospitalModel> hospitals,
    required List<BloodRequestModel> activeRequests,
  }) async {
    final buf = StringBuffer();
    buf.writeln('تقرير نبض الحياة - محافظة أسوان');
    buf.writeln('تاريخ التصدير,${DateTime.now().toIso8601String()}');
    buf.writeln('');
    buf.writeln('المؤشرات العامة,القيمة');
    buf.writeln('إجمالي المتبرعين المسجلين,$totalDonors');
    buf.writeln('الاستغاثات النشطة,$activeRequestsCount');
    buf.writeln('طلبات بانتظار الاعتماد,$pendingRequestsCount');
    buf.writeln('عدد المستشفيات المعتمدة,${hospitals.length}');
    buf.writeln('');
    buf.writeln(
      'المستشفى,الحالة,النسبة %,O-,O+,A+,A-,B+,B-,AB+,AB-',
    );

    for (final h in hospitals) {
      String stockVal(String type) => '${h.stock[type] ?? 0}';
      buf.writeln(
        '"${h.name}",${h.stockStatus},${h.stockPercent}%,'
        '${stockVal('O-')},${stockVal('O+')},${stockVal('A+')},${stockVal('A-')},'
        '${stockVal('B+')},${stockVal('B-')},${stockVal('AB+')},${stockVal('AB-')}',
      );
    }

    if (activeRequests.isNotEmpty) {
      buf.writeln('');
      buf.writeln('الطلبات النشطة,الفصيلة,المطلوب,المجمع,درجة الخطورة');
      for (final r in activeRequests) {
        buf.writeln(
          '"${r.hospitalName}",${r.bloodType},${r.unitsRequired},${r.unitsCollected},${r.urgencyLevel}',
        );
      }
    }

    // UTF-8 BOM so Microsoft Excel renders Arabic text accurately.
    final bytes = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(buf.toString())]);
    final dir = await _exportDir();
    final ts = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/LifeStream_Aswan_Report_$ts.csv');
    await file.writeAsBytes(bytes, flush: true);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/csv')],
      subject: 'تقرير التبرعات والمخزون الشهري - نبض الحياة أسوان',
    );
    return file.path;
  }

  /// Renders a crisp Arabic RTL report via Flutter's Canvas into an A4 PDF and shares it.
  static Future<String> exportAdminPdf({
    required int totalDonors,
    required int activeRequestsCount,
    required int pendingRequestsCount,
    required List<HospitalModel> hospitals,
  }) async {
    const double width = 1080;
    const double height = 1520;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      const Rect.fromLTWH(0, 0, width, height),
    );

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, height),
      Paint()..color = Colors.white,
    );

    // Header band
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, 150),
      Paint()..color = AppColors.primary,
    );

    void drawText(
      String text, {
      required double x,
      required double y,
      required double maxWidth,
      double fontSize = 24,
      FontWeight weight = FontWeight.normal,
      Color color = AppColors.textPrimary,
      TextAlign align = TextAlign.right,
    }) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: fontSize,
            fontWeight: weight,
            color: color,
          ),
        ),
        textDirection: TextDirection.rtl,
        textAlign: align,
      )..layout(maxWidth: maxWidth);
      final dx = align == TextAlign.right
          ? x + (maxWidth - painter.width)
          : x;
      painter.paint(canvas, Offset(dx, y));
    }

    drawText(
      'نبض الحياة - أسوان | التقرير الشهري لبنوك الدم',
      x: 48,
      y: 36,
      maxWidth: width - 96,
      fontSize: 32,
      weight: FontWeight.bold,
      color: Colors.white,
    );

    final now = DateTime.now();
    drawText(
      'تاريخ الإصدار: ${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}',
      x: 48,
      y: 92,
      maxWidth: width - 96,
      fontSize: 20,
      color: Colors.white.withAlpha(230),
    );

    double cursorY = 185;
    drawText(
      'ملخص المؤشرات الرئيسية',
      x: 48,
      y: cursorY,
      maxWidth: width - 96,
      fontSize: 26,
      weight: FontWeight.bold,
      color: AppColors.primaryDark,
    );
    cursorY += 50;

    final kpiText =
        '• المتبرعون المسجلون: $totalDonors    '
        '• الاستغاثات النشطة: $activeRequestsCount    '
        '• بانتظار الاعتماد: $pendingRequestsCount    '
        '• المراكز الطبية: ${hospitals.length}';
    drawText(
      kpiText,
      x: 48,
      y: cursorY,
      maxWidth: width - 96,
      fontSize: 22,
      weight: FontWeight.w600,
    );

    cursorY += 68;
    drawText(
      'مخزون بنوك الدم بالمحافظة',
      x: 48,
      y: cursorY,
      maxWidth: width - 96,
      fontSize: 26,
      weight: FontWeight.bold,
      color: AppColors.primaryDark,
    );
    cursorY += 54;

    for (final hospital in hospitals) {
      final boxRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(48, cursorY, width - 96, 132),
        const Radius.circular(14),
      );
      canvas.drawRRect(
        boxRect,
        Paint()..color = AppColors.background,
      );
      canvas.drawRRect(
        boxRect,
        Paint()
          ..color = AppColors.border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      drawText(
        '${hospital.name}  —  ${hospital.stockStatus} (${hospital.stockPercent}%)',
        x: 72,
        y: cursorY + 18,
        maxWidth: width - 144,
        fontSize: 23,
        weight: FontWeight.bold,
      );

      final stockSummary = hospital.stock.entries
          .take(6)
          .map((e) => '${e.key}: ${e.value} كيس')
          .join('   |   ');
      drawText(
        stockSummary,
        x: 72,
        y: cursorY + 70,
        maxWidth: width - 144,
        fontSize: 19,
        color: AppColors.textSecondary,
      );

      cursorY += 152;
      if (cursorY > height - 100) break;
    }

    final picture = recorder.endRecording();
    final uiImage = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await uiImage.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = byteData!.buffer.asUint8List();

    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(12),
        build: (_) => pw.Center(
          child: pw.Image(pw.MemoryImage(pngBytes), fit: pw.BoxFit.contain),
        ),
      ),
    );

    final pdfBytes = await doc.save();
    final dir = await _exportDir();
    final ts = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/LifeStream_Aswan_Report_$ts.pdf');
    await file.writeAsBytes(pdfBytes, flush: true);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/pdf')],
      subject: 'تقرير التبرعات والمخزون الشهري - نبض الحياة أسوان',
    );
    return file.path;
  }
}
