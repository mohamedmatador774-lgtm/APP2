import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../services/mock_data_service.dart';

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
          _makeSound(
            frequency: 900,
            durationMs: 65,
            volume: 0.25,
          ),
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

class NotificationItem {
  final int id;
  final String title;
  final String message;
  final String type;
  final String time;
  final IconData icon;
  final String? relatedRequestId;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.time,
    required this.icon,
    this.relatedRequestId,
    this.isRead = false,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String selectedFilter = 'الكل';

  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: 1,
      title: '🚨 نداء دم عاجل يطابق فصيلتك (O-)',
      message: 'حالة حرجة بحاجة إلى كيسين دم O- في طوارئ الجراحة بمستشفى أسوان الجامعي (2.4 كم).',
      type: 'urgent',
      time: 'منذ 10 دقائق',
      icon: Icons.bloodtype,
      relatedRequestId: 'req_1',
      isRead: false,
    ),
    NotificationItem(
      id: 2,
      title: '🚨 استغاثة عاجلة لصفائح دموية A+',
      message: 'مطلوب متبرعون لصفائح دموية قسم العناية المركزة بمستشفى التأمين الصحي بأسوان.',
      type: 'urgent',
      time: 'منذ 25 دقيقة',
      icon: Icons.warning_amber_rounded,
      relatedRequestId: 'req_2',
      isRead: false,
    ),
    NotificationItem(
      id: 3,
      title: '❤️ شكراً لك! تبرعك ساهم في إنقاذ حياة',
      message: 'تبرعك الأخير ساهم في إنقاذ حياة مريض في قسم الأطفال بمستشفى الصداقة التخصصي بأسوان.',
      type: 'certificate',
      time: 'منذ ساعة',
      icon: Icons.workspace_premium,
      isRead: true,
    ),
    NotificationItem(
      id: 4,
      title: '📅 تذكير بموعد الفحص الدوري للتبرع',
      message: 'لقد مضى 90 يوماً على تبرعك الأخير. يمكنك الآن إجراء الفحص الشامل وإعادة التبرع.',
      type: 'medical',
      time: 'منذ ساعتين',
      icon: Icons.medical_services,
      isRead: true,
    ),
    NotificationItem(
      id: 5,
      title: '📢 حملة التبرع بالدم بجامعة أسوان',
      message: 'شارك في حملة التبرع بالدم بالمقر المركزي بمدينة صحاري أسوان وساهم في إنقاذ حياة.',
      type: 'campaign',
      time: 'منذ 3 ساعات',
      icon: Icons.volunteer_activism,
      isRead: true,
    ),
  ];

  int get unreadCount => _notifications.where((item) => !item.isRead).length;

  List<NotificationItem> get filteredNotifications {
    if (selectedFilter == 'استغاثات عاجلة') {
      return _notifications.where((n) => n.type == 'urgent').toList();
    }
    if (selectedFilter == 'تحديثات طبية') {
      return _notifications.where((n) => n.type == 'medical').toList();
    }
    if (selectedFilter == 'شهادات') {
      return _notifications.where((n) => n.type == 'certificate').toList();
    }
    if (selectedFilter == 'حملات ميدانية') {
      return _notifications.where((n) => n.type == 'campaign').toList();
    }
    return _notifications;
  }

  int countFor(String filter) {
    if (filter == 'الكل') return _notifications.length;
    if (filter == 'استغاثات عاجلة') return _notifications.where((n) => n.type == 'urgent').length;
    if (filter == 'تحديثات طبية') return _notifications.where((n) => n.type == 'medical').length;
    if (filter == 'شهادات') return _notifications.where((n) => n.type == 'certificate').length;
    if (filter == 'حملات ميدانية') return _notifications.where((n) => n.type == 'campaign').length;
    return 0;
  }

  void markAllAsRead() {
    AppSounds.playClick();
    setState(() {
      for (final item in _notifications) {
        item.isRead = true;
      }
    });
    final mockService = Provider.of<MockDataService>(context, listen: false);
    mockService.markAllNotificationsAsRead();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم تحديد جميع الإشعارات كمقروءة'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void openNotification(NotificationItem item) {
    AppSounds.playClick();
    setState(() {
      item.isRead = true;
    });

    if (item.type == 'urgent') {
      context.push('/request-details/${item.relatedRequestId ?? "req_1"}');
    } else if (item.type == 'certificate') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('شهادة شكر وتقدير من المركز الإقليمي لنقل الدم بأسوان ❤️'),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (item.type == 'medical') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تسجيل طلب حجز موعد الفحص الدوري ببنك الدم'),
        ),
      );
    } else if (item.type == 'campaign') {
      context.go('/map');
    }
  }

  Color cardColor(ThemeData theme, bool isDark, String type) {
    if (type == 'urgent') return isDark ? AppColors.darkPrimaryContainer : AppColors.primaryContainer;
    if (type == 'certificate') return isDark ? AppColors.darkSurfaceContainer : AppColors.successContainer;
    if (type == 'medical') return isDark ? AppColors.darkSurfaceContainer : AppColors.surfaceVariant;
    return isDark ? AppColors.darkSurface : AppColors.surface;
  }

  Color iconColor(String type) {
    if (type == 'urgent') return AppColors.primary;
    if (type == 'certificate') return AppColors.success;
    if (type == 'medical') return Colors.brown.shade700;
    return AppColors.warning;
  }

  String actionLabel(NotificationItem item) {
    if (item.type == 'urgent') return 'عرض الحالة والتبرع';
    if (item.type == 'certificate') return 'عرض شهادة الشكر';
    if (item.type == 'medical') return 'حجز موعد فحص دوري';
    return 'عرض تفاصيل الحملة';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentUser = Provider.of<MockDataService>(context).currentUser;

    final filters = [
      'الكل',
      'استغاثات عاجلة',
      'تحديثات طبية',
      'شهادات',
      'حملات ميدانية',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات والتنبيهات'),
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
            onPressed: markAllAsRead,
            child: Text(
              'تحديد الكل كمقروء',
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.primary,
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
                      'فصيلتك ${currentUser.bloodType}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const Text(
                      'أسوان، مصر',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _bannerTag('متبرع عام', Icons.favorite),
                    const SizedBox(width: 8),
                    _bannerTag('أولوية فائقة', Icons.priority_high),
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
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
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
              itemCount: filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = filters[index];
                final selected = selectedFilter == filter;

                return FilterChip(
                  label: Text('$filter (${countFor(filter)})'),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
                    fontSize: 12,
                    fontFamily: 'Cairo',
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  ),
                  selected: selected,
                  selectedColor: AppColors.primary,
                  backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
                  side: BorderSide(
                    color: selected ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.border),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onSelected: (_) {
                    AppSounds.playClick();
                    setState(() {
                      selectedFilter = filter;
                    });
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: filteredNotifications.isEmpty
                ? const Center(child: Text('لا توجد إشعارات حالياً'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredNotifications.length,
                    itemBuilder: (context, index) {
                      final item = filteredNotifications[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: cardColor(theme, isDark, item.type),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: item.isRead ? (isDark ? AppColors.darkBorder : AppColors.border) : AppColors.primary,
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
                                    backgroundColor: Colors.white,
                                    child: Icon(item.icon, color: iconColor(item.type)),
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
                                          item.message,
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
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    item.time,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                                      fontSize: 11,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => openNotification(item),
                                    child: Text(
                                      actionLabel(item),
                                      style: TextStyle(
                                        color: iconColor(item.type),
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
                        ),
                      );
                    },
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
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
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
                    setState(() {
                      AppSettings.notificationsEnabled = value;
                    });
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
                    setState(() {
                      AppSettings.urgentAlertsEnabled = value;
                    });
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('صوت الإشعارات والتنبيه'),
                  subtitle: const Text('تشغيل أو إيقاف صدى التنبيه'),
                  value: AppSettings.soundEnabled,
                  activeTrackColor: AppColors.primary,
                  onChanged: (value) {
                    setState(() {
                      AppSettings.soundEnabled = value;
                    });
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
