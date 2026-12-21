import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifestream/core/theme.dart';
import 'package:lifestream/core/theme_provider.dart';
import 'package:lifestream/data/local/app_dependencies.dart';
import 'package:lifestream/features/requests/qr_screen.dart';
import 'package:lifestream/features/requests/request_details_screen.dart';
import 'package:lifestream/providers/auth_provider.dart';
import 'package:lifestream/providers/donations_provider.dart';
import 'package:lifestream/providers/requests_provider.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

Future<Widget> _buildTestHarness(
  AppDependencies deps, {
  required String initialLocation,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  final auth = AuthProvider(
    authRepository: deps.authRepository,
    userRepository: deps.userRepository,
    settingsRepository: deps.settingsRepository,
  );
  await auth.login(phone: '01012345678', password: '12345678');

  final requests = RequestsProvider(deps.bloodRequestRepository);
  await requests.reload();

  final donations = DonationsProvider(deps.donationRepository);
  await donations.reload();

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
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(deps.settingsRepository),
      ),
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider.value(value: requests),
      ChangeNotifierProvider.value(value: donations),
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
  late Directory tempDir;
  late AppDependencies deps;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifestream_qr_test_');
    deps = await AppDependencies.create(testDirectory: tempDir.path);
  });

  tearDown(() async {
    await deps.hiveService.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  testWidgets('RequestDetailsScreen displays request and QrScreen renders QR',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final widget = await tester.runAsync(
      () => _buildTestHarness(deps, initialLocation: '/request-details/req_1'),
    );
    await tester.pumpWidget(widget!);
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('تفاصيل حالة الاستغاثة'), findsOneWidget);
    expect(find.text('مستشفى أسوان الجامعي'), findsOneWidget);
    expect(find.textContaining('تم جمع: 1 من 3'), findsOneWidget);

    final qrWidget = await tester.runAsync(
      () => _buildTestHarness(deps, initialLocation: '/qr/don_req1_seed'),
    );
    await tester.pumpWidget(qrWidget!);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('ASW-DONOR-8941'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
  });
}
