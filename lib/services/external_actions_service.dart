import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Launches external Phone Dialer and Google Maps navigation intents.
class ExternalActionsService {
  ExternalActionsService._();

  static void _showError(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
  }

  /// Opens the device phone dialer with [phone] pre-filled.
  static Future<void> dialPhone(BuildContext context, String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.isEmpty) {
      _showError(context, 'رقم الهاتف غير متاح حالياً');
      return;
    }

    final uri = Uri(scheme: 'tel', path: cleaned);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _showError(context, 'تعذر فتح تطبيق الهاتف للاتصال بـ $cleaned');
      }
    } catch (_) {
      if (context.mounted) {
        _showError(context, 'تعذر فتح تطبيق الهاتف على هذا الجهاز');
      }
    }
  }

  /// Opens Google Maps directions to ([latitude], [longitude]).
  static Future<void> openDirections(
    BuildContext context, {
    required double latitude,
    required double longitude,
    required String label,
  }) async {
    final encodedLabel = Uri.encodeComponent(label);
    final candidates = <Uri>[
      Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&travelmode=driving',
      ),
      Uri.parse(
        'geo:$latitude,$longitude?q=$latitude,$longitude($encodedLabel)',
      ),
    ];

    for (final uri in candidates) {
      try {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (launched) return;
      } catch (_) {
        // Try next URI candidate.
      }
    }

    if (context.mounted) {
      _showError(context, 'تعذر فتح تطبيق الخرائط للاتجاهات إلى $label');
    }
  }
}
