import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/state/view_state.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notifications_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    );
    _scale = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _controller.forward();

    _timer = Timer(const Duration(milliseconds: 1800), _navigateNext);
  }

  Future<void> _navigateNext() async {
    if (!mounted) return;

    final authProvider = context.read<AuthProvider?>();
    final notificationsProvider = context.read<NotificationsProvider?>();

    if (authProvider == null) {
      context.go('/welcome');
      return;
    }

    if (authProvider.status == ViewStatus.loading) {
      await authProvider.restoreSession();
    }
    if (!mounted) return;

    if (authProvider.isLoggedIn) {
      final user = authProvider.currentUser!;
      await notificationsProvider?.loadForUser(user.id);
      if (!mounted) return;
      context.go(authProvider.isAdmin ? '/admin' : '/home');
    } else if (!authProvider.onboardingSeen) {
      context.go('/welcome');
    } else {
      context.go('/login-register?tab=login');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final onPrimary = theme.colorScheme.onPrimary;

    return Scaffold(
      backgroundColor: primary,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: onPrimary,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Icon(
                    Icons.monitor_heart_rounded,
                    color: primary,
                    size: 56,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  AppConstants.appName,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppConstants.appNameArabic,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: onPrimary.withAlpha(220),
                  ),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
