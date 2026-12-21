import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifestream/core/theme.dart';
import 'package:lifestream/core/theme_provider.dart';
import 'package:lifestream/features/requests/qr_screen.dart';
import 'package:lifestream/features/requests/request_details_screen.dart';
import 'package:lifestream/services/mock_data_service.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

Widget _buildTestHarness({
  required String initialLocation,
  ThemeMode themeMode = ThemeMode.light,
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, __) => const Scaffold(body: Center(child: Text('Home'))),
      ),
      GoRoute(
        path: '/request-details/:id',
        builder: (_, state) => RequestDetailsScreen(
          requestId: state.pathParameters['id'] ?? 'req_1',
        ),
      ),
      GoRoute(
        path: '/qr/:id',
        builder: (_, state) => QrScreen(
          requestId: state.pathParameters['id'] ?? 'req_1',
        ),
      ),
    ],
  );

  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ChangeNotifierProvider(create: (_) => MockDataService()),
    ],
    child: MaterialApp.router(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    ),
  );
}

void main() {
  testWidgets(
      'RequestDetailsScreen renders mock data, timer ticks, and navigates to QrScreen',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
        _buildTestHarness(initialLocation: '/request-details/req_2'));
    await tester.pumpAndSettle();

    expect(find.text('تفاصيل حالة الاستغاثة'), findsOneWidget);
    expect(find.text('مستشفى أسوان التخصصي (الصداقة)'), findsOneWidget);
    expect(find.text('A+'), findsOneWidget);
    expect(find.textContaining('تم جمع: 1 من 3'), findsOneWidget);
    expect(find.textContaining('42:00'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('41:58'), findsOneWidget);

    await tester.tap(find.text('اتصال بمسؤول الحالة'));
    await tester.pump();
    expect(find.textContaining('د. محمد كامل'), findsWidgets);

    await tester.tap(find.text('أنا جاهز للتبرع الآن (قبول النداء)'));
    await tester.pumpAndSettle();

    expect(find.text('تأكيد الاستجابة للتبرع'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
  });

  testWidgets(
      'QrScreen copies verification code and shows cancel confirmation dialog',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        final args = call.arguments as Map<dynamic, dynamic>;
        copiedText = args['text'] as String?;
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await tester.pumpWidget(_buildTestHarness(initialLocation: '/qr/req_1'));
    await tester.pumpAndSettle();

    expect(find.text('ASW-DONOR-8942'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);

    await tester.ensureVisible(find.text('نسخ'));
    await tester.tap(find.text('نسخ'));
    await tester.pump();
    expect(copiedText, 'ASW-DONOR-8942');
    expect(find.textContaining('تم النسخ'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('إلغاء الاستجابة (في حال تعذر الحضور)'),
      200,
    );
    await tester.tap(find.text('إلغاء الاستجابة (في حال تعذر الحضور)'));
    await tester.pumpAndSettle();

    expect(find.text('تأكيد إلغاء الاستجابة'), findsOneWidget);
  });

  testWidgets('Both screens render cleanly in Dark Mode without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildTestHarness(
        initialLocation: '/request-details/req_1',
        themeMode: ThemeMode.dark,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('مستشفى أسوان الجامعي'), findsOneWidget);

    await tester.tap(find.text('أنا جاهز للتبرع الآن (قبول النداء)'));
    await tester.pumpAndSettle();
    expect(find.byType(QrImageView), findsOneWidget);
  });
}
