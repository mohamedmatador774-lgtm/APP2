import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/state/view_state.dart';
import '../../models/blood_request_model.dart';
import '../../models/hospital_model.dart';
import '../../providers/hospitals_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/outlined_app_button.dart';
import '../../widgets/primary_button.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  HospitalModel? _selectedHospital;
  String _selectedFilter = 'الكل';
  final TextEditingController _searchController = TextEditingController();
  double _zoomScale = 1.0;
  bool _showGridOverlay = true;

  static const List<String> _filters = [
    'الكل',
    'O- (حرجة)',
    'B-',
    'A+',
    'بنك دم 24 ساعة',
  ];

  static const List<Alignment> _pinAlignments = [
    Alignment(0.32, -0.18), // University
    Alignment(-0.22, 0.14), // Specialist
    Alignment(-0.48, -0.25), // Health Insurance
    Alignment(0.28, -0.58), // Kom Ombo
    Alignment(-0.25, -0.72), // Daraw
    Alignment(0.15, 0.25), // Fever hospital
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BloodRequestModel> _activeRequestsForHospital(
    HospitalModel hospital,
    List<BloodRequestModel> activeRequests,
  ) {
    return activeRequests.where((r) => r.hospitalId == hospital.id).toList();
  }

  String _markerBadgeLabel(
    HospitalModel hospital,
    List<BloodRequestModel> activeForHospital,
  ) {
    if (activeForHospital.isNotEmpty) {
      return activeForHospital.first.bloodType;
    }
    if (hospital.urgentBloodTypes.isNotEmpty) {
      return hospital.urgentBloodTypes.first;
    }
    return hospital.has24hBank ? '24س' : 'بنك دم';
  }

  void _zoomIn() {
    setState(() {
      _zoomScale = (_zoomScale + 0.15).clamp(0.85, 1.45);
    });
  }

  void _zoomOut() {
    setState(() {
      _zoomScale = (_zoomScale - 0.15).clamp(0.85, 1.45);
    });
  }

  void _resetCenter(List<HospitalModel> hospitals) {
    setState(() {
      _zoomScale = 1.0;
      if (hospitals.isNotEmpty) {
        _selectedHospital = hospitals.first;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hospitalsProvider = context.watch<HospitalsProvider?>();
    final requestsProvider = context.watch<RequestsProvider?>();
    final notificationsProvider = context.watch<NotificationsProvider?>();

    final hospitals = hospitalsProvider?.hospitals ?? const <HospitalModel>[];
    final activeRequests =
        requestsProvider?.activeRequests ?? const <BloodRequestModel>[];
    final status = hospitalsProvider?.status ?? ViewStatus.data;
    final unreadCount = notificationsProvider?.unreadCount ?? 0;

    final filteredHospitals = hospitals.where((hospital) {
      final query = _searchController.text.trim();
      final matchesQuery = query.isEmpty ||
          hospital.name.contains(query) ||
          hospital.address.contains(query);
      if (!matchesQuery) return false;

      final hospRequests = _activeRequestsForHospital(hospital, activeRequests);
      if (_selectedFilter == 'الكل') return true;
      if (_selectedFilter == 'بنك دم 24 ساعة') return hospital.has24hBank;

      final targetBlood = _selectedFilter.replaceAll(' (حرجة)', '').trim();
      return hospRequests.any((r) => r.bloodType == targetBlood) ||
          hospital.urgentBloodTypes.contains(targetBlood);
    }).toList();

    final activeSelection = _selectedHospital != null &&
            filteredHospitals.any((h) => h.id == _selectedHospital!.id)
        ? filteredHospitals
            .firstWhere((h) => h.id == _selectedHospital!.id)
        : (filteredHospitals.isNotEmpty ? filteredHospitals.first : null);

    final selectedRequests = activeSelection == null
        ? const <BloodRequestModel>[]
        : _activeRequestsForHospital(activeSelection, activeRequests);
    final primarySelectedRequest =
        selectedRequests.isNotEmpty ? selectedRequests.first : null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_on_outlined,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 6),
            Text(
              AppConstants.appNameArabic,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'الإشعارات',
            onPressed: () => context.push('/notifications'),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none_rounded),
                if (unreadCount > 0)
                  PositionedDirectional(
                    end: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: status == ViewStatus.loading
          ? const LoadingView(message: 'جاري تحميل خريطة مستشفيات أسوان...')
          : status == ViewStatus.error
              ? ErrorView(
                  message: hospitalsProvider?.errorMessage ??
                      'تعذر تحميل بيانات المستشفيات',
                  onRetry: () => hospitalsProvider?.reload(),
                )
              : hospitals.isEmpty
                  ? const EmptyView(
                      icon: Icons.map_outlined,
                      title: 'لا توجد مستشفيات مسجلة حالياً',
                    )
                  : Stack(
                      children: [
                        // 1. Offline Interactive Vector Map Canvas
                        Transform.scale(
                          scale: _zoomScale,
                          child: Stack(
                            children: [
                              Container(
                                color: isDark
                                    ? const Color(0xFF181A1B)
                                    : const Color(0xFFF4F1EA),
                                child: CustomPaint(
                                  size: Size.infinite,
                                  painter: AswanMapPainter(
                                    isDark: isDark,
                                    showGrid: _showGridOverlay,
                                  ),
                                ),
                              ),
                              ...filteredHospitals.asMap().entries.map((entry) {
                                final index = entry.key;
                                final hospital = entry.value;
                                final isSelected =
                                    activeSelection?.id == hospital.id;
                                final hospRequests = _activeRequestsForHospital(
                                  hospital,
                                  activeRequests,
                                );
                                final badgeLabel = _markerBadgeLabel(
                                  hospital,
                                  hospRequests,
                                );
                                final alignment = _pinAlignments[
                                    index % _pinAlignments.length];

                                return Align(
                                  alignment: alignment,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(
                                        () => _selectedHospital = hospital,
                                      );
                                    },
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppColors.primary
                                                : AppColors.primaryDark,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Colors.black38,
                                                blurRadius: 6,
                                                offset: Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                          child: Directionality(
                                            textDirection: TextDirection.ltr,
                                            child: Text(
                                              badgeLabel,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Icon(
                                          Icons.location_on_rounded,
                                          color: isSelected
                                              ? AppColors.primary
                                              : AppColors.primaryDark,
                                          size: isSelected ? 38 : 30,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: (isDark
                                                    ? AppColors.darkSurface
                                                    : AppColors.surface)
                                                .withAlpha(230),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: isDark
                                                  ? AppColors.darkBorder
                                                  : AppColors.border,
                                            ),
                                          ),
                                          child: Text(
                                            hospital.name
                                                .split(' ')
                                                .take(3)
                                                .join(' '),
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: isDark
                                                  ? AppColors.darkTextPrimary
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),

                        // 2. Top Floating Search & Filter Bar
                        Positioned(
                          top: 12,
                          left: 12,
                          right: 12,
                          child: Column(
                            children: [
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkSurface
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(20),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.search_rounded,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextField(
                                        controller: _searchController,
                                        style: theme.textTheme.bodyMedium,
                                        decoration: const InputDecoration(
                                          hintText:
                                              'ابحث عن مستشفى أو بنك دم في أسوان...',
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                        ),
                                        onChanged: (_) => setState(() {}),
                                      ),
                                    ),
                                    if (_searchController.text.isNotEmpty)
                                      IconButton(
                                        icon: const Icon(
                                          Icons.clear_rounded,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {});
                                        },
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 38,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _filters.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 6),
                                  itemBuilder: (context, index) {
                                    final filter = _filters[index];
                                    final isSelected =
                                        _selectedFilter == filter;
                                    return FilterChip(
                                      selected: isSelected,
                                      label: Text(filter),
                                      labelStyle: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : (isDark
                                                ? AppColors.darkTextPrimary
                                                : AppColors.textPrimary),
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                        fontSize: 12,
                                        fontFamily: 'Cairo',
                                      ),
                                      selectedColor: AppColors.primary,
                                      backgroundColor: isDark
                                          ? AppColors.darkSurface
                                          : AppColors.surface,
                                      side: BorderSide(
                                        color: isSelected
                                            ? AppColors.primary
                                            : (isDark
                                                ? AppColors.darkBorder
                                                : AppColors.border),
                                      ),
                                      onSelected: (_) => setState(
                                        () => _selectedFilter = filter,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 3. Map Controls (Layers, Zoom +/-, My Location)
                        PositionedDirectional(
                          end: 12,
                          top: 132,
                          child: Column(
                            children: [
                              _MapControlButton(
                                icon: Icons.layers_outlined,
                                tooltip: 'إظهار/إخفاء الشبكة',
                                onTap: () => setState(
                                  () => _showGridOverlay = !_showGridOverlay,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _MapControlButton(
                                icon: Icons.add_rounded,
                                tooltip: 'تكبير',
                                onTap: _zoomIn,
                              ),
                              const SizedBox(height: 4),
                              _MapControlButton(
                                icon: Icons.remove_rounded,
                                tooltip: 'تصغير',
                                onTap: _zoomOut,
                              ),
                              const SizedBox(height: 8),
                              _MapControlButton(
                                icon: Icons.my_location_rounded,
                                tooltip: 'إعادة تمركز أسوان',
                                iconColor: AppColors.primary,
                                onTap: () => _resetCenter(hospitals),
                              ),
                            ],
                          ),
                        ),

                        // 4. Bottom Sheet Card Overlay
                        if (activeSelection != null)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: _HospitalBottomSheet(
                              hospital: activeSelection,
                              activeRequest: primarySelectedRequest,
                            ),
                          )
                        else
                          const Positioned(
                            left: 16,
                            right: 16,
                            bottom: 24,
                            child: Card(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: Text(
                                  'لا توجد مستشفيات مطابقة للبحث أو الفلتر المحدد',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? iconColor;

  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.darkSurface : AppColors.surface,
      elevation: 3,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: iconColor ??
                  (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

class _HospitalBottomSheet extends StatelessWidget {
  final HospitalModel hospital;
  final BloodRequestModel? activeRequest;

  const _HospitalBottomSheet({
    required this.hospital,
    required this.activeRequest,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final req = activeRequest;

    final badgeText = req != null
        ? 'بحاجة ماسة لفصيلة ${req.bloodType} (${req.unitsRequired} أكياس دم)'
        : 'مخزون البنك: ${hospital.stockStatus} (${hospital.stockPercent}%)';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(35),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.emergency_rounded,
                        color: AppColors.primary,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          badgeText,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'متاح الآن',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hospital.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            hospital.address,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textSecondary,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceContainer
                      : AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceContainer
                  : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.near_me_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  'يبعد ${hospital.distanceKm} كم',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(
                  Icons.schedule_rounded,
                  color: AppColors.success,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    hospital.workingHours,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  text: req != null ? 'تفاصيل طلب الدم' : 'تواصل مع المستشفى',
                  icon: req != null
                      ? Icons.volunteer_activism_rounded
                      : Icons.phone_rounded,
                  height: 44,
                  onPressed: () {
                    if (req != null) {
                      context.push('/request-details/${req.id}');
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'جاري الاتصال بـ ${hospital.name}: ${hospital.phone}',
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedAppButton(
                  text: 'الاتجاهات عبر الخريطة',
                  icon: Icons.directions_rounded,
                  height: 44,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'الاتجاهات إلى ${hospital.name} (${hospital.address})',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Stylized Offline Vector Map Painter for Aswan
class AswanMapPainter extends CustomPainter {
  final bool isDark;
  final bool showGrid;

  AswanMapPainter({required this.isDark, this.showGrid = true});

  @override
  void paint(Canvas canvas, Size size) {
    final paintBg = Paint()
      ..color = isDark ? const Color(0xFF181A1B) : const Color(0xFFF4F1EA)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paintBg);

    if (showGrid) {
      final gridPaint = Paint()
        ..color = (isDark ? Colors.white : Colors.black).withAlpha(14)
        ..strokeWidth = 1;
      const step = 48.0;
      for (double x = 0; x < size.width; x += step) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      }
      for (double y = 0; y < size.height; y += step) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
    }

    // River Nile Curve
    final nilePaint = Paint()
      ..color = isDark ? const Color(0xFF1E3A5F) : const Color(0xFFB3D1F2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 46
      ..strokeCap = StrokeCap.round;

    final nilePath = Path()
      ..moveTo(size.width * 0.5, -20)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.3,
        size.width * 0.4,
        size.height * 0.6,
      )
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.8,
        size.width * 0.38,
        size.height + 20,
      );

    canvas.drawPath(nilePath, nilePaint);

    // Sadat Road
    final roadPaint = Paint()
      ..color = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE5DFC5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final roadPath = Path()
      ..moveTo(size.width * 0.2, 0)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.5,
        size.width * 0.25,
        size.height,
      );

    canvas.drawPath(roadPath, roadPaint);
  }

  @override
  bool shouldRepaint(covariant AswanMapPainter oldDelegate) =>
      oldDelegate.isDark != isDark || oldDelegate.showGrid != showGrid;
}
