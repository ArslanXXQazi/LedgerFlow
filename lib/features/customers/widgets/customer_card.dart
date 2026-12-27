import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/customer_model.dart';

class CustomerCard extends StatelessWidget {
  const CustomerCard({
    super.key,
    required this.customer,
    required this.onTap,
  });

  final CustomerModel customer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasDue = customer.hasDue;

    return AppCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primaryLight,
            child: CustomText(
              customer.name.isNotEmpty ? customer.name[0].toUpperCase() : 'C',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  customer.name,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                CustomText.caption(
                  '${customer.phone} • ${customer.totalOrders} order(s)',
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          StatusBadge(
            label: hasDue
                ? '${Formatters.currency(customer.currentDue)} Due'
                : (customer.currentDue < 0
                    ? '${Formatters.currency(customer.currentDue.abs())} Cr'
                    : 'Settled'),
            backgroundColor:
                hasDue ? AppColors.warningLight : AppColors.successLight,
            textColor: hasDue ? AppColors.warning : AppColors.success,
          ),
        ],
      ),
    );
  }
}
