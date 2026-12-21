import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'LifeStream';
  static const String appNameArabic = 'نبض الحياة - أسوان';
  static const String tagline = 'قطرة دم = حياة جديدة أمل مريض في أسوان';

  static const List<String> bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  static const List<String> aswanCities = [
    'مدينة أسوان',
    'كوم أمبو',
    'إدفو',
    'دراو',
    'نصر النوبة',
    'المحمودية',
    'طريق السادات',
  ];

  static const List<String> hospitalList = [
    'مستشفى أسوان الجامعي (طريق المطار)',
    'مستشفى أسوان التخصصي بالصداقة الجديدة',
    'مستشفى التأمين الصحي أسوان',
    'مستشفى كوم أمبو المركزي',
    'مستشفى حورس العام (إدفو)',
    'مستشفى دراو المركزي',
    'بنك دم مستشفى الحميات',
  ];
}

class AppColors {
  // Brand Crimson Palette (Light Mode)
  static const Color primary = Color(0xFFD32F2F);
  static const Color primaryDark = Color(0xFFB71C1C);
  static const Color primaryContainer = Color(0xFFFFEBEE);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFFB71C1C);

  // Background & Surfaces
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0EDED);
  static const Color border = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFEEEEEE);

  // Text & Typography
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textDisabled = Color(0xFF9E9E9E);

  // Functional Status
  static const Color success = Color(0xFF2E7D32);
  static const Color successContainer = Color(0xFFE8F5E9);
  static const Color onSuccessContainer = Color(0xFF1B5E20);

  static const Color warning = Color(0xFFF9A825);
  static const Color warningContainer = Color(0xFFFFF8E1);
  static const Color onWarningContainer = Color(0xFFF57F17);

  static const Color error = Color(0xFFC62828);
  static const Color errorContainer = Color(0xFFFFEBEE);

  // Dark Mode Overrides
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkSurfaceContainer = Color(0xFF252525);
  static const Color darkBorder = Color(0xFF2C2C2C);
  static const Color darkTextPrimary = Color(0xFFE0E0E0);
  static const Color darkTextSecondary = Color(0xFFA0A0A0);
  static const Color darkPrimaryContainer = Color(0xFF3D0B0B);

  // Extended Accent & Surface Tones
  static const Color heroGradientEnd = Color(0xFFA71414);
  static const Color softRoseSurface = Color(0xFFFFF1F1);
  static const Color softRoseSelected = Color(0xFFFFF3F3);
  static const Color darkRoseAccent = Color(0xFFFFB3AC);
  static const Color mutedRoseText = Color(0xFF5B403D);

  // Map Canvas Colors
  static const Color mapLightBg = Color(0xFFF4F1EA);
  static const Color mapDarkBg = Color(0xFF181A1B);
  static const Color mapNileLight = Color(0xFFB3D1F2);
  static const Color mapNileDark = Color(0xFF1E3A5F);
  static const Color mapRoadLight = Color(0xFFE5DFC5);
  static const Color mapRoadDark = Color(0xFF2C2C2C);
}
