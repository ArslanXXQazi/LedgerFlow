import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../auth/view_models/auth_cubit.dart';
import '../../payments/widgets/add_payment_sheet.dart';
import '../../payments/widgets/payment_card.dart';
import '../models/order_model.dart';
import '../view_models/order_detail_cubit.dart';
import '../widgets/cancel_order_dialog.dart';

class OrderDetailView extends StatelessWidget {
  const OrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final isOwner = context.watch<AuthCubit>().currentUser?.isOwner ?? false;

    return Scaffold(
      appBar: AppBar(title: const CustomText.title('Order Invoice')),
      body: BlocConsumer<OrderDetailCubit, OrderDetailState>(
        listener: (context, state) {
          if (state is OrderDetailLoaded) {
            if (state.actionError != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.actionError!),
                  backgroundColor: AppColors.error,
                ),
              );
            } else if (state.actionMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.actionMessage!),
                  backgroundColor: AppColors.success,
                ),
              );
            }
          }
        },
        builder: (context, state) {
          final cubit = context.read<OrderDetailCubit>();

          return switch (state) {
            OrderDetailInitial() || OrderDetailLoading() =>
              const LoadingShimmerList(itemCount: 4, itemHeight: 100),
            OrderDetailError(:final message) => RefreshIndicator(
                onRefresh: () => cubit.load(),
                child: ErrorStateView(
                  message: message,
                  onRetry: () => cubit.load(),
                ),
              ),
            OrderDetailLoaded(
              :final order,
              :final payments,
              :final isSubmitting,
            ) =>
              Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => cubit.load(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          if (order.status == OrderStatus.cancelled) ...[
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: AppColors.errorLight,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusMd,
                                ),
                                border: Border.all(
                                  color: AppColors.error.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const CustomText(
                                    'Order Cancelled',
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.error,
                                  ),
                                  const SizedBox(height: 4),
                                  CustomText.caption(
                                    'Reason: ${order.cancelReason ?? 'Not specified'}',
                                    color: AppColors.textPrimary,
                                  ),
                                  if (order.needsRefundReview) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.warningLight,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: CustomText.caption(
                                        '⚠ Refund / Credit Review Required — ${Formatters.currency(order.paidAmount)} already received.',
                                        color: AppColors.warning,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],

                          // Invoice header
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomText.title(order.orderNo),
                                    StatusBadge.orderStatus(order.status.value),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                CustomText.caption(
                                  'Placed: ${Formatters.dateTime(order.createdAt)}',
                                ),
                                CustomText.caption(
                                  'Created by: ${order.createdByName}',
                                ),
                                const Divider(height: AppSpacing.xl),
                                InkWell(
                                  onTap: () => Navigator.of(context).pushNamed(
                                    AppRoutes.customerLedger,
                                    arguments: order.customerId,
                                  ),
                                  child: Row(
                                    children: [
                                      const CircleAvatar(
                                        radius: 18,
                                        backgroundColor: AppColors.primaryLight,
                                        child: Icon(
                                          Icons.storefront_outlined,
                                          size: 18,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            CustomText(
                                              order.customerName,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            const CustomText.caption(
                                              'Tap to view customer ledger',
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: AppColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Snapshot items table
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CustomText.title(
                                  'Items (Invoice Snapshot)',
                                  fontSize: 15,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                ...order.items.map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.sm + 2,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CustomText(
                                                item.productNameSnapshot,
                                                fontWeight: FontWeight.w600,
                                              ),
                                              CustomText.caption(
                                                '${item.qty} × ${Formatters.currency(item.unitPriceSnapshot)}',
                                              ),
                                            ],
                                          ),
                                        ),
                                        CustomText(
                                          Formatters.currency(item.lineTotal),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const Divider(height: AppSpacing.lg),
                                _TotalRow(
                                  label: 'Total Amount',
                                  value: Formatters.currency(order.totalAmount),
                                  isBold: true,
                                ),
                                _TotalRow(
                                  label: 'Paid Amount',
                                  value: Formatters.currency(order.paidAmount),
                                  color: AppColors.success,
                                ),
                                _TotalRow(
                                  label: 'Remaining Due',
                                  value: Formatters.currency(order.dueAmount),
                                  color: order.dueAmount > 0
                                      ? AppColors.warning
                                      : AppColors.success,
                                  isBold: true,
                                ),
                                if (order.notes.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  CustomText.caption('Note: ${order.notes}'),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // Payment History
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CustomText.title(
                                'Payment History (${payments.length})',
                                fontSize: 16,
                              ),
                              CustomButton.text(
                                text: '+ Add Payment',
                                isDisabled:
                                    order.status == OrderStatus.cancelled ||
                                        order.dueAmount <= 0,
                                onPressed: () async {
                                  final paid = await showAddPaymentSheet(
                                    context,
                                    order: order,
                                  );
                                  if (paid && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Payment recorded successfully.',
                                        ),
                                        backgroundColor: AppColors.success,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          if (payments.isEmpty)
                            const AppCard(
                              child: CustomText.subtitle(
                                'No payments recorded for this order yet.',
                              ),
                            )
                          else
                            ...payments.map(
                              (p) => PaymentCard(
                                payment: p,
                                onDelete: isOwner && !isSubmitting
                                    ? () async {
                                        final ok = await showConfirmDialog(
                                          context,
                                          title: 'Remove Payment?',
                                          message:
                                              'Remove ${Formatters.currency(p.amount)} payment and restore order due balance?',
                                          confirmLabel: 'Remove',
                                          isDestructive: true,
                                        );
                                        if (ok) {
                                          await cubit.deletePayment(p.id);
                                        }
                                      }
                                    : null,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Status Machine Action Bar
                  _StatusActionBar(
                    order: order,
                    isOwner: isOwner,
                    isSubmitting: isSubmitting,
                    onConfirm: () =>
                        cubit.updateStatus(OrderStatus.confirmed),
                    onDeliver: () =>
                        cubit.updateStatus(OrderStatus.delivered),
                    onCancel: () async {
                      final reason =
                          await showCancelOrderDialog(context, order: order);
                      if (reason != null) {
                        await cubit.cancelOrder(reason);
                      }
                    },
                  ),
                ],
              ),
          };
        },
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    this.color,
    this.isBold = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomText(
            label,
            fontSize: isBold ? 15 : 13.5,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            color: isBold ? AppColors.textPrimary : AppColors.textSecondary,
          ),
          CustomText(
            value,
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color ?? AppColors.textPrimary,
          ),
        ],
      ),
    );
  }
}

class _StatusActionBar extends StatelessWidget {
  const _StatusActionBar({
    required this.order,
    required this.isOwner,
    required this.isSubmitting,
    required this.onConfirm,
    required this.onDeliver,
    required this.onCancel,
  });

  final OrderModel order;
  final bool isOwner;
  final bool isSubmitting;
  final VoidCallback onConfirm;
  final VoidCallback onDeliver;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    if (order.status.isFinal) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              StatusBadge.orderStatus(order.status.value),
              const SizedBox(width: AppSpacing.sm),
              CustomText.caption(
                order.status == OrderStatus.delivered
                    ? 'Final state — order delivered.'
                    : 'Final state — order cancelled.',
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (isOwner) ...[
              Expanded(
                child: CustomButton.outlined(
                  text: 'Cancel Order',
                  foregroundColor: AppColors.error,
                  borderColor: AppColors.error,
                  isDisabled: isSubmitting,
                  onPressed: onCancel,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: CustomButton(
                text: order.status == OrderStatus.pending
                    ? 'Confirm Order'
                    : 'Mark Delivered',
                isLoading: isSubmitting,
                onPressed: order.status == OrderStatus.pending
                    ? onConfirm
                    : onDeliver,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
