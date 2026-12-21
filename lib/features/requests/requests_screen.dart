import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../core/state/view_state.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/hospital_request_card.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/primary_button.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String _selectedFilter = 'الكل';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final requestsProvider = context.watch<RequestsProvider?>();
    final activeRequests = requestsProvider?.activeRequests ?? const [];
    final status = requestsProvider?.status ?? ViewStatus.data;

    final filteredRequests = activeRequests.where((req) {
      if (_selectedFilter == 'الكل') return true;
      if (_selectedFilter == 'حرجة جداً') return req.urgency == 'critical';
      if (_selectedFilter == 'عاجلة') return req.urgency == 'urgent';
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('طلبات الاستغاثة والتبرع'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_alert_rounded, color: AppColors.primary),
            tooltip: 'إنشاء طلب عاجل',
            onPressed: () => context.push('/create-request'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await requestsProvider?.reload();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Banner Card with Create Request CTA
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withAlpha(80),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(8),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.emergency_rounded,
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'تحتاج إلى دم عاجل لمريض في أسوان؟',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'يمكنك إرسال نداء استغاثة فوراً لجميع المتبرعين المسجلين بنفس الفصيلة والمنطقة.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              PrimaryButton(
                text: 'إنشاء طلب دم عاجل الآن',
                icon: Icons.add_circle_outline_rounded,
                onPressed: () => context.push('/create-request'),
              ),

              const SizedBox(height: 20),

              // Section Title & Filter Chips
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'جميع الاستغاثات النشطة بأسوان',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${filteredRequests.length} طلبات',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['الكل', 'حرجة جداً', 'عاجلة'].map((filterKey) {
                    final isSelected = _selectedFilter == filterKey;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: FilterChip(
                        selected: isSelected,
                        label: Text(filterKey),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : (isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.textPrimary),
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: 12,
                          fontFamily: 'Cairo',
                        ),
                        selectedColor: AppColors.primary,
                        backgroundColor:
                            isDark ? AppColors.darkSurface : AppColors.surface,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.border),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        onSelected: (_) {
                          setState(() => _selectedFilter = filterKey);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 14),

              if (status == ViewStatus.loading)
                const LoadingView(message: 'جاري تحميل طلبات الاستغاثة...')
              else if (status == ViewStatus.error)
                ErrorView(
                  message: requestsProvider?.errorMessage ??
                      'تعذر تحميل طلبات الاستغاثة',
                  onRetry: () => requestsProvider?.reload(),
                )
              else if (filteredRequests.isEmpty)
                EmptyView(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'لا توجد طلبات استغاثة في هذه الفئة حالياً',
                  actionLabel: _selectedFilter == 'الكل' ? null : 'عرض الكل',
                  onAction: _selectedFilter == 'الكل'
                      ? null
                      : () => setState(() => _selectedFilter = 'الكل'),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredRequests.length,
                  itemBuilder: (context, index) {
                    final req = filteredRequests[index];
                    return HospitalRequestCard(
                      request: req,
                      onDonatePressed: () =>
                          context.push('/request-details/${req.id}'),
                      onTap: () => context.push('/request-details/${req.id}'),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
