import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../view_models/orders_cubit.dart';
import '../widgets/order_card.dart';

class OrdersListView extends StatefulWidget {
  const OrdersListView({super.key});

  @override
  State<OrdersListView> createState() => _OrdersListViewState();
}

class _OrdersListViewState extends State<OrdersListView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<OrdersCubit>();
    const statuses = ['All', 'Pending', 'Confirmed', 'Delivered', 'Cancelled'];
    const ranges = ['All Time', 'Today', 'Last 7 Days', 'This Month'];

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: AppSpacing.lg,
        title: const CustomText.title('Orders'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_orders',
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.createOrder),
        icon: const Icon(Icons.add_shopping_cart_rounded),
        label: const Text('New Order'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: CustomTextFormField(
              controller: _searchController,
              hintText: 'Search order no or customer...',
              prefixIcon: const Icon(Icons.search_rounded),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 12,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        cubit.setSearch('');
                        setState(() {});
                      },
                    )
                  : null,
              onChanged: (v) {
                setState(() {});
                cubit.setSearch(v);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              scrollDirection: Axis.horizontal,
              itemCount: statuses.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, index) {
                final s = statuses[index];
                final selected = cubit.status == s;
                return ChoiceChip(
                  label: Text(s),
                  selected: selected,
                  selectedColor: AppColors.primaryLight,
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: selected
                        ? AppColors.primaryDark
                        : AppColors.textSecondary,
                  ),
                  onSelected: (_) => cubit.setStatus(s),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          SizedBox(
            height: 34,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              scrollDirection: Axis.horizontal,
              itemCount: ranges.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, index) {
                final r = ranges[index];
                final selected = cubit.dateRange == r;
                return FilterChip(
                  label: Text(r),
                  selected: selected,
                  selectedColor: AppColors.infoLight,
                  checkmarkColor: AppColors.info,
                  labelStyle: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: selected ? AppColors.info : AppColors.textSecondary,
                  ),
                  onSelected: (_) => cubit.setDateRange(r),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            child: BlocBuilder<OrdersCubit, OrdersState>(
              builder: (context, state) {
                return switch (state) {
                  OrdersInitial() || OrdersLoading() =>
                    const LoadingShimmerList(itemCount: 5, itemHeight: 115),
                  OrdersError(:final message) => RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: ErrorStateView(
                        message: message,
                        onRetry: () => cubit.load(),
                      ),
                    ),
                  OrdersEmpty(:final hasFilters) => RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: hasFilters
                            ? 'No matching orders'
                            : 'No orders yet',
                        subtitle: hasFilters
                            ? 'Try adjusting your status, date range, or search query.'
                            : 'Create your first shop order to begin billing.',
                        actionLabel:
                            hasFilters ? 'Clear Filters' : 'New Order',
                        onAction: hasFilters
                            ? () {
                                _searchController.clear();
                                cubit.clearFilters();
                                setState(() {});
                              }
                            : () => Navigator.of(context)
                                .pushNamed(AppRoutes.createOrder),
                      ),
                    ),
                  OrdersLoaded(
                    :final orders,
                    :final totalCount,
                    :final hasMore,
                    :final isLoadingMore,
                  ) =>
                    RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => cubit.load(),
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.xs,
                          AppSpacing.lg,
                          96,
                        ),
                        itemCount: orders.length + (hasMore ? 1 : 0) + 1,
                        itemBuilder: (_, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: CustomText.caption(
                                'Showing ${orders.length} of $totalCount orders',
                              ),
                            );
                          }
                          final itemIdx = index - 1;
                          if (itemIdx < orders.length) {
                            final order = orders[itemIdx];
                            return OrderCard(
                              order: order,
                              onTap: () => Navigator.of(context).pushNamed(
                                AppRoutes.orderDetail,
                                arguments: order.id,
                              ),
                            );
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: CustomButton.outlined(
                              text: 'Load More',
                              isLoading: isLoadingMore,
                              onPressed: cubit.loadMore,
                            ),
                          );
                        },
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
