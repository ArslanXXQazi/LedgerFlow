import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/customer_ledger_entry.dart';

class LedgerEntryTile extends StatelessWidget {
  const LedgerEntryTile({
    super.key,
    required this.entry,
    this.onTapOrder,
  });

  final CustomerLedgerEntry entry;
  final VoidCallback? onTapOrder;

  @override
  Widget build(BuildContext context) {
    final isDebit = entry.isDebit;
    final color = isDebit ? AppColors.error : AppColors.success;
    final bg = isDebit ? AppColors.errorLight : AppColors.successLight;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: entry.orderId != null ? onTapOrder : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isDebit
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(entry.title, fontWeight: FontWeight.w600),
                const SizedBox(height: 2),
                CustomText.caption(entry.subtitle),
                const SizedBox(height: 4),
                CustomText.caption(Formatters.dateTime(entry.timestamp)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CustomText(
                '${isDebit ? '+' : '-'}${Formatters.currency(entry.amount)}',
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 13.5,
              ),
              const SizedBox(height: 3),
              CustomText.caption(
                'Bal: ${Formatters.currency(entry.runningBalance)}',
                fontSize: 11,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
