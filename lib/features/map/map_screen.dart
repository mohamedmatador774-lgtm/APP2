import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/hospital_model.dart';
import '../../services/mock_data_service.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/outlined_app_button.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  HospitalModel? _selectedHospital;
  String _selectedFilter = 'الكل';
  final TextEditingController _searchController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final mockService = Provider.of<MockDataService>(context, listen: false);
    if (_selectedHospital == null && mockService.hospitals.isNotEmpty) {
      _selectedHospital = mockService.hospitals.first;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mockService = Provider.of<MockDataService>(context);
    final hospitals = mockService.hospitals;

    // Filter hospitals
    final filteredHospitals = hospitals.where((h) {
      final query = _searchController.text.trim();
      final matchesQuery = query.isEmpty || h.name.contains(query) || h.address.contains(query);

      if (_selectedFilter == 'الكل') return matchesQuery;
      if (_selectedFilter == 'O- (حرجة)') return matchesQuery && h.urgentBloodTypes.contains('O-');
      if (_selectedFilter == 'B-') return matchesQuery && h.urgentBloodTypes.contains('B-');
      if (_selectedFilter == 'A+') return matchesQuery && h.urgentBloodTypes.contains('A+');
      return matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('خريطة المستشفيات والتبرع بأسوان'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'إعادة ضبط الخريطة',
            onPressed: () {
              setState(() {
                if (hospitals.isNotEmpty) {
                  _selectedHospital = hospitals.first;
                }
              });
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // 1. Stylized Vector Aswan Map Canvas (100% Offline Reliable)
          Container(
            color: isDark ? const Color(0xFF181A1B) : const Color(0xFFF4F1EA),
            child: CustomPaint(
              size: Size.infinite,
              painter: AswanMapPainter(isDark: isDark),
            ),
          ),

          // 2. Hospital Interactive Pins Placed on Canvas
          ...filteredHospitals.asMap().entries.map((entry) {
            final index = entry.key;
            final hosp = entry.value;
            final isSelected = _selectedHospital?.id == hosp.id;

            // Generate visual positions across the canvas based on index
            final alignments = [
              const Alignment(-0.2, -0.3), // University
              const Alignment(0.4, 0.1),  // Friendship
              const Alignment(-0.5, 0.2), // Health Insurance
              const Alignment(0.3, -0.6), // Kom Ombo
              const Alignment(-0.3, -0.8),// Edfu
            ];
            final alignment = alignments[index % alignments.length];

            return Align(
              alignment: alignment,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedHospital = hosp;
                  });
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.primaryDark,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black38,
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        hosp.urgentBloodTypes.isNotEmpty ? hosp.urgentBloodTypes.first : 'O-',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Icon(
                      Icons.location_on_rounded,
                      color: isSelected ? AppColors.primary : Colors.red.shade800,
                      size: isSelected ? 38 : 30,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: (isDark ? AppColors.darkSurface : AppColors.surface).withAlpha(230),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        hosp.name.split(' ').take(2).join(' '),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          // 3. Top Floating Search & Filter Bar
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Column(
              children: [
                // Search Input
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.surface,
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
                      const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          style: theme.textTheme.bodyMedium,
                          decoration: const InputDecoration(
                            hintText: 'ابحث عن مستشفى أو بنك دم في أسوان...',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Filter Chips Horizontal Bar
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['الكل', 'O- (حرجة)', 'B-', 'A+'].map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: FilterChip(
                          selected: isSelected,
                          label: Text(filter),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            fontSize: 12,
                            fontFamily: 'Cairo',
                          ),
                          selectedColor: AppColors.primary,
                          backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
                          side: BorderSide(
                            color: isSelected ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.border),
                          ),
                          onSelected: (val) {
                            setState(() {
                              _selectedFilter = filter;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // 4. Bottom Sheet Card Overlay over map
          if (_selectedHospital != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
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
                    // Drag Handle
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

                    // Header Row: Emergency badge + Status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.emergency_rounded, color: AppColors.primary, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                'بحاجة ماسة لفصيلة ${_selectedHospital!.urgentBloodTypes.first} (${_selectedHospital!.requiredUnits} أكياس دم)',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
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

                    // Hospital Name & Address
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedHospital!.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      _selectedHospital!.address,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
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
                            color: isDark ? AppColors.darkSurfaceContainer : AppColors.surfaceVariant,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.verified_rounded, color: AppColors.primary, size: 20),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Distance & Logistics Pill Tag
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurfaceContainer : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.near_me_rounded, color: AppColors.primary, size: 16),
                          const SizedBox(width: 6),
                          Text('يبعد ${_selectedHospital!.distanceKm} كم', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 12),
                          const Icon(Icons.schedule_rounded, color: AppColors.success, size: 16),
                          const SizedBox(width: 6),
                          Text(_selectedHospital!.workingHours, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Action Buttons (Overflow protected with Flexible & FittedBox)
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            text: 'تواصل مع المستشفى',
                            icon: Icons.phone_rounded,
                            height: 44,
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('جاري الاتصال بـ ${_selectedHospital!.name}: ${_selectedHospital!.phone}'),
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
                                  content: Text('الاتجاهات إلى ${_selectedHospital!.name} (طريق السادات)'),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Stylized Offline Vector Map Painter for Aswan
class AswanMapPainter extends CustomPainter {
  final bool isDark;

  AswanMapPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paintBg = Paint()
      ..color = isDark ? const Color(0xFF181A1B) : const Color(0xFFF4F1EA)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paintBg);

    // Draw River Nile Curve
    final nilePaint = Paint()
      ..color = isDark ? const Color(0xFF1E3A5F) : const Color(0xFFB3D1F2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 46
      ..strokeCap = StrokeCap.round;

    final nilePath = Path()
      ..moveTo(size.width * 0.5, -20)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.3, size.width * 0.4, size.height * 0.6)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.8, size.width * 0.38, size.height + 20);

    canvas.drawPath(nilePath, nilePaint);

    // Draw Sadat Road
    final roadPaint = Paint()
      ..color = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE5DFC5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final roadPath = Path()
      ..moveTo(size.width * 0.2, 0)
      ..quadraticBezierTo(size.width * 0.3, size.height * 0.5, size.width * 0.25, size.height);

    canvas.drawPath(roadPath, roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
