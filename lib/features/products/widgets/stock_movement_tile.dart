import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/stock_movement_model.dart';

class StockMovementTile extends StatelessWidget {
  const StockMovementTile({
    super.key,
    required this.movement,
    this.onTapOrder,
  });

  final StockMovementModel movement;
  final VoidCallback? onTapOrder;

  @override
  Widget build(BuildContext context) {
    final isPositive = movement.qtyDelta >= 0;
    final badgeColor = isPositive ? AppColors.success : AppColors.error;
    final badgeBg =
        isPositive ? AppColors.successLight : AppColors.errorLight;

    final typeLabel = switch (movement.type) {
      StockMovementType.restock => 'Restock',
      StockMovementType.orderCreated => 'Order Created',
      StockMovementType.orderCancelled => 'Order Cancelled',
      StockMovementType.adjustment => 'Adjustment',
    };

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: movement.orderId != null ? onTapOrder : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: CustomText(
              isPositive ? '+${movement.qtyDelta}' : '${movement.qtyDelta}',
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              color: badgeColor,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(typeLabel, fontWeight: FontWeight.w500),
                    CustomText.caption(
                      '${movement.previousQty} → ${movement.newQty}',
                    ),
                  ],
                ),
                if (movement.note.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  CustomText.caption(movement.note, color: AppColors.textPrimary),
                ],
                const SizedBox(height: 4),
                CustomText.caption(
                  '${movement.userName} • ${Formatters.dateTime(movement.createdAt)}'
                  '${movement.orderNo != null ? ' • ${movement.orderNo}' : ''}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
