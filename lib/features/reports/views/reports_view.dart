import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../dashboard/widgets/kpi_card.dart';
import '../view_models/reports_cubit.dart';
import '../widgets/report_bar_row.dart';

class ReportsView extends StatelessWidget {
  const ReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ReportsCubit>();
    const ranges = ['Today', 'Last 7 Days', 'This Month', 'All Time'];

    return Scaffold(
      appBar: AppBar(title: const CustomText.title('Sales Reports')),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 4,
              ),
              scrollDirection: Axis.horizontal,
              itemCount: ranges.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, index) {
                final r = ranges[index];
                final selected = cubit.range == r;
                return ChoiceChip(
                  label: Text(r),
                  selected: selected,
                  selectedColor: AppColors.primaryLight,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                    color: selected
                        ? AppColors.primaryDark
                        : AppColors.textSecondary,
                  ),
                  onSelected: (_) => cubit.setRange(r),
                );
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<ReportsCubit, ReportsState>(
              builder: (context, state) {
                return switch (state) {
                  ReportsInitial() || ReportsLoading() =>
                    const LoadingShimmerList(itemCount: 4, itemHeight: 115),
                  ReportsError(:final message) => RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: ErrorStateView(
                        message: message,
                        onRetry: () => cubit.load(),
                      ),
                    ),
                  ReportsLoaded(:final summary) => RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => cubit.load(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisSpacing: AppSpacing.md,
                            childAspectRatio: 1.32,
                            children: [
                              KpiCard(
                                label: 'Total Sales',
                                value: Formatters.currency(summary.totalSales),
                                icon: Icons.trending_up_rounded,
                                iconColor: AppColors.primary,
                                iconBgColor: AppColors.primaryLight,
                              ),
                              KpiCard(
                                label: 'Collected',
                                value:
                                    Formatters.currency(summary.totalCollected),
                                icon: Icons.payments_outlined,
                                iconColor: AppColors.success,
                                iconBgColor: AppColors.successLight,
                              ),
                              KpiCard(
                                label: 'Pending Dues',
                                value: Formatters.currency(
                                  summary.totalPendingDues,
                                ),
                                icon: Icons.account_balance_wallet_outlined,
                                iconColor: AppColors.warning,
                                iconBgColor: AppColors.warningLight,
                              ),
                              KpiCard(
                                label: 'Orders / Cancelled',
                                value:
                                    '${summary.totalOrders} / ${summary.cancelledOrders}',
                                icon: Icons.receipt_long_outlined,
                                iconColor: AppColors.info,
                                iconBgColor: AppColors.infoLight,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText.title(
                                  'Top Selling Products',
                                  fontSize: 16,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                if (summary.topProducts.isEmpty)
                                  const CustomText.subtitle(
                                    'No sales in this period.',
                                  )
                                else
                                  ...summary.topProducts.map(
                                    (m) => ReportBarRow(
                                      metric: m,
                                      maxAmount:
                                          summary.topProducts.first.amount,
                                      barColor: AppColors.primary,
                                      countSuffix: 'unit(s) sold',
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText.title(
                                  'Sales by Category',
                                  fontSize: 16,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                if (summary.salesByCategory.isEmpty)
                                  const CustomText.subtitle(
                                    'No category data in this period.',
                                  )
                                else
                                  ...summary.salesByCategory.map(
                                    (m) => ReportBarRow(
                                      metric: m,
                                      maxAmount:
                                          summary.salesByCategory.first.amount,
                                      barColor: AppColors.info,
                                      countSuffix: 'unit(s)',
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText.title(
                                  'Collections by Method',
                                  fontSize: 16,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                if (summary.paymentsByMethod.isEmpty)
                                  const CustomText.subtitle(
                                    'No payments collected in this period.',
                                  )
                                else
                                  ...summary.paymentsByMethod.map(
                                    (m) => ReportBarRow(
                                      metric: m,
                                      maxAmount:
                                          summary.paymentsByMethod.first.amount,
                                      barColor: AppColors.success,
                                      countSuffix: 'payment(s)',
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}
