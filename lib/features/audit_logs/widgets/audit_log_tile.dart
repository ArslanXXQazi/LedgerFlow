import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/audit_log_model.dart';

class AuditLogTile extends StatelessWidget {
  const AuditLogTile({super.key, required this.log});

  final AuditLogModel log;

  @override
  Widget build(BuildContext context) {
    final (Color color, Color bg, IconData icon) = switch (log.entityType) {
      'order' => (AppColors.info, AppColors.infoLight, Icons.receipt_long_outlined),
      'product' => (AppColors.primary, AppColors.primaryLight, Icons.inventory_2_outlined),
      'payment' => (AppColors.success, AppColors.successLight, Icons.payments_outlined),
      'customer' => (AppColors.purple, AppColors.purpleLight, Icons.storefront_outlined),
      'staff' => (AppColors.warning, AppColors.warningLight, Icons.badge_outlined),
      _ => (AppColors.textSecondary, AppColors.surfaceMuted, Icons.history_rounded),
    };

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge(
                      label: log.action.replaceAll('_', ' ').toUpperCase(),
                      backgroundColor: bg,
                      textColor: color,
                      fontSize: 10,
                    ),
                    const Spacer(),
                    StatusBadge.role(log.userRole),
                  ],
                ),
                const SizedBox(height: 6),
                CustomText.body(log.summary, fontWeight: FontWeight.w500),
                const SizedBox(height: 4),
                CustomText.caption(
                  '${log.userName} • ${Formatters.dateTime(log.createdAt)}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
