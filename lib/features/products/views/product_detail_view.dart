import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../auth/view_models/auth_cubit.dart';
import '../models/product_model.dart';
import '../view_models/product_detail_cubit.dart';
import '../widgets/product_icon_helper.dart';
import '../widgets/restock_adjust_sheet.dart';
import '../widgets/stock_movement_tile.dart';

class ProductDetailView extends StatelessWidget {
  const ProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final isOwner = context.watch<AuthCubit>().currentUser?.isOwner ?? false;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const CustomText.title('Product Details'),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Stock History'),
            ],
          ),
        ),
        body: BlocConsumer<ProductDetailCubit, ProductDetailState>(
          listener: (context, state) {
            if (state is ProductDetailLoaded) {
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
            final cubit = context.read<ProductDetailCubit>();

            return switch (state) {
              ProductDetailInitial() || ProductDetailLoading() =>
                const LoadingShimmerList(itemCount: 3, itemHeight: 110),
              ProductDetailError(:final message) => RefreshIndicator(
                  onRefresh: () => cubit.load(),
                  child: ErrorStateView(
                    message: message,
                    onRetry: () => cubit.load(),
                  ),
                ),
              ProductDetailLoaded(
                :final product,
                :final movements,
                :final isSubmitting,
              ) =>
                TabBarView(
                  children: [
                    RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          _ProductSummaryCard(product: product),
                          if (isOwner) ...[
                            const SizedBox(height: AppSpacing.lg),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomButton.outlined(
                                    text: 'Edit',
                                    prefixIcon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18,
                                    ),
                                    isDisabled: isSubmitting,
                                    onPressed: () =>
                                        Navigator.of(context).pushNamed(
                                      AppRoutes.productForm,
                                      arguments: product,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: CustomButton(
                                    text: 'Restock / Adjust',
                                    isLoading: isSubmitting,
                                    onPressed: () async {
                                      final result =
                                          await showRestockAdjustSheet(
                                        context,
                                        product: product,
                                      );
                                      if (result != null) {
                                        await cubit.adjustStock(
                                          mode: result.mode,
                                          quantity: result.quantity,
                                          note: result.note,
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            CustomButton.outlined(
                              text: product.isActive
                                  ? 'Deactivate Product'
                                  : 'Restore Product',
                              foregroundColor: product.isActive
                                  ? AppColors.error
                                  : AppColors.success,
                              borderColor: product.isActive
                                  ? AppColors.error
                                  : AppColors.success,
                              isDisabled: isSubmitting,
                              onPressed: () async {
                                final ok = await showConfirmDialog(
                                  context,
                                  title: product.isActive
                                      ? 'Deactivate Product?'
                                      : 'Restore Product?',
                                  message: product.isActive
                                      ? 'Deactivating keeps past orders intact but hides this item from new orders.'
                                      : 'Restore this product to the active catalog?',
                                  confirmLabel: product.isActive
                                      ? 'Deactivate'
                                      : 'Restore',
                                  isDestructive: product.isActive,
                                );
                                if (ok) await cubit.toggleActive();
                              },
                            ),
                            const SizedBox(height: AppSpacing.sm + 2),
                            CustomButton.text(
                              text: 'Delete Product Permanently',
                              foregroundColor: AppColors.error,
                              isDisabled: isSubmitting,
                              prefixIcon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 17,
                                color: AppColors.error,
                              ),
                              onPressed: () async {
                                final ok = await showConfirmDialog(
                                  context,
                                  title: 'Delete Product?',
                                  message:
                                      'Only unused products can be deleted. Products referenced in orders should be deactivated instead.',
                                  confirmLabel: 'Delete',
                                  isDestructive: true,
                                );
                                if (!ok) return;
                                final deleted = await cubit.deleteProduct();
                                if (deleted && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Product deleted.'),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                  Navigator.of(context).pop();
                                }
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: movements.isEmpty
                          ? const EmptyStateView(
                              icon: Icons.history_rounded,
                              title: 'No stock movements yet',
                              subtitle:
                                  'Restocks, orders, cancellations, and manual adjustments will appear here.',
                            )
                          : ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              itemCount: movements.length,
                              itemBuilder: (_, index) {
                                final m = movements[index];
                                return StockMovementTile(
                                  movement: m,
                                  onTapOrder: m.orderId != null
                                      ? () => Navigator.of(context).pushNamed(
                                            AppRoutes.orderDetail,
                                            arguments: m.orderId,
                                          )
                                      : null,
                                );
                              },
                            ),
                    ),
                  ],
                ),
            };
          },
        ),
      ),
    );
  }
}

class _ProductSummaryCard extends StatelessWidget {
  const _ProductSummaryCard({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final tint = Color(product.colorHex);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: Icon(
                  productIconFor(product.iconName),
                  size: 34,
                  color: tint,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText.title(product.name),
                    const SizedBox(height: 4),
                    CustomText.caption('${product.sku} • ${product.category}'),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        StatusBadge.stock(
                          stockQty: product.stockQty,
                          lowStockThreshold: product.lowStockThreshold,
                        ),
                        StatusBadge(
                          label: product.isActive ? 'Active' : 'Inactive',
                          backgroundColor: product.isActive
                              ? AppColors.primaryLight
                              : AppColors.border,
                          textColor: product.isActive
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.xxl),
          _InfoRow(
            label: 'Unit Price',
            value: Formatters.currency(product.price),
            valueColor: AppColors.primaryDark,
          ),
          _InfoRow(
            label: 'Current Stock',
            value: '${product.stockQty} pcs',
          ),
          _InfoRow(
            label: 'Low Stock Threshold',
            value: '${product.lowStockThreshold} pcs',
          ),
          _InfoRow(
            label: 'Last Updated',
            value: Formatters.dateTime(product.updatedAt),
          ),
          if (product.imageLabel != null)
            _InfoRow(label: 'Photo', value: product.imageLabel!),
          if (product.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const CustomText.caption('Description', fontWeight: FontWeight.w600),
            const SizedBox(height: 4),
            CustomText.body(product.description, color: AppColors.textSecondary),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomText.caption(label),
          CustomText(
            value,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ],
      ),
    );
  }
}
