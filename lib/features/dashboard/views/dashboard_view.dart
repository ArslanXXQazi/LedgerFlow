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
            DashboardLoaded(:final summary) => RefreshIndicator(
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
                    // 2x2 KPI Grid
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: AppSpacing.md,
                      mainAxisSpacing: AppSpacing.md,
                      childAspectRatio: 1.32,
                      children: isOwner
                          ? [
                              KpiCard(
                                label: "Today's Sales",
                                value: Formatters.currency(summary.todaySales),
                                icon: Icons.today_rounded,
                                iconColor: AppColors.primary,
                                iconBgColor: AppColors.primaryLight,
                                onTap: () => onSwitchTab(1),
                              ),
                              KpiCard(
                                label: 'This Month Sales',
                                value: Formatters.currency(summary.monthSales),
                                icon: Icons.trending_up_rounded,
                                iconColor: AppColors.success,
                                iconBgColor: AppColors.successLight,
                                onTap: () =>
                                    Navigator.of(context).pushNamed(
                                  AppRoutes.reports,
                                ),
                              ),
                              KpiCard(
                                label: 'Total Pending Dues',
                                value: Formatters.currency(
                                  summary.totalPendingDues,
                                ),
                                icon: Icons.account_balance_wallet_outlined,
                                iconColor: AppColors.warning,
                                iconBgColor: AppColors.warningLight,
                                onTap: () => onSwitchTab(3),
                              ),
                              KpiCard(
                                label: 'Pending Orders',
                                value: '${summary.pendingOrdersCount}',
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
                                icon: Icons.receipt_long_rounded,
                                iconColor: AppColors.primary,
                                iconBgColor: AppColors.primaryLight,
                                onTap: () => onSwitchTab(1),
                              ),
                              KpiCard(
                                label: 'Pending Deliveries',
                                value: '${summary.pendingDeliveriesCount}',
                                icon: Icons.local_shipping_outlined,
                                iconColor: AppColors.info,
                                iconBgColor: AppColors.infoLight,
                                onTap: () => onSwitchTab(1),
                              ),
                              KpiCard(
                                label: 'Active Orders',
                                value: '${summary.activeOrdersCount}',
                                icon: Icons.pending_actions_rounded,
                                iconColor: AppColors.purple,
                                iconBgColor: AppColors.purpleLight,
                                onTap: () => onSwitchTab(1),
                              ),
                              KpiCard(
                                label: 'Low Stock Items',
                                value: '${summary.lowStockCount}',
                                icon: Icons.warning_amber_rounded,
                                iconColor: AppColors.warning,
                                iconBgColor: AppColors.warningLight,
                                onTap: () => onSwitchTab(2),
                              ),
                            ],
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Quick Actions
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
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.createOrder),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          if (isOwner) ...[
                            QuickActionChip(
                              label: 'Add Product',
                              icon: Icons.add_box_outlined,
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.productForm),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                          ],
                          QuickActionChip(
                            label: 'Add Customer',
                            icon: Icons.person_add_alt_1_outlined,
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.customerForm),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          if (isOwner)
                            QuickActionChip(
                              label: 'Record Payment',
                              icon: Icons.payments_outlined,
                              onTap: () => _openQuickPayment(
                                context,
                                summary.recentOrders,
                              ),
                            )
                          else
                            QuickActionChip(
                              label: 'View Stock',
                              icon: Icons.inventory_2_outlined,
                              onTap: () => onSwitchTab(2),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Owner: Low Stock Alerts | Staff: Pending Deliveries
                    if (isOwner) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText.title(
                            'Low Stock Alerts (${summary.lowStockCount})',
                            fontSize: 15.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textBody,
                          ),
                          CustomButton.text(
                            text: 'See All',
                            padding: EdgeInsets.zero,
                            height: 30,
                            onPressed: () => onSwitchTab(2),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (summary.lowStockProducts.isEmpty)
                        const AppCard(
                          child: CustomText.subtitle(
                            'All active products are well stocked.',
                          ),
                        )
                      else
                        SizedBox(
                          height: 118,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: summary.lowStockProducts.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: AppSpacing.md),
                            itemBuilder: (_, index) {
                              final product = summary.lowStockProducts[index];
                              return SizedBox(
                                width: 205,
                                child: AppCard(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  onTap: () => Navigator.of(context).pushNamed(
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
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: Color(product.colorHex)
                                                  .withValues(alpha: 0.14),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Icon(
                                              productIconFor(product.iconName),
                                              size: 18,
                                              color: Color(product.colorHex),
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
                                            overflow: TextOverflow.ellipsis,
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
                      const SizedBox(height: AppSpacing.xl),
                    ] else ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText.title(
                            'Pending Deliveries (${summary.pendingDeliveriesCount})',
                            fontSize: 15.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textBody,
                          ),
                          CustomButton.text(
                            text: 'See All',
                            padding: EdgeInsets.zero,
                            height: 30,
                            onPressed: () => onSwitchTab(1),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (summary.pendingDeliveryOrders.isEmpty)
                        const AppCard(
                          child: CustomText.subtitle(
                            'No confirmed orders waiting for delivery.',
                          ),
                        )
                      else
                        ...summary.pendingDeliveryOrders.map(
                          (order) => _DashboardOrderTile(order: order),
                        ),
                      const SizedBox(height: AppSpacing.xl),
                    ],

                    // Recent Orders
                    Row(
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
                    const SizedBox(height: AppSpacing.sm),
                    if (summary.recentOrders.isEmpty)
                      const AppCard(
                        child: CustomText.subtitle('No orders placed yet.'),
                      )
                    else
                      ...summary.recentOrders.map(
                        (order) => _DashboardOrderTile(order: order),
                      ),
                  ],
                ),
              ),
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
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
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
