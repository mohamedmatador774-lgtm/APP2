import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'core/theme_provider.dart';
import 'data/local/app_dependencies.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/donations_provider.dart';
import 'providers/donors_search_provider.dart';
import 'providers/hospitals_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/requests_provider.dart';
import 'services/mock_data_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final deps = await AppDependencies.create();
  runApp(LifeStreamApp(dependencies: deps));
}

class LifeStreamApp extends StatefulWidget {
  final AppDependencies? dependencies;

  const LifeStreamApp({super.key, this.dependencies});

  @override
  State<LifeStreamApp> createState() => _LifeStreamAppState();
}

class _LifeStreamAppState extends State<LifeStreamApp> {
  late final ThemeProvider _themeProvider;
  late final MockDataService _mockDataService;
  AuthProvider? _authProvider;
  HospitalsProvider? _hospitalsProvider;
  RequestsProvider? _requestsProvider;
  DonationsProvider? _donationsProvider;
  NotificationsProvider? _notificationsProvider;
  DonorsSearchProvider? _donorsSearchProvider;
  AdminProvider? _adminProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final deps = widget.dependencies;
    _themeProvider = ThemeProvider(deps?.settingsRepository);
    _mockDataService = MockDataService();

    if (deps != null) {
      _authProvider = AuthProvider(
        authRepository: deps.authRepository,
        userRepository: deps.userRepository,
        settingsRepository: deps.settingsRepository,
      )..restoreSession();
      _hospitalsProvider = HospitalsProvider(deps.hospitalRepository)..reload();
      _requestsProvider =
          RequestsProvider(deps.bloodRequestRepository)..reload();
      _donationsProvider = DonationsProvider(deps.donationRepository)..reload();
      _notificationsProvider =
          NotificationsProvider(deps.notificationRepository);
      _donorsSearchProvider = DonorsSearchProvider(deps.userRepository)
        ..search(bloodType: 'O-', city: 'أسوان', area: 'كل المناطق');
      _adminProvider = AdminProvider(
        requestRepository: deps.bloodRequestRepository,
        userRepository: deps.userRepository,
        hospitalRepository: deps.hospitalRepository,
        notificationRepository: deps.notificationRepository,
      );
    }

    _router = createAppRouter(authProvider: _authProvider);
  }

  @override
  void dispose() {
    _router.dispose();
    _themeProvider.dispose();
    _mockDataService.dispose();
    _authProvider?.dispose();
    _hospitalsProvider?.dispose();
    _requestsProvider?.dispose();
    _donationsProvider?.dispose();
    _notificationsProvider?.dispose();
    _donorsSearchProvider?.dispose();
    _adminProvider?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _themeProvider),
        ChangeNotifierProvider.value(value: _mockDataService),
        if (_authProvider != null)
          ChangeNotifierProvider.value(value: _authProvider!),
        if (_hospitalsProvider != null)
          ChangeNotifierProvider.value(value: _hospitalsProvider!),
        if (_requestsProvider != null)
          ChangeNotifierProvider.value(value: _requestsProvider!),
        if (_donationsProvider != null)
          ChangeNotifierProvider.value(value: _donationsProvider!),
        if (_notificationsProvider != null)
          ChangeNotifierProvider.value(value: _notificationsProvider!),
        if (_donorsSearchProvider != null)
          ChangeNotifierProvider.value(value: _donorsSearchProvider!),
        if (_adminProvider != null)
          ChangeNotifierProvider.value(value: _adminProvider!),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp.router(
            title: 'LifeStream - نبض الحياة أسوان',
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            supportedLocales: const [
              Locale('ar'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
