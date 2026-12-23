import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/outlined_app_button.dart';
import '../../widgets/primary_button.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentSlide = 0;
  Timer? _autoSlideTimer;

  final List<Map<String, String>> _slides = [
    {
      'image': 'assets/images/welcome_banner.jpg',
      'title': 'تبرعك أمان وحياة لغيرك',
      'body':
          'تبرع آمن ومريح تحت إشراف طبي كامل داخل مستشفيات أسوان الجامعية والتخصصي ومراكز الدم المعتمدة.',
      'icon': 'favorite',
    },
    {
      'image': 'assets/images/welcome_2.jpg',
      'title': 'خريطة أسوان التفاعلية اللحظية',
      'body':
          'تابع أقرب مستشفى وبنك دم على خريطة أسوان ودراو وكوم أمبو، واعرف الفصائل المطلوبة والاتجاهات فوراً.',
      'icon': 'radar',
    },
    {
      'image': 'assets/images/welcome_3.jpg',
      'title': 'توثيق طبي واعتماد بالـ QR',
      'body':
          'اعتماد فوري للكوادر الطبية ومراجعة مخزون الفصائل وتأكيد التبرع الفعلي داخل المستشفى عبر رمز الـ QR.',
      'icon': 'verified_user',
    },
  ];

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_pageController.hasClients) {
        final nextPage = (_currentSlide + 1) % _slides.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  IconData _iconFor(String? name) {
    switch (name) {
      case 'radar':
        return Icons.radar_rounded;
      case 'verified_user':
        return Icons.verified_user_rounded;
      default:
        return Icons.favorite_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondaryText =
    isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary.withAlpha(isDark ? 40 : 38),
              theme.scaffoldBackgroundColor,
            ],
            stops: const [0.0, 0.5],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 32,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkPrimaryContainer
                                : AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const PulsingDot(),
                              const SizedBox(width: 8),
                              Text(
                                'شبكة طوارئ أسوان الموحدة',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.primary.withAlpha(45),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withAlpha(45),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  'assets/images/logo_mark.jpg',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'لايف ستريم',
                                  style:
                                  theme.textTheme.headlineMedium?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'نبض الحياة - أسوان',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: secondaryText,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'شبكة التبرع بالدم الموحدة والذكية بمحافظة أسوان',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: secondaryText,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 28),

                        // onboarding card
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurface
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.border,
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(10),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              SizedBox(
                                height: 315,
                                child: PageView.builder(
                                  controller: _pageController,
                                  onPageChanged: (index) {
                                    setState(() => _currentSlide = index);
                                  },
                                  itemCount: _slides.length,
                                  itemBuilder: (context, index) {
                                    final slide = _slides[index];
                                    return Column(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                          BorderRadius.circular(12),
                                          child: Image.asset(
                                            slide['image']!,
                                            height: 150,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
                                          children: [
                                            Icon(_iconFor(slide['icon']),
                                                color: AppColors.primary,
                                                size: 20),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                slide['title']!,
                                                style: theme
                                                    .textTheme.titleMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12),
                                          child: Text(
                                            slide['body']!,
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                              height: 1.5,
                                              fontSize: 13,
                                              color: secondaryText,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),

                              // page indicators
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children:
                                List.generate(_slides.length, (index) {
                                  final isActive = index == _currentSlide;
                                  return AnimatedContainer(
                                    duration:
                                    const Duration(milliseconds: 300),
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 4),
                                    height: 8,
                                    width: isActive ? 24 : 8,
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? AppColors.primary
                                          : (isDark
                                          ? AppColors.darkBorder
                                          : AppColors.border),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),
                        const SizedBox(height: 24),

                        PrimaryButton(
                          text: 'ابدأ الآن وانضم للشبكة',
                          icon: Icons.bloodtype_rounded,
                          onPressed: () {
                            context.read<AuthProvider?>()?.markOnboardingSeen();
                            context.push('/login-register?tab=register');
                          },
                        ),
                        const SizedBox(height: 12),
                        OutlinedAppButton(
                          text: 'تسجيل الدخول',
                          icon: Icons.login_rounded,
                          onPressed: () {
                            context.read<AuthProvider?>()?.markOnboardingSeen();
                            context.push('/login-register?tab=login');
                          },
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            context.read<AuthProvider?>()?.markOnboardingSeen();
                            context.go('/home');
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  'تخطي والتصفح كزائر للطوارئ',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: secondaryText,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(Icons.arrow_forward_rounded,
                                  size: 16, color: secondaryText),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Divider(
                          height: 1,
                          color:
                          isDark ? AppColors.darkBorder : AppColors.border,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.verified_rounded,
                                size: 16, color: AppColors.success),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'بإشراف بنك الدم الإقليمي بمحافظة أسوان',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: secondaryText,
                                  fontSize: 11,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// pulsing red dot used in the status badge
class PulsingDot extends StatefulWidget {
  const PulsingDot({super.key});

  @override
  State<PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget dot() => Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
    );

    return SizedBox(
      width: 16,
      height: 16,
      child: Stack(
        alignment: Alignment.center,
        children: [
          FadeTransition(
            opacity: Tween<double>(begin: 0.7, end: 0.0).animate(_c),
            child: ScaleTransition(
              scale: Tween<double>(begin: 1.0, end: 2.0).animate(_c),
              child: dot(),
            ),
          ),
          dot(),
        ],
      ),
    );
  }
}