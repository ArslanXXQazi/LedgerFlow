import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/payment_model.dart';

class PaymentCard extends StatelessWidget {
  const PaymentCard({
    super.key,
    required this.payment,
    this.onTap,
    this.onDelete,
  });

  final PaymentModel payment;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.successLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.payments_outlined,
              size: 20,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  payment.customerName,
                  fontWeight: FontWeight.w500,
                ),
                const SizedBox(height: 2),
                CustomText.caption(
                  '${payment.orderNo}${payment.referenceNo.isNotEmpty ? ' • Ref: ${payment.referenceNo}' : ''}',
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusBadge.paymentMethod(payment.method.value),
                    CustomText.caption(Formatters.dateTime(payment.createdAt)),
                  ],
                ),
                if (payment.receiptLabel != null) ...[
                  const SizedBox(height: 4),
                  CustomText.caption(
                    'Receipt: ${payment.receiptLabel}',
                    color: AppColors.primary,
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CustomText(
                Formatters.currency(payment.amount),
                isHeading: true,
                fontWeight: FontWeight.w600,
                color: AppColors.success,
              ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Remove Payment',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.error,
                  ),
                  onPressed: onDelete,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
