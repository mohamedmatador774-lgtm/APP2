import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifestream/core/constants.dart';
import 'package:lifestream/core/theme.dart';
import 'package:lifestream/core/theme_provider.dart';
import 'package:lifestream/features/home/home_screen.dart';
import 'package:lifestream/services/mock_data_service.dart';
import 'package:provider/provider.dart';

Widget _buildHomeTestHarness({
  ThemeMode themeMode = ThemeMode.light,
}) {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, __) => const HomeScreen(),
      ),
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
          body: Center(
            child: Text('Details:${state.pathParameters['id']}'),
          ),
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
      'HomeScreen renders all key UI sections and filters requests by blood type',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildHomeTestHarness());
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.appNameArabic), findsOneWidget);
    expect(find.text('أسوان، مصر'), findsOneWidget);
    expect(find.text('أهلاً بك، أحمد 👋'), findsOneWidget);
    expect(find.text('متصل الآن'), findsOneWidget);
    expect(find.text('أنقذ حياة، تبرع بالدم اليوم'), findsOneWidget);
    expect(find.text('إحصائيات المنظومة الحية'), findsOneWidget);
    expect(find.text('+50'), findsOneWidget);
    expect(find.text('+1,200'), findsOneWidget);
    expect(find.text('+2,500'), findsOneWidget);
    expect(find.text('خدمات سريعة'), findsOneWidget);
    expect(find.text('طلبات استغاثة عاجلة في أسوان'), findsOneWidget);
    expect(find.text('3 بلاغ الآن'), findsOneWidget);
    expect(find.text('مستشفى أسوان الجامعي'), findsOneWidget);
    expect(find.text('مستشفى أسوان التخصصي (الصداقة)'), findsOneWidget);

    // Filter to O- (حرج)
    await tester.ensureVisible(find.text('O- (حرج)'));
    await tester.tap(find.text('O- (حرج)'));
    await tester.pumpAndSettle();

    expect(find.text('1 بلاغ الآن'), findsOneWidget);
    expect(find.text('مستشفى أسوان الجامعي'), findsOneWidget);
    expect(find.text('مستشفى أسوان التخصصي (الصداقة)'), findsNothing);

    // Filter to AB+ (empty state) and reset
    await tester.ensureVisible(find.text('AB+'));
    await tester.tap(find.text('AB+'));
    await tester.pumpAndSettle();

    expect(find.text('0 بلاغ الآن'), findsOneWidget);
    expect(find.text('لا توجد بلاغات عاجلة لهذه الفصيلة حالياً'), findsOneWidget);

    await tester.ensureVisible(find.text('عرض كل الفصائل'));
    await tester.tap(find.text('عرض كل الفصائل'));
    await tester.pumpAndSettle();
    expect(find.text('3 بلاغ الآن'), findsOneWidget);
  });

  testWidgets(
      'HomeScreen supports location picker, availability toggle, and eligibility sheet',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildHomeTestHarness());
    await tester.pumpAndSettle();

    // Toggle availability status pill
    await tester.tap(find.text('متصل الآن'));
    await tester.pumpAndSettle();
    expect(find.text('غير متاح'), findsOneWidget);

    // Open location picker sheet and pick كوم أمبو
    await tester.tap(find.text('أسوان، مصر'));
    await tester.pumpAndSettle();
    expect(find.text('اختر النطاق الجغرافي في أسوان'), findsOneWidget);

    await tester.tap(find.text('كوم أمبو'));
    await tester.pumpAndSettle();
    expect(find.text('كوم أمبو'), findsOneWidget);

    // Scroll to eligibility banner and open guide sheet
    await tester.scrollUntilVisible(
      find.text('اقرأ الدليل'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('اقرأ الدليل'));
    await tester.pumpAndSettle();
    expect(find.text('دليل أهلية التبرع بالدم'), findsOneWidget);
    expect(find.text('استعراض دليل توافق الفصائل'), findsOneWidget);
  });

  testWidgets('HomeScreen renders cleanly in Dark Mode on narrow 320px width',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_buildHomeTestHarness(themeMode: ThemeMode.dark));
    await tester.pumpAndSettle();

    expect(find.text('أهلاً بك، أحمد 👋'), findsOneWidget);
    expect(find.text('أنقذ حياة، تبرع بالدم اليوم'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
