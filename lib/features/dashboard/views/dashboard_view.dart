import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../auth/view_models/auth_cubit.dart';
import '../../orders/models/order_model.dart';
import '../../payments/widgets/add_payment_sheet.dart';
import '../../products/widgets/product_icon_helper.dart';
import '../view_models/dashboard_cubit.dart';
import '../widgets/kpi_card.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.onSwitchTab,
  });

  final void Function(int index) onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().currentUser;
    final isOwner = user?.isOwner ?? false;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: AppSpacing.lg,
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText.heading(
                    'Hi, ${user?.fullName.split(' ').first ?? 'User'}',
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  const CustomText.caption('Welcome back to LedgerFlow'),
                ],
              ),
            ),
            if (user != null) StatusBadge.role(user.role.value),
          ],
        ),
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          final cubit = context.read<DashboardCubit>();

          return switch (state) {
            DashboardInitial() || DashboardLoading() =>
              const LoadingShimmerList(itemCount: 4, itemHeight: 110),
            DashboardError(:final message) => RefreshIndicator(
                onRefresh: () => cubit.load(),
                child: ErrorStateView(
                  message: message,
                  onRetry: () => cubit.load(),
                ),
              ),
            DashboardLoaded(:final summary) => () {
                final recentOrders = summary.recentOrders.take(5).toList();
                final kpiCards = isOwner
                    ? [
                        KpiCard(
                          label: "Today's Sales",
                          value: Formatters.currency(summary.todaySales),
                          numericValue: summary.todaySales,
                          valueBuilder: Formatters.currency,
                          bubblePhase: 0.0,
                          icon: Icons.today_rounded,
                          iconColor: AppColors.primary,
                          iconBgColor: AppColors.primaryLight,
                          onTap: () => onSwitchTab(1),
                        ),
                        KpiCard(
                          label: 'This Month Sales',
                          value: Formatters.currency(summary.monthSales),
                          numericValue: summary.monthSales,
                          valueBuilder: Formatters.currency,
                          bubblePhase: 1.5,
                          icon: Icons.trending_up_rounded,
                          iconColor: AppColors.success,
                          iconBgColor: AppColors.successLight,
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.reports,
                          ),
                        ),
                        KpiCard(
                          label: 'Total Pending Dues',
                          value: Formatters.currency(summary.totalPendingDues),
                          numericValue: summary.totalPendingDues,
                          valueBuilder: Formatters.currency,
                          bubblePhase: 3.1,
                          icon: Icons.account_balance_wallet_outlined,
                          iconColor: AppColors.warning,
                          iconBgColor: AppColors.warningLight,
                          onTap: () => onSwitchTab(3),
                        ),
                        KpiCard(
                          label: 'Pending Orders',
                          value: '${summary.pendingOrdersCount}',
                          numericValue: summary.pendingOrdersCount.toDouble(),
                          valueBuilder: (v) => '${v.round()}',
                          bubblePhase: 4.5,
                          icon: Icons.hourglass_bottom_rounded,
                          iconColor: AppColors.info,
                          iconBgColor: AppColors.infoLight,
                          onTap: () => onSwitchTab(1),
                        ),
                      ]
                    : [
                        KpiCard(
                          label: 'My Orders Today',
                          value: '${summary.myOrdersTodayCount}',
                          numericValue: summary.myOrdersTodayCount.toDouble(),
                          valueBuilder: (v) => '${v.round()}',
                          bubblePhase: 0.0,
                          icon: Icons.receipt_long_rounded,
                          iconColor: AppColors.primary,
                          iconBgColor: AppColors.primaryLight,
                          onTap: () => onSwitchTab(1),
                        ),
                        KpiCard(
                          label: 'Pending Deliveries',
                          value: '${summary.pendingDeliveriesCount}',
                          numericValue:
                              summary.pendingDeliveriesCount.toDouble(),
                          valueBuilder: (v) => '${v.round()}',
                          bubblePhase: 1.5,
                          icon: Icons.local_shipping_outlined,
                          iconColor: AppColors.info,
                          iconBgColor: AppColors.infoLight,
                          onTap: () => onSwitchTab(1),
                        ),
                        KpiCard(
                          label: 'Active Orders',
                          value: '${summary.activeOrdersCount}',
                          numericValue: summary.activeOrdersCount.toDouble(),
                          valueBuilder: (v) => '${v.round()}',
                          bubblePhase: 3.1,
                          icon: Icons.pending_actions_rounded,
                          iconColor: AppColors.purple,
                          iconBgColor: AppColors.purpleLight,
                          onTap: () => onSwitchTab(1),
                        ),
                        KpiCard(
                          label: 'Low Stock Items',
                          value: '${summary.lowStockCount}',
                          numericValue: summary.lowStockCount.toDouble(),
                          valueBuilder: (v) => '${v.round()}',
                          bubblePhase: 4.5,
                          icon: Icons.warning_amber_rounded,
                          iconColor: AppColors.warning,
                          iconBgColor: AppColors.warningLight,
                          onTap: () => onSwitchTab(2),
                        ),
                      ];

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => cubit.load(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.xxl,
                    ),
                    children: [
                      // 2x2 Animated KPI Grid
                      GridView.builder(
                        itemCount: kpiCards.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSpacing.md,
                          mainAxisSpacing: AppSpacing.md,
                          childAspectRatio: 1.28,
                        ),
                        itemBuilder: (_, index) {
                          return FadeSlideEntrance(
                            delay: Duration(milliseconds: 55 * index),
                            offsetY: 16,
                            child: kpiCards[index],
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Quick Actions
                      FadeSlideEntrance(
                        delay: const Duration(milliseconds: 210),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CustomText.title(
                              'Quick Actions',
                              fontSize: 15.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textBody,
                            ),
                            const SizedBox(height: AppSpacing.sm + 2),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  QuickActionChip(
                                    label: 'New Order',
                                    icon: Icons.add_shopping_cart_rounded,
                                    accentColor: AppColors.primary,
                                    onTap: () => Navigator.of(context)
                                        .pushNamed(AppRoutes.createOrder),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  if (isOwner) ...[
                                    QuickActionChip(
                                      label: 'Add Product',
                                      icon: Icons.add_box_outlined,
                                      accentColor: AppColors.purple,
                                      onTap: () => Navigator.of(context)
                                          .pushNamed(AppRoutes.productForm),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                  ],
                                  QuickActionChip(
                                    label: 'Add Customer',
                                    icon: Icons.person_add_alt_1_outlined,
                                    accentColor: AppColors.info,
                                    onTap: () => Navigator.of(context)
                                        .pushNamed(AppRoutes.customerForm),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  if (isOwner)
                                    QuickActionChip(
                                      label: 'Record Payment',
                                      icon: Icons.payments_outlined,
                                      accentColor: AppColors.success,
                                      onTap: () => _openQuickPayment(
                                        context,
                                        summary.recentOrders,
                                      ),
                                    )
                                  else
                                    QuickActionChip(
                                      label: 'View Stock',
                                      icon: Icons.inventory_2_outlined,
                                      accentColor: AppColors.warning,
                                      onTap: () => onSwitchTab(2),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Owner: Show Low Stock Alerts ONLY when low-stock items exist
                      if (isOwner && summary.lowStockProducts.isNotEmpty) ...[
                        FadeSlideEntrance(
                          delay: const Duration(milliseconds: 270),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: AppColors.warningLight,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Icon(
                                          Icons.warning_amber_rounded,
                                          size: 16,
                                          color: AppColors.warning,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      CustomText.title(
                                        'Low Stock Alerts (${summary.lowStockCount})',
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textBody,
                                      ),
                                    ],
                                  ),
                                  CustomButton.text(
                                    text: 'View All',
                                    padding: EdgeInsets.zero,
                                    height: 30,
                                    onPressed: () => onSwitchTab(2),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              SizedBox(
                                height: 122,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: summary.lowStockProducts.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: AppSpacing.md),
                                  itemBuilder: (_, index) {
                                    final product =
                                        summary.lowStockProducts[index];
                                    return SizedBox(
                                      width: 210,
                                      child: AppCard(
                                        padding:
                                            const EdgeInsets.all(AppSpacing.md),
                                        borderColor: AppColors.warning
                                            .withValues(alpha: 0.25),
                                        onTap: () =>
                                            Navigator.of(context).pushNamed(
                                          AppRoutes.productDetail,
                                          arguments: product.id,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets.all(7),
                                                  decoration: BoxDecoration(
                                                    color: Color(
                                                      product.colorHex,
                                                    ).withValues(alpha: 0.14),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      10,
                                                    ),
                                                  ),
                                                  child: Icon(
                                                    productIconFor(
                                                      product.iconName,
                                                    ),
                                                    size: 18,
                                                    color: Color(
                                                      product.colorHex,
                                                    ),
                                                  ),
                                                ),
                                                const Spacer(),
                                                StatusBadge.stock(
                                                  stockQty: product.stockQty,
                                                  lowStockThreshold:
                                                      product.lowStockThreshold,
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                CustomText(
                                                  product.name,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColors.textPrimary,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                CustomText.caption(
                                                  '${product.stockQty} left (min ${product.lowStockThreshold})',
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
                        ),
                        const SizedBox(height: AppSpacing.xl),
                      ],

                      // Staff: Pending Deliveries
                      if (!isOwner &&
                          summary.pendingDeliveryOrders.isNotEmpty) ...[
                        FadeSlideEntrance(
                          delay: const Duration(milliseconds: 270),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  CustomText.title(
                                    'Pending Deliveries (${summary.pendingDeliveriesCount})',
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textBody,
                                  ),
                                  CustomButton.text(
                                    text: 'View All',
                                    padding: EdgeInsets.zero,
                                    height: 30,
                                    onPressed: () => onSwitchTab(1),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              ...summary.pendingDeliveryOrders.map(
                                (order) => _DashboardOrderTile(order: order),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                      ],

                      // Recent Orders (max 5 shown; View All shows all orders)
                      FadeSlideEntrance(
                        delay: const Duration(milliseconds: 300),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const CustomText.title(
                              'Recent Orders',
                              fontSize: 15.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textBody,
                            ),
                            CustomButton.text(
                              text: 'View All',
                              padding: EdgeInsets.zero,
                              height: 30,
                              onPressed: () => onSwitchTab(1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (recentOrders.isEmpty)
                        FadeSlideEntrance(
                          delay: const Duration(milliseconds: 340),
                          child: AppCard(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceMuted,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.receipt_long_outlined,
                                    color: AppColors.textSecondary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                const Expanded(
                                  child: CustomText.subtitle(
                                    'No orders placed yet. Tap "New Order" to create your first invoice.',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...recentOrders.asMap().entries.map(
                              (entry) => FadeSlideEntrance(
                                delay: Duration(
                                  milliseconds: 330 + (entry.key * 45),
                                ),
                                child: _DashboardOrderTile(order: entry.value),
                              ),
                            ),
                    ],
                  ),
                );
              }(),
          };
        },
      ),
    );
  }

  Future<void> _openQuickPayment(
    BuildContext context,
    List<OrderModel> orders,
  ) async {
    final payable = orders
        .where(
          (o) => o.status != OrderStatus.cancelled && o.dueAmount > 0,
        )
        .toList();
    if (payable.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No orders currently have pending dues.')),
      );
      return;
    }
    final chosen = payable.first;
    final paid = await showAddPaymentSheet(context, order: chosen);
    if (paid && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment recorded for ${chosen.orderNo}.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}

class _DashboardOrderTile extends StatelessWidget {
  const _DashboardOrderTile({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => Navigator.of(context).pushNamed(
        AppRoutes.orderDetail,
        arguments: order.id,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryLight,
                  AppColors.primaryLight.withValues(alpha: 0.6),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  order.orderNo,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                const SizedBox(height: 2),
                CustomText.caption(
                  '${order.customerName} • ${Formatters.shortDate(order.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CustomText(
                Formatters.currency(order.totalAmount),
                isHeading: true,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: 4),
              StatusBadge.orderStatus(order.status.value),
            ],
          ),
        ],
      ),
    );
  }
}
