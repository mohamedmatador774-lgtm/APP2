import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifestream/core/constants.dart';
import 'package:lifestream/core/theme.dart';
import 'package:lifestream/core/theme_provider.dart';
import 'package:lifestream/data/local/app_dependencies.dart';
import 'package:lifestream/features/home/home_screen.dart';
import 'package:lifestream/providers/auth_provider.dart';
import 'package:lifestream/providers/donations_provider.dart';
import 'package:lifestream/providers/donors_search_provider.dart';
import 'package:lifestream/providers/hospitals_provider.dart';
import 'package:lifestream/providers/notifications_provider.dart';
import 'package:lifestream/providers/requests_provider.dart';
import 'package:provider/provider.dart';

Future<Widget> _buildHomeTestHarness(
  AppDependencies deps, {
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

  final donors = DonorsSearchProvider(deps.userRepository);
  await donors.search(bloodType: 'O-', city: 'أسوان', area: 'كل المناطق');

  final donations = DonationsProvider(deps.donationRepository);
  await donations.reload();

  final hospitals = HospitalsProvider(deps.hospitalRepository);
  await hospitals.reload();

  final notifications = NotificationsProvider(deps.notificationRepository);
  await notifications.loadForUser(auth.currentUser!.id);

  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(
        path: '/search',
        builder: (_, __) => const Scaffold(body: Center(child: Text('Search'))),
      ),
      GoRoute(
        path: '/map',
        builder: (_, __) => const Scaffold(body: Center(child: Text('Map'))),
      ),
      GoRoute(
        path: '/create-request',
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('CreateRequest'))),
      ),
      GoRoute(
        path: '/compatibility',
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('Compatibility'))),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('Notifications'))),
      ),
      GoRoute(
        path: '/request-details/:id',
        builder: (_, state) => Scaffold(
          body: Center(child: Text('Details:${state.pathParameters['id']}')),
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
      ChangeNotifierProvider.value(value: donors),
      ChangeNotifierProvider.value(value: donations),
      ChangeNotifierProvider.value(value: hospitals),
      ChangeNotifierProvider.value(value: notifications),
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
    tempDir = await Directory.systemTemp.createTemp('lifestream_home_test_');
    deps = await AppDependencies.create(testDirectory: tempDir.path);
  });

  tearDown(() async {
    await deps.hiveService.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  testWidgets('HomeScreen renders live data and filters requests by blood type',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final widget = await tester.runAsync(() => _buildHomeTestHarness(deps));
    await tester.pumpWidget(widget!);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(AppConstants.appNameArabic), findsOneWidget);
    expect(find.text('أهلاً بك، أحمد 👋'), findsOneWidget);
    expect(find.text('2 بلاغ الآن'), findsOneWidget);
    expect(find.text('مستشفى أسوان الجامعي'), findsOneWidget);
    expect(find.text('مستشفى أسوان التخصصي (الصداقة)'), findsOneWidget);

    await tester.ensureVisible(find.text('O- (حرج)'));
    await tester.tap(find.text('O- (حرج)'));
    await tester.pump();

    expect(find.text('1 بلاغ الآن'), findsOneWidget);
  });
}
