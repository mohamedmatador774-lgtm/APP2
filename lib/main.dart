import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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

class LifeStreamApp extends StatelessWidget {
  final AppDependencies? dependencies;

  const LifeStreamApp({super.key, this.dependencies});

  @override
  Widget build(BuildContext context) {
    final deps = dependencies;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(deps?.settingsRepository),
        ),
        ChangeNotifierProvider(create: (_) => MockDataService()),
        if (deps != null) ...[
          ChangeNotifierProvider(
            create: (_) => AuthProvider(
              authRepository: deps.authRepository,
              userRepository: deps.userRepository,
              settingsRepository: deps.settingsRepository,
            )..restoreSession(),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                HospitalsProvider(deps.hospitalRepository)..reload(),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                RequestsProvider(deps.bloodRequestRepository)..reload(),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                DonationsProvider(deps.donationRepository)..reload(),
          ),
          ChangeNotifierProvider(
            create: (_) => NotificationsProvider(deps.notificationRepository),
          ),
          ChangeNotifierProvider(
            create: (_) => DonorsSearchProvider(deps.userRepository),
          ),
          ChangeNotifierProvider(
            create: (_) => AdminProvider(
              requestRepository: deps.bloodRequestRepository,
              userRepository: deps.userRepository,
              hospitalRepository: deps.hospitalRepository,
              notificationRepository: deps.notificationRepository,
            ),
          ),
        ],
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
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
