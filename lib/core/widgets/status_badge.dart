import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import 'custom_text.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
    this.fontSize = 11.5,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;
  final double fontSize;

  factory StatusBadge.orderStatus(String status) {
    return switch (status.toLowerCase()) {
      'pending' => const StatusBadge(
          label: 'Pending',
          backgroundColor: AppColors.warningLight,
          textColor: AppColors.warning,
          icon: Icons.schedule_rounded,
        ),
      'confirmed' => const StatusBadge(
          label: 'Confirmed',
          backgroundColor: AppColors.infoLight,
          textColor: AppColors.info,
          icon: Icons.check_circle_outline_rounded,
        ),
      'delivered' => const StatusBadge(
          label: 'Delivered',
          backgroundColor: AppColors.successLight,
          textColor: AppColors.success,
          icon: Icons.local_shipping_outlined,
        ),
      'cancelled' => const StatusBadge(
          label: 'Cancelled',
          backgroundColor: AppColors.errorLight,
          textColor: AppColors.error,
          icon: Icons.cancel_outlined,
        ),
      _ => StatusBadge(
          label: status,
          backgroundColor: AppColors.surfaceMuted,
          textColor: AppColors.textSecondary,
        ),
    };
  }

  factory StatusBadge.stock({
    required int stockQty,
    required int lowStockThreshold,
  }) {
    if (stockQty <= 0) {
      return const StatusBadge(
        label: 'Out of Stock',
        backgroundColor: AppColors.errorLight,
        textColor: AppColors.error,
      );
    }
    if (stockQty <= lowStockThreshold) {
      return const StatusBadge(
        label: 'Low Stock',
        backgroundColor: AppColors.warningLight,
        textColor: AppColors.warning,
      );
    }
    return const StatusBadge(
      label: 'In Stock',
      backgroundColor: AppColors.successLight,
      textColor: AppColors.success,
    );
  }

  factory StatusBadge.role(String role) {
    final isOwner = role.toLowerCase() == 'owner';
    return StatusBadge(
      label: isOwner ? 'OWNER' : 'STAFF',
      backgroundColor: isOwner ? AppColors.primaryLight : AppColors.infoLight,
      textColor: isOwner ? AppColors.primaryDark : AppColors.info,
    );
  }

  factory StatusBadge.paymentMethod(String method) {
    return switch (method.toLowerCase()) {
      'cash' => const StatusBadge(
          label: 'Cash',
          backgroundColor: AppColors.successLight,
          textColor: AppColors.success,
          icon: Icons.payments_outlined,
        ),
      'bank' => const StatusBadge(
          label: 'Bank',
          backgroundColor: AppColors.infoLight,
          textColor: AppColors.info,
          icon: Icons.account_balance_outlined,
        ),
      'easypaisa' => const StatusBadge(
          label: 'Easypaisa',
          backgroundColor: AppColors.primaryLight,
          textColor: AppColors.primaryDark,
          icon: Icons.phone_android_rounded,
        ),
      'jazzcash' => const StatusBadge(
          label: 'JazzCash',
          backgroundColor: AppColors.warningLight,
          textColor: AppColors.warning,
          icon: Icons.phone_android_rounded,
        ),
      _ => StatusBadge(
          label: method,
          backgroundColor: AppColors.surfaceMuted,
          textColor: AppColors.textSecondary,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 4),
          ],
          CustomText(
            label,
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ],
      ),
    );
  }
}
