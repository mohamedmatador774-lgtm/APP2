import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/admin/admin_dashboard_screen.dart';
import '../features/auth/login_register_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/compatibility/compatibility_screen.dart';
import '../features/home/home_screen.dart';
import '../features/map/map_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/requests/create_request_screen.dart';
import '../features/requests/qr_screen.dart';
import '../features/requests/request_details_screen.dart';
import '../features/requests/requests_screen.dart';
import '../features/requests/verify_donation_qr_screen.dart';
import '../features/search/search_screen.dart';
import '../providers/auth_provider.dart';
import '../widgets/bottom_nav_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

const Set<String> _protectedPrefixes = {
  '/create-request',
  '/qr',
  '/notifications',
  '/profile',
  '/requests',
  '/verify-donation',
};

/// Creates the application [GoRouter] with auth and admin-only route guards.
GoRouter createAppRouter({
  AuthProvider? authProvider,
  String initialLocation = '/splash',
}) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: authProvider,
    redirect: (context, state) {
      if (authProvider == null) return null;

      final location = state.matchedLocation;
      final isLoggedIn = authProvider.isLoggedIn;
      final isAdmin = authProvider.isAdmin;

      // Admin route is strictly restricted to admin accounts.
      if (location == '/admin') {
        if (!isLoggedIn) {
          return '/login-register?tab=login';
        }
        if (!isAdmin) {
          return '/home';
        }
        return null;
      }

      // Admin accounts operate exclusively in their administrative workspace
      // and never enter donor-only flows.
      if (isLoggedIn && isAdmin) {
        const adminAllowedPrefixes = {
          '/admin',
          '/map',
          '/notifications',
          '/request-details',
          '/verify-donation',
        };
        final isAllowed = adminAllowedPrefixes.any(
          (prefix) => location == prefix || location.startsWith('$prefix/'),
        );
        if (!isAllowed) {
          return '/admin';
        }
      }

      // Guest users trying to access protected screens go to auth screen.
      final isProtected = _protectedPrefixes.any(
        (prefix) => location == prefix || location.startsWith('$prefix/'),
      );
      if (isProtected && !isLoggedIn) {
        return '/login-register?tab=login';
      }

      return null;
    },
    routes: [
      // Bottom Navigation Shell Route
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return BottomNavShell(navigationShell: navigationShell);
        },
        branches: [
          // 0: Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // 1: Search
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          // 2: Map
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                builder: (context, state) => const MapScreen(),
              ),
            ],
          ),
          // 3: Requests
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/requests',
                builder: (context, state) => const RequestsScreen(),
              ),
            ],
          ),
          // 4: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Standalone Full-screen Routes
      GoRoute(
        path: '/splash',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login-register',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final tab = state.uri.queryParameters['tab'] ?? 'register';
          return LoginRegisterScreen(initialTab: tab);
        },
      ),
      GoRoute(
        path: '/create-request',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final bloodType = state.uri.queryParameters['bloodType'];
          return CreateRequestScreen(initialBloodType: bloodType);
        },
      ),
      GoRoute(
        path: '/request-details/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'req_1';
          return RequestDetailsScreen(requestId: id);
        },
      ),
      GoRoute(
        path: '/qr/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'req_1';
          return QrScreen(requestId: id);
        },
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/compatibility',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CompatibilityScreen(),
      ),
      GoRoute(
        path: '/admin',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/verify-donation',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const VerifyDonationQrScreen(),
      ),
    ],
  );
}

final GoRouter appRouter = createAppRouter();
