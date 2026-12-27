import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/product_model.dart';
import 'product_icon_helper.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.isOwner = false,
    this.onEdit,
    this.onRestock,
    this.onToggleActive,
  });

  final ProductModel product;
  final VoidCallback onTap;
  final bool isOwner;
  final VoidCallback? onEdit;
  final VoidCallback? onRestock;
  final VoidCallback? onToggleActive;

  @override
  Widget build(BuildContext context) {
    final tint = Color(product.colorHex);

    return AppCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      color: product.isActive ? AppColors.surface : AppColors.surfaceMuted,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: product.isActive ? 0.14 : 0.08),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(
              productIconFor(product.iconName),
              color: product.isActive ? tint : AppColors.textSecondary,
              size: 26,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        product.name,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: product.isActive
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!product.isActive)
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: StatusBadge(
                          label: 'Inactive',
                          backgroundColor: AppColors.border,
                          textColor: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                CustomText.caption('${product.sku} • ${product.category}'),
                const SizedBox(height: 6),
                Row(
                  children: [
                    CustomText(
                      Formatters.currency(product.price),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusBadge.stock(
                      stockQty: product.stockQty,
                      lowStockThreshold: product.lowStockThreshold,
                    ),
                    const SizedBox(width: 6),
                    CustomText.caption('${product.stockQty} pcs'),
                  ],
                ),
              ],
            ),
          ),
          if (isOwner)
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert_rounded,
                color: AppColors.textSecondary,
              ),
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    onEdit?.call();
                  case 'restock':
                    onRestock?.call();
                  case 'toggle':
                    onToggleActive?.call();
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(
                  value: 'restock',
                  child: Text('Restock / Adjust'),
                ),
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(product.isActive ? 'Deactivate' : 'Restore'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
