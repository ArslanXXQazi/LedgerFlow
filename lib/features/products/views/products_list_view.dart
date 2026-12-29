import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../auth/view_models/auth_cubit.dart';
import '../models/product_model.dart';
import '../repositories/product_repository.dart';
import '../view_models/products_cubit.dart';
import '../widgets/manage_categories_sheet.dart';
import '../widgets/product_card.dart';
import '../widgets/restock_adjust_sheet.dart';

class ProductsListView extends StatefulWidget {
  const ProductsListView({super.key});

  @override
  State<ProductsListView> createState() => _ProductsListViewState();
}

class _ProductsListViewState extends State<ProductsListView> {
  final _searchController = TextEditingController();
  final _productRepo = ApiProductRepository();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _quickRestock(ProductModel product) async {
    final result = await showRestockAdjustSheet(context, product: product);
    if (result == null || !mounted) return;
    try {
      await _productRepo.adjustStock(
        productId: product.id,
        mode: result.mode,
        quantity: result.quantity,
        note: result.note,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Stock updated for ${product.name}.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _quickToggleActive(ProductModel product) async {
    final target = !product.isActive;
    final confirmed = await showConfirmDialog(
      context,
      title: target ? 'Restore Product?' : 'Deactivate Product?',
      message: target
          ? 'Restore "${product.name}" to the active catalog?'
          : 'Deactivate "${product.name}"? Existing orders will remain intact.',
      confirmLabel: target ? 'Restore' : 'Deactivate',
      isDestructive: !target,
    );
    if (!confirmed || !mounted) return;
    try {
      await _productRepo.setProductActive(
        productId: product.id,
        isActive: target,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              target ? 'Product restored.' : 'Product deactivated.',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = context.watch<AuthCubit>().currentUser?.isOwner ?? false;
    final cubit = context.watch<ProductsCubit>();
    final categories = ['All', ...cubit.categoryNames];

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: AppSpacing.lg,
        title: const CustomText.title('Products & Stock'),
      ),
      floatingActionButton: isOwner
          ? FloatingActionButton.extended(
              heroTag: 'fab_products',
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.productForm),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Product'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: CustomTextFormField(
              controller: _searchController,
              hintText: 'Search by product name or SKU...',
              prefixIcon: const Icon(Icons.search_rounded),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 12,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        cubit.setSearch('');
                        setState(() {});
                      },
                    )
                  : null,
              onChanged: (value) {
                setState(() {});
                cubit.setSearch(value);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, index) {
                final cat = categories[index];
                final selected = cubit.category == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  selectedColor: AppColors.primaryLight,
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: selected
                        ? AppColors.primaryDark
                        : AppColors.textSecondary,
                  ),
                  onSelected: (_) => cubit.setCategory(cat),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs + 2,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Low Stock Only'),
                    selected: cubit.lowStockOnly,
                    selectedColor: AppColors.warningLight,
                    checkmarkColor: AppColors.warning,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: cubit.lowStockOnly
                          ? AppColors.warning
                          : AppColors.textSecondary,
                    ),
                    onSelected: (_) => cubit.toggleLowStockOnly(),
                  ),
                  if (isOwner) ...[
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      label: const Text('Show Inactive'),
                      selected: cubit.includeInactive,
                      selectedColor: AppColors.surfaceMuted,
                      labelStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      onSelected: (_) => cubit.toggleIncludeInactive(),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ActionChip(
                      avatar: const Icon(
                        Icons.category_outlined,
                        size: 16,
                        color: AppColors.primaryDark,
                      ),
                      label: const Text('Categories'),
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.border),
                      labelStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () => showManageCategoriesSheet(context),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) {
                return switch (state) {
                  ProductsInitial() || ProductsLoading() =>
                    const LoadingShimmerList(itemCount: 6, itemHeight: 88),
                  ProductsError(:final message) => RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: ErrorStateView(
                        message: message,
                        onRetry: () => cubit.load(),
                      ),
                    ),
                  ProductsEmpty(:final hasFilters) => RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: EmptyStateView(
                        icon: Icons.inventory_2_outlined,
                        title: hasFilters
                            ? 'No matching products'
                            : 'No products yet',
                        subtitle: hasFilters
                            ? 'Try adjusting your search or filter chips.'
                            : 'Add your first shop product to start tracking inventory.',
                        actionLabel: hasFilters
                            ? 'Clear Filters'
                            : (isOwner ? 'Add Product' : null),
                        onAction: hasFilters
                            ? () {
                                _searchController.clear();
                                cubit.clearFilters();
                                setState(() {});
                              }
                            : (isOwner
                                ? () => Navigator.of(context)
                                    .pushNamed(AppRoutes.productForm)
                                : null),
                      ),
                    ),
                  ProductsLoaded(
                    :final products,
                    :final totalCount,
                    :final hasMore,
                    :final isLoadingMore,
                  ) =>
                    RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => cubit.load(),
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.xs,
                          AppSpacing.lg,
                          96,
                        ),
                        itemCount: products.length + (hasMore ? 1 : 0) + 1,
                        itemBuilder: (_, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: CustomText.caption(
                                'Showing ${products.length} of $totalCount products',
                              ),
                            );
                          }
                          final itemIdx = index - 1;
                          if (itemIdx < products.length) {
                            final product = products[itemIdx];
                            return ProductCard(
                              product: product,
                              isOwner: isOwner,
                              onTap: () => Navigator.of(context).pushNamed(
                                AppRoutes.productDetail,
                                arguments: product.id,
                              ),
                              onEdit: () => Navigator.of(context).pushNamed(
                                AppRoutes.productForm,
                                arguments: product,
                              ),
                              onRestock: () => _quickRestock(product),
                              onToggleActive: () => _quickToggleActive(product),
                            );
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: CustomButton.outlined(
                              text: 'Load More',
                              isLoading: isLoadingMore,
                              onPressed: cubit.loadMore,
                            ),
                          );
                        },
                      ),
                    ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}
