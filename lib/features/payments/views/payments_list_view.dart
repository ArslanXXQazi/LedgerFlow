import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../view_models/payments_cubit.dart';
import '../widgets/payment_card.dart';

class PaymentsListView extends StatefulWidget {
  const PaymentsListView({super.key});

  @override
  State<PaymentsListView> createState() => _PaymentsListViewState();
}

class _PaymentsListViewState extends State<PaymentsListView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PaymentsCubit>();
    const methods = ['All', 'Cash', 'Bank', 'Easypaisa', 'JazzCash'];

    return Scaffold(
      appBar: AppBar(title: const CustomText.title('Payments')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: CustomTextFormField(
              controller: _searchController,
              hintText: 'Search order no, customer, or reference...',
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
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              scrollDirection: Axis.horizontal,
              itemCount: methods.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, index) {
                final m = methods[index];
                final selected = cubit.method == m;
                return ChoiceChip(
                  label: Text(m),
                  selected: selected,
                  selectedColor: AppColors.primaryLight,
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AppColors.primaryDark
                        : AppColors.textSecondary,
                  ),
                  onSelected: (_) => cubit.setMethod(m),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: BlocBuilder<PaymentsCubit, PaymentsState>(
              builder: (context, state) {
                return switch (state) {
                  PaymentsInitial() || PaymentsLoading() =>
                    const LoadingShimmerList(itemCount: 5, itemHeight: 88),
                  PaymentsError(:final message) => RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: ErrorStateView(
                        message: message,
                        onRetry: () => cubit.load(),
                      ),
                    ),
                  PaymentsEmpty(:final hasFilters) => RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: EmptyStateView(
                        icon: Icons.payments_outlined,
                        title: hasFilters
                            ? 'No matching payments'
                            : 'No payments recorded yet',
                        subtitle: hasFilters
                            ? 'Try clearing your search or method filter.'
                            : 'Open any pending order to record a payment.',
                        actionLabel: hasFilters ? 'Clear Filters' : null,
                        onAction: hasFilters
                            ? () {
                                _searchController.clear();
                                cubit.clearFilters();
                                setState(() {});
                              }
                            : null,
                      ),
                    ),
                  PaymentsLoaded(:final payments, :final totalCollected) =>
                    RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => cubit.load(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          AppCard(
                            color: AppColors.primary,
                            borderColor: AppColors.primary,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText.caption(
                                      'Total Collected (${payments.length})',
                                      color: Colors.white
                                          .withValues(alpha: 0.85),
                                    ),
                                    const SizedBox(height: 4),
                                    CustomText(
                                      Formatters.currency(totalCollected),
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                                Icon(
                                  Icons.account_balance_wallet_rounded,
                                  size: 32,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ...payments.map(
                            (p) => PaymentCard(
                              payment: p,
                              onTap: () => Navigator.of(context).pushNamed(
                                AppRoutes.orderDetail,
                                arguments: p.orderId,
                              ),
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
