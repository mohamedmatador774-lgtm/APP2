import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/state/view_state.dart';
import '../../models/blood_request_model.dart';
import '../../models/hospital_model.dart';
import '../../providers/hospitals_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/requests_provider.dart';
import '../../services/external_actions_service.dart';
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
  static const LatLng _aswanCenter = LatLng(24.08647, 32.90747);
  static const LatLng _userDemoLocation = LatLng(24.08500, 32.89850);

  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  HospitalModel? _selectedHospital;
  String _selectedFilter = 'الكل';
  double _currentZoom = 13.0;
  bool _satelliteMode = false;
  bool _showInAppRoute = false;

  static const List<String> _filters = [
    'الكل',
    'بها استغاثات الآن',
    'مطلوب O-',
    'مطلوب A+',
    'مطلوب B-',
    'مطلوب AB+',
    'بنك دم 24 ساعة',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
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
      final firstType = activeForHospital.first.bloodType;
      if (activeForHospital.length > 1) {
        return 'مطلوب $firstType (+${activeForHospital.length - 1})';
      }
      return 'مطلوب $firstType';
    }
    if (hospital.stockPercent <= 30) {
      return 'مخزون حرج';
    }
    return hospital.has24hBank ? 'بنك دم متاح' : 'مستشفى متاح';
  }

  void _moveMapTo(LatLng target, double zoom) {
    setState(() => _currentZoom = zoom.clamp(8.0, 18.0));
    _mapController.move(target, _currentZoom);
  }

  void _zoomIn() {
    final center = _mapController.camera.center;
    _moveMapTo(center, _currentZoom + 1.0);
  }

  void _zoomOut() {
    final center = _mapController.camera.center;
    _moveMapTo(center, _currentZoom - 1.0);
  }

  void _resetCenter(List<HospitalModel> hospitals) {
    setState(() {
      _showInAppRoute = false;
      if (hospitals.isNotEmpty) {
        _selectedHospital = hospitals.first;
      }
    });
    _moveMapTo(
      hospitals.isNotEmpty
          ? LatLng(hospitals.first.latitude, hospitals.first.longitude)
          : _aswanCenter,
      13.2,
    );
  }

  String get _tileUrlTemplate => _satelliteMode
      ? 'https://mt1.google.com/vt/lyrs=y&hl=ar&x={x}&y={y}&z={z}'
      : 'https://mt1.google.com/vt/lyrs=m&hl=ar&x={x}&y={y}&z={z}';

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
      if (_selectedFilter == 'بها استغاثات الآن') {
        return hospRequests.isNotEmpty;
      }
      if (_selectedFilter == 'بنك دم 24 ساعة') return hospital.has24hBank;

      final targetBlood = _selectedFilter
          .replaceAll('مطلوب ', '')
          .replaceAll(' (حرجة)', '')
          .trim();
      return hospRequests.any((r) => r.bloodType == targetBlood);
    }).toList();

    final activeSelection = _selectedHospital != null &&
            filteredHospitals.any((h) => h.id == _selectedHospital!.id)
        ? filteredHospitals.firstWhere((h) => h.id == _selectedHospital!.id)
        : (filteredHospitals.isNotEmpty ? filteredHospitals.first : null);

    final selectedRequests = activeSelection == null
        ? const <BloodRequestModel>[]
        : _activeRequestsForHospital(activeSelection, activeRequests);
    final primarySelectedRequest =
        selectedRequests.isNotEmpty ? selectedRequests.first : null;

    final initialCenter = activeSelection != null
        ? LatLng(activeSelection.latitude, activeSelection.longitude)
        : _aswanCenter;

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
                        // 1. Live Interactive Google-Tile Map via FlutterMap
                        FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(
                            initialCenter: initialCenter,
                            initialZoom: _currentZoom,
                            minZoom: 7,
                            maxZoom: 18,
                            onPositionChanged: (camera, hasGesture) {
                              _currentZoom = camera.zoom;
                            },
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: _tileUrlTemplate,
                              userAgentPackageName: 'com.lifestream.lifestream',
                            ),
                            if (_showInAppRoute && activeSelection != null)
                              PolylineLayer(
                                polylines: [
                                  Polyline(
                                    points: [
                                      _userDemoLocation,
                                      LatLng(
                                        activeSelection.latitude,
                                        activeSelection.longitude,
                                      ),
                                    ],
                                    strokeWidth: 4.5,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ),
                            MarkerLayer(
                              markers: [
                                // User Reference Location in Aswan
                                Marker(
                                  point: _userDemoLocation,
                                  width: 34,
                                  height: 34,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade600,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2.5,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 6,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.my_location_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                                // Hospital Markers
                                ...filteredHospitals.map((hospital) {
                                  final isSelected =
                                      activeSelection?.id == hospital.id;
                                  final hospRequests =
                                      _activeRequestsForHospital(
                                    hospital,
                                    activeRequests,
                                  );
                                  final badgeLabel = _markerBadgeLabel(
                                    hospital,
                                    hospRequests,
                                  );
                                  final hasUrgentNeed = hospRequests.isNotEmpty;
                                  final badgeColor = hasUrgentNeed
                                      ? (isSelected
                                          ? AppColors.primary
                                          : AppColors.primaryDark)
                                      : (hospital.stockPercent <= 30
                                          ? AppColors.warning
                                          : AppColors.success);
                                  return Marker(
                                    point: LatLng(
                                      hospital.latitude,
                                      hospital.longitude,
                                    ),
                                    width: 172,
                                    height: 112,
                                    alignment: Alignment.center,
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedHospital = hospital;
                                        });
                                        _moveMapTo(
                                          LatLng(
                                            hospital.latitude,
                                            hospital.longitude,
                                          ),
                                          14.5,
                                        );
                                      },
                                      child: SizedBox(
                                        width: 172,
                                        height: 112,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          clipBehavior: Clip.none,
                                          children: [
                                            // Exact coordinate anchor dot locked on (lat, lng)
                                            Container(
                                              width: isSelected ? 10 : 8,
                                              height: isSelected ? 10 : 8,
                                              decoration: BoxDecoration(
                                                color: badgeColor,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 1.5,
                                                ),
                                                boxShadow: const [
                                                  BoxShadow(
                                                    color: Colors.black26,
                                                    blurRadius: 3,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            // Pin + badge positioned strictly above the exact coordinate point
                                            Positioned(
                                              bottom: 56,
                                              left: 0,
                                              right: 0,
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: badgeColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                      border: Border.all(
                                                        color: Colors.white,
                                                        width: 1.8,
                                                      ),
                                                      boxShadow: const [
                                                        BoxShadow(
                                                          color: Colors.black38,
                                                          blurRadius: 5,
                                                          offset: Offset(0, 2),
                                                        ),
                                                      ],
                                                    ),
                                                    child: Text(
                                                      badgeLabel,
                                                      maxLines: 1,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 10.5,
                                                      ),
                                                    ),
                                                  ),
                                                  Transform.translate(
                                                    offset: const Offset(0, 4),
                                                    child: Icon(
                                                      Icons.location_on_rounded,
                                                      color: badgeColor,
                                                      size:
                                                          isSelected ? 34 : 28,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            // Hospital label positioned strictly below the anchor dot
                                            Positioned(
                                              top: 61,
                                              left: 4,
                                              right: 4,
                                              child: Center(
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 6,
                                                    vertical: 1.5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: (isDark
                                                            ? AppColors
                                                                .darkSurface
                                                            : AppColors.surface)
                                                        .withAlpha(240),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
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
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 9.5,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: isDark
                                                          ? AppColors
                                                              .darkTextPrimary
                                                          : AppColors
                                                              .textPrimary,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ],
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
                                icon: _satelliteMode
                                    ? Icons.map_outlined
                                    : Icons.layers_outlined,
                                tooltip: _satelliteMode
                                    ? 'خريطة الشوارع'
                                    : 'خريطة القمر الصناعي',
                                iconColor:
                                    _satelliteMode ? AppColors.primary : null,
                                onTap: () => setState(
                                  () => _satelliteMode = !_satelliteMode,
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
                              hospitalRequests: selectedRequests,
                              onShowDirections: () {
                                setState(() => _showInAppRoute = true);
                                ExternalActionsService.openDirections(
                                  context,
                                  latitude: activeSelection.latitude,
                                  longitude: activeSelection.longitude,
                                  label: activeSelection.name,
                                );
                              },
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
  final List<BloodRequestModel> hospitalRequests;
  final VoidCallback onShowDirections;

  const _HospitalBottomSheet({
    required this.hospital,
    required this.activeRequest,
    required this.hospitalRequests,
    required this.onShowDirections,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final req = activeRequest;

    final badgeText = req != null
        ? (hospitalRequests.length > 1
            ? '${hospitalRequests.length} استغاثات نشطة (أهمها ${req.bloodType})'
            : 'بحاجة ماسة لفصيلة ${req.bloodType} (${req.unitsRequired} أكياس دم)')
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
              if (req != null)
                TextButton(
                  onPressed: () => context.push('/request-details/${req.id}'),
                  child: const Text('تفاصيل الطلب'),
                )
              else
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
          if (hospitalRequests.length > 1) ...[
            SizedBox(
              height: 30,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: hospitalRequests.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, idx) {
                  final r = hospitalRequests[idx];
                  return InkWell(
                    onTap: () => context.push('/request-details/${r.id}'),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer
                            .withAlpha(150),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: theme.colorScheme.primary.withAlpha(90),
                        ),
                      ),
                      child: Text(
                        'مطلوب ${r.bloodType} (${r.unitsRequired} كيس)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
          ],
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
                  text: 'تواصل مع المستشفى',
                  icon: Icons.phone_rounded,
                  height: 44,
                  onPressed: () {
                    ExternalActionsService.dialPhone(context, hospital.phone);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedAppButton(
                  text: 'الاتجاهات عبر الخريطة',
                  icon: Icons.directions_rounded,
                  height: 44,
                  onPressed: onShowDirections,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
