import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/order_model.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
  });

  final OrderModel order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isCancelled = order.status == OrderStatus.cancelled;
    final hasDue = !isCancelled && order.dueAmount > 0;

    return AppCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: CustomText(
                  order.orderNo,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              StatusBadge.orderStatus(order.status.value),
            ],
          ),
          const SizedBox(height: 6),
          CustomText(
            order.customerName,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          const SizedBox(height: 3),
          CustomText.caption(
            '${Formatters.dateTime(order.createdAt)} • ${order.totalItemCount} item(s)',
          ),
          const Divider(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                Formatters.currency(order.totalAmount),
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryDark,
              ),
              if (isCancelled && order.needsRefundReview)
                const StatusBadge(
                  label: 'Refund Review',
                  backgroundColor: AppColors.errorLight,
                  textColor: AppColors.error,
                )
              else if (!isCancelled)
                StatusBadge(
                  label: hasDue
                      ? '${Formatters.currency(order.dueAmount)} Due'
                      : 'Paid',
                  backgroundColor:
                      hasDue ? AppColors.warningLight : AppColors.successLight,
                  textColor: hasDue ? AppColors.warning : AppColors.success,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
