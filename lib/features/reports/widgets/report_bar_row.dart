import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_text.dart';
import '../models/report_summary_model.dart';

class ReportBarRow extends StatelessWidget {
  const ReportBarRow({
    super.key,
    required this.metric,
    required this.maxAmount,
    required this.barColor,
    required this.countSuffix,
  });

  final NamedMetric metric;
  final double maxAmount;
  final Color barColor;
  final String countSuffix;

  @override
  Widget build(BuildContext context) {
    final ratio = maxAmount <= 0 ? 0.0 : (metric.amount / maxAmount).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: CustomText(
                  metric.label,
                  fontWeight: FontWeight.w500,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              CustomText(
                Formatters.currency(metric.amount),
                isHeading: true,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.surfaceMuted,
              valueColor: AlwaysStoppedAnimation(barColor),
            ),
          ),
          const SizedBox(height: 3),
          CustomText.caption('${metric.count} $countSuffix'),
        ],
      ),
    );
  }
}
