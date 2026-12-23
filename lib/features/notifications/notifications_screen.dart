import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/state/view_state.dart';
import '../../models/blood_request_model.dart';
import '../../models/notification_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/requests_provider.dart';
import '../../services/external_actions_service.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

// App Settings Configuration
class AppSettings {
  static bool notificationsEnabled = true;
  static bool urgentAlertsEnabled = true;
  static bool soundEnabled = true;
}

// Synthesized Audio System
class AppSounds {
  static final AudioPlayer _clickPlayer = AudioPlayer();
  static final AudioPlayer _notificationPlayer = AudioPlayer();

  static Uint8List _makeSound({
    required double frequency,
    required int durationMs,
    required double volume,
  }) {
    const sampleRate = 44100;
    final samples = (sampleRate * durationMs / 1000).round();
    final data = ByteData(44 + samples * 2);

    void writeText(int offset, String value) {
      for (int i = 0; i < value.length; i++) {
        data.setUint8(offset + i, value.codeUnitAt(i));
      }
    }

    writeText(0, 'RIFF');
    data.setUint32(4, 36 + samples * 2, Endian.little);
    writeText(8, 'WAVE');
    writeText(12, 'fmt ');
    data.setUint32(16, 16, Endian.little);
    data.setUint16(20, 1, Endian.little);
    data.setUint16(22, 1, Endian.little);
    data.setUint32(24, sampleRate, Endian.little);
    data.setUint32(28, sampleRate * 2, Endian.little);
    data.setUint16(32, 2, Endian.little);
    data.setUint16(34, 16, Endian.little);
    writeText(36, 'data');
    data.setUint32(40, samples * 2, Endian.little);

    for (int i = 0; i < samples; i++) {
      final fade = 1.0 - (i / samples);
      final wave = sin(2 * pi * frequency * i / sampleRate);
      final value = (wave * fade * volume * 32767).round();
      data.setInt16(44 + i * 2, value, Endian.little);
    }

    return data.buffer.asUint8List();
  }

  static Future<void> playClick() async {
    try {
      await _clickPlayer.stop();
      await _clickPlayer.play(
        BytesSource(
          _makeSound(frequency: 900, durationMs: 65, volume: 0.25),
        ),
      );
    } catch (e) {
      debugPrint('Click sound error: $e');
    }
  }

  static Future<void> playNotification({bool urgent = false}) async {
    if (!AppSettings.notificationsEnabled) return;
    if (!AppSettings.soundEnabled) return;
    if (urgent && !AppSettings.urgentAlertsEnabled) return;

    try {
      await _notificationPlayer.stop();
      await _notificationPlayer.play(
        BytesSource(
          _makeSound(
            frequency: urgent ? 1100 : 650,
            durationMs: urgent ? 450 : 300,
            volume: 0.45,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Notification sound error: $e');
    }
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'الكل';

  static const List<String> _filters = [
    'الكل',
    'استغاثات عاجلة',
    'تحديثات طبية',
    'شهادات',
    'حملات ميدانية',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userId = context.read<AuthProvider?>()?.currentUser?.id;
      if (userId != null) {
        context.read<NotificationsProvider?>()?.loadForUser(userId);
      }
      context.read<RequestsProvider?>()?.reload();
    });
  }

  List<NotificationModel> _filtered(List<NotificationModel> list) {
    switch (_selectedFilter) {
      case 'استغاثات عاجلة':
        return list.where((n) => n.type == 'criticalRequest').toList();
      case 'تحديثات طبية':
        return list.where((n) => n.type == 'medicalUpdate').toList();
      case 'شهادات':
        return list.where((n) => n.type == 'thanks').toList();
      case 'حملات ميدانية':
        return list.where((n) => n.type == 'fieldCampaign').toList();
      default:
        return list;
    }
  }

  int _countFor(List<NotificationModel> list, String filter) {
    switch (filter) {
      case 'الكل':
        return list.length;
      case 'استغاثات عاجلة':
        return list.where((n) => n.type == 'criticalRequest').length;
      case 'تحديثات طبية':
        return list.where((n) => n.type == 'medicalUpdate').length;
      case 'شهادات':
        return list.where((n) => n.type == 'thanks').length;
      case 'حملات ميدانية':
        return list.where((n) => n.type == 'fieldCampaign').length;
      default:
        return 0;
    }
  }

  Future<void> _markAllAsRead() async {
    AppSounds.playClick();
    await context.read<NotificationsProvider?>()?.markAllAsRead();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('تم تحديد جميع الإشعارات كمقروءة'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _openNotification(NotificationModel item) async {
    AppSounds.playClick();
    await context.read<NotificationsProvider?>()?.markAsRead(item.id);
    if (!mounted) return;

    if (item.relatedRequestId != null && item.relatedRequestId!.isNotEmpty) {
      context.push('/request-details/${item.relatedRequestId}');
    } else if (item.type == 'criticalRequest') {
      context.go('/requests');
    } else if (item.type == 'thanks') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'شهادة شكر وتقدير من المركز الإقليمي لنقل الدم بأسوان ❤️',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (item.type == 'medicalUpdate') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تسجيل طلب حجز موعد الفحص الدوري ببنك الدم'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (item.type == 'fieldCampaign') {
      context.go('/map');
    }
  }

  Future<void> _declineDirectRequest(
    NotificationModel item,
    BloodRequestModel? relatedRequest,
  ) async {
    final notificationsProvider = context.read<NotificationsProvider?>();
    final currentUser = context.read<AuthProvider?>()?.currentUser;
    if (notificationsProvider == null || currentUser == null) return;

    await notificationsProvider.markAsRead(item.id);

    if (relatedRequest != null &&
        relatedRequest.createdBy.isNotEmpty &&
        relatedRequest.createdBy != currentUser.id) {
      await notificationsProvider.sendCustomNotification(
        userId: relatedRequest.createdBy,
        type: 'general',
        title: 'تحديث بخصوص طلب التبرع (${relatedRequest.bloodType})',
        body:
            'اعتذر المتبرع ${currentUser.abbreviatedName} عن التمكن من الحضور حالياً إلى ${relatedRequest.hospitalName}. يمكنك اختيار متبرع آخر من شاشة البحث.',
        hospitalName: relatedRequest.hospitalName,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('تم إرسال اعتذارك للمُرسِل وتحديث الإشعار'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _confirmDelete(NotificationModel item) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الإشعار'),
        content: const Text('هل تريد حذف هذا الإشعار نهائياً؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              minimumSize: const Size(90, 40),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final deleted =
        await context.read<NotificationsProvider?>()?.deleteNotification(item.id) ??
            false;
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(deleted ? 'تم حذف الإشعار' : 'تعذر حذف الإشعار'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'criticalRequest':
        return Icons.bloodtype_rounded;
      case 'thanks':
        return Icons.workspace_premium_rounded;
      case 'medicalUpdate':
        return Icons.medical_services_rounded;
      case 'fieldCampaign':
        return Icons.volunteer_activism_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _cardColor(bool isDark, String type) {
    switch (type) {
      case 'criticalRequest':
        return isDark
            ? AppColors.darkPrimaryContainer
            : AppColors.primaryContainer;
      case 'thanks':
        return isDark
            ? AppColors.darkSurfaceContainer
            : AppColors.successContainer;
      case 'medicalUpdate':
        return isDark
            ? AppColors.darkSurfaceContainer
            : AppColors.surfaceVariant;
      default:
        return isDark ? AppColors.darkSurface : AppColors.surface;
    }
  }

  Color _iconColor(String type) {
    switch (type) {
      case 'criticalRequest':
        return AppColors.primary;
      case 'thanks':
        return AppColors.success;
      case 'medicalUpdate':
        return Colors.brown.shade700;
      case 'fieldCampaign':
        return AppColors.warning;
      default:
        return AppColors.primary;
    }
  }

  String _actionLabel(NotificationModel item) {
    switch (item.type) {
      case 'criticalRequest':
        return item.relatedRequestId != null
            ? 'قبول / عرض الحالة والتبرع'
            : 'عرض الطلبات المتاحة';
      case 'thanks':
        return item.relatedRequestId != null
            ? 'عرض تفاصيل الحالة'
            : 'عرض شهادة الشكر';
      case 'medicalUpdate':
        return 'حجز موعد فحص دوري';
      case 'fieldCampaign':
        return 'عرض المسار';
      default:
        return 'تمت القراءة';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authProvider = context.watch<AuthProvider?>();
    final notificationsProvider = context.watch<NotificationsProvider?>();
    final requestsProvider = context.watch<RequestsProvider?>();

    final currentUser = authProvider?.currentUser;
    final allNotifications = notificationsProvider?.notifications ?? const [];
    final filteredList = _filtered(allNotifications);
    final unreadCount = notificationsProvider?.unreadCount ?? 0;
    final activeUrgentCount = requestsProvider?.activeRequests.length ?? 0;
    final status = notificationsProvider?.status ?? ViewStatus.data;

    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('الإشعارات والتنبيهات'),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
          TextButton(
            onPressed: unreadCount > 0 ? _markAllAsRead : null,
            child: Text(
              'تحديد الكل كمقروء',
              style: theme.textTheme.labelMedium?.copyWith(
                color: unreadCount > 0
                    ? AppColors.primary
                    : theme.disabledColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Banner
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'فصيلتك ${currentUser?.bloodType ?? 'O-'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'أسوان الآن: $activeUrgentCount طلبات عاجلة',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _bannerTag(
                      currentUser?.bloodType == 'O-'
                          ? 'متبرع عام'
                          : 'متبرع مسجل',
                      Icons.favorite,
                    ),
                    _bannerTag(
                      currentUser?.isVerified == true
                          ? 'حساب موثق'
                          : 'أولوية فائقة',
                      Icons.priority_high,
                    ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الإشعارات',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'لديك $unreadCount غير مقروءة',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Filters
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final selected = _selectedFilter == filter;
                final count = _countFor(allNotifications, filter);

                return FilterChip(
                  label: Text('$filter ($count)'),
                  labelStyle: TextStyle(
                    color: selected
                        ? Colors.white
                        : (isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary),
                    fontSize: 12,
                    fontFamily: 'Cairo',
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  ),
                  selected: selected,
                  selectedColor: AppColors.primary,
                  backgroundColor:
                      isDark ? AppColors.darkSurface : AppColors.surface,
                  side: BorderSide(
                    color: selected
                        ? AppColors.primary
                        : (isDark ? AppColors.darkBorder : AppColors.border),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onSelected: (_) {
                    AppSounds.playClick();
                    setState(() => _selectedFilter = filter);
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: status == ViewStatus.loading
                ? const LoadingView(message: 'جاري تحميل الإشعارات...')
                : status == ViewStatus.error
                    ? ErrorView(
                        message: notificationsProvider?.errorMessage ??
                            'تعذر تحميل الإشعارات',
                        onRetry: () => notificationsProvider?.reload(),
                      )
                    : filteredList.isEmpty
                        ? EmptyView(
                            icon: Icons.notifications_off_outlined,
                            title: 'لا توجد إشعارات في هذا التصنيف',
                            actionLabel: _selectedFilter == 'الكل'
                                ? null
                                : 'عرض الكل',
                            onAction: _selectedFilter == 'الكل'
                                ? null
                                : () => setState(() => _selectedFilter = 'الكل'),
                          )
                        : RefreshIndicator(
                            color: AppColors.primary,
                            onRefresh: () async {
                              await notificationsProvider?.reload();
                            },
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: filteredList.length,
                              itemBuilder: (context, index) {
                                final item = filteredList[index];
                                final relatedReq = item.relatedRequestId != null
                                    ? requestsProvider?.getById(
                                        item.relatedRequestId!,
                                      )
                                    : null;
                                return _NotificationCard(
                                  item: item,
                                  relatedRequest: relatedReq,
                                  cardColor: _cardColor(isDark, item.type),
                                  icon: _iconFor(item.type),
                                  iconColor: _iconColor(item.type),
                                  actionLabel: _actionLabel(item),
                                  onTap: () => _openNotification(item),
                                  onCall: relatedReq != null &&
                                          relatedReq.contactPhone.isNotEmpty
                                      ? () => ExternalActionsService.dialPhone(
                                            context,
                                            relatedReq.contactPhone,
                                          )
                                      : null,
                                  onDecline: item.type == 'criticalRequest' &&
                                          relatedReq != null
                                      ? () => _declineDirectRequest(
                                            item,
                                            relatedReq,
                                          )
                                      : null,
                                  onDelete: () => _confirmDelete(item),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _bannerTag(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(40),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationModel item;
  final BloodRequestModel? relatedRequest;
  final Color cardColor;
  final IconData icon;
  final Color iconColor;
  final String actionLabel;
  final VoidCallback onTap;
  final VoidCallback? onCall;
  final VoidCallback? onDecline;
  final VoidCallback onDelete;

  const _NotificationCard({
    required this.item,
    this.relatedRequest,
    required this.cardColor,
    required this.icon,
    required this.iconColor,
    required this.actionLabel,
    required this.onTap,
    this.onCall,
    this.onDecline,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.isRead
              ? (isDark ? AppColors.darkBorder : AppColors.border)
              : AppColors.primary,
          width: item.isRead ? 1.0 : 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.surface,
                  child: Icon(icon, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.body,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!item.isRead)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 6, left: 4),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.more_vert_rounded, size: 20),
                  onSelected: (value) {
                    if (value == 'delete') {
                      onDelete();
                    } else if (value == 'read') {
                      onTap();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'read',
                      child: Text('تحديد كمقروء'),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'حذف الإشعار',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.timestamp,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (onCall != null)
                      IconButton(
                        tooltip: 'اتصال بطالب الدم',
                        onPressed: onCall,
                        icon: Icon(
                          Icons.call_rounded,
                          size: 18,
                          color: iconColor,
                        ),
                      ),
                    if (onDecline != null)
                      TextButton(
                        onPressed: onDecline,
                        child: Text(
                          'اعتذار',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    TextButton(
                      onPressed: onTap,
                      child: Text(
                        actionLabel,
                        style: TextStyle(
                          color: iconColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات الإشعارات والتنبيهات'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('تفعيل الإشعارات'),
                  subtitle: const Text('استقبال إشعارات التطبيق في الخلفية'),
                  value: AppSettings.notificationsEnabled,
                  activeTrackColor: AppColors.primary,
                  onChanged: (value) {
                    AppSounds.playClick();
                    setState(() => AppSettings.notificationsEnabled = value);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('الاستغاثات العاجلة'),
                  subtitle: const Text('تنبيهات فورية لطلبات الدم الحرجة بأسوان'),
                  value: AppSettings.urgentAlertsEnabled,
                  activeTrackColor: AppColors.primary,
                  onChanged: (value) {
                    AppSounds.playClick();
                    setState(() => AppSettings.urgentAlertsEnabled = value);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('صوت الإشعارات والتنبيه'),
                  subtitle: const Text('تشغيل أو إيقاف صدى التنبيه'),
                  value: AppSettings.soundEnabled,
                  activeTrackColor: AppColors.primary,
                  onChanged: (value) {
                    setState(() => AppSettings.soundEnabled = value);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
