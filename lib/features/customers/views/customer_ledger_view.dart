import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../auth/view_models/auth_cubit.dart';
import '../view_models/customer_ledger_cubit.dart';
import '../widgets/ledger_entry_tile.dart';

class CustomerLedgerView extends StatelessWidget {
  const CustomerLedgerView({super.key});

  @override
  Widget build(BuildContext context) {
    final isOwner = context.watch<AuthCubit>().currentUser?.isOwner ?? false;
    return Scaffold(
      appBar: AppBar(
        title: const CustomText.title('Customer Ledger'),
        actions: [
          BlocBuilder<CustomerLedgerCubit, CustomerLedgerState>(
            builder: (context, state) {
              if (state is! CustomerLedgerLoaded) return const SizedBox.shrink();
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit Customer',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.customerForm,
                      arguments: state.customer,
                    ),
                  ),
                  if (isOwner)
                    IconButton(
                      tooltip: 'Delete Customer',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                      ),
                      onPressed: () async {
                        final ok = await showConfirmDialog(
                          context,
                          title: 'Delete Customer?',
                          message:
                              'Only customers without orders or payments can be deleted.',
                          confirmLabel: 'Delete',
                          isDestructive: true,
                        );
                        if (!ok || !context.mounted) return;
                        final err = await context
                            .read<CustomerLedgerCubit>()
                            .deleteCustomer();
                        if (!context.mounted) return;
                        if (err != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(err),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Customer deleted.'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                          Navigator.of(context).pop();
                        }
                      },
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CustomerLedgerCubit, CustomerLedgerState>(
        builder: (context, state) {
          final cubit = context.read<CustomerLedgerCubit>();

          return switch (state) {
            CustomerLedgerInitial() || CustomerLedgerLoading() =>
              const LoadingShimmerList(itemCount: 5, itemHeight: 84),
            CustomerLedgerError(:final message) => RefreshIndicator(
                onRefresh: () => cubit.load(),
                child: ErrorStateView(
                  message: message,
                  onRetry: () => cubit.load(),
                ),
              ),
            CustomerLedgerLoaded(:final customer, :final filter) =>
              RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => cubit.load(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: AppColors.primaryLight,
                                child: CustomText(
                                  customer.name.isNotEmpty
                                      ? customer.name[0].toUpperCase()
                                      : 'C',
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText.title(customer.name),
                                    CustomText.caption(customer.phone),
                                  ],
                                ),
                              ),
                              IconButton.filledTonal(
                                tooltip: 'Call Customer (Demo)',
                                style: IconButton.styleFrom(
                                  backgroundColor: AppColors.primaryLight,
                                  foregroundColor: AppColors.primaryDark,
                                ),
                                icon: const Icon(Icons.call_outlined),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Call placeholder: ${customer.phone}',
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          if (customer.address.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 15,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: CustomText.caption(customer.address),
                                ),
                              ],
                            ),
                          ],
                          const Divider(height: AppSpacing.xl),
                          Row(
                            children: [
                              _MetricCol(
                                label: 'Opening',
                                value: Formatters.currency(
                                  customer.openingBalance,
                                ),
                              ),
                              _MetricCol(
                                label: 'Total Billed',
                                value: Formatters.currency(
                                  customer.totalBilled,
                                ),
                              ),
                              _MetricCol(
                                label: 'Total Paid',
                                value: Formatters.currency(
                                  customer.totalPaid,
                                ),
                                valueColor: AppColors.success,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: customer.hasDue
                                  ? AppColors.warningLight
                                  : AppColors.successLight,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CustomText(
                                  customer.currentDue < 0
                                      ? 'Credit Balance'
                                      : 'Current Due Balance',
                                  fontWeight: FontWeight.w500,
                                  color: customer.hasDue
                                      ? AppColors.warning
                                      : AppColors.success,
                                ),
                                CustomText(
                                  Formatters.currency(
                                    customer.currentDue.abs(),
                                  ),
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: customer.hasDue
                                      ? AppColors.warning
                                      : AppColors.success,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          CustomButton(
                            text: 'New Order for Customer',
                            prefixIcon: const Icon(
                              Icons.add_shopping_cart_rounded,
                              size: 18,
                            ),
                            onPressed: () => Navigator.of(context).pushNamed(
                              AppRoutes.createOrder,
                              arguments: customer.id,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const CustomText.title('Account Statement', fontSize: 16),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: ['All', 'Orders', 'Payments'].map((f) {
                        final selected = filter == f;
                        return ChoiceChip(
                          label: Text(f),
                          selected: selected,
                          selectedColor: AppColors.primaryLight,
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: selected
                                ? AppColors.primaryDark
                                : AppColors.textSecondary,
                          ),
                          onSelected: (_) => cubit.setFilter(f),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (state.filteredEntries.isEmpty)
                      const AppCard(
                        child: CustomText.subtitle(
                          'No ledger transactions match this filter.',
                        ),
                      )
                    else
                      ...state.filteredEntries.map(
                        (entry) => LedgerEntryTile(
                          entry: entry,
                          onTapOrder: entry.orderId != null
                              ? () => Navigator.of(context).pushNamed(
                                    AppRoutes.orderDetail,
                                    arguments: entry.orderId,
                                  )
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
          };
        },
      ),
    );
  }
}

class _MetricCol extends StatelessWidget {
  const _MetricCol({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText.caption(label),
          const SizedBox(height: 2),
          CustomText(
            value,
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: valueColor ?? AppColors.textPrimary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
