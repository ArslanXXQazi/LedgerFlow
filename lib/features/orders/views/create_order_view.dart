import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../customers/models/customer_model.dart';
import '../../products/widgets/product_icon_helper.dart';
import '../view_models/create_order_cubit.dart';
import '../widgets/customer_picker_sheet.dart';

class CreateOrderView extends StatefulWidget {
  const CreateOrderView({super.key});

  @override
  State<CreateOrderView> createState() => _CreateOrderViewState();
}

class _CreateOrderViewState extends State<CreateOrderView> {
  final _notesController = TextEditingController();
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreateOrderCubit, CreateOrderState>(
      listener: (context, state) {
        if (state is CreateOrderReady && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        } else if (state is CreateOrderSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Order ${state.order.orderNo} placed!'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.of(context).pushReplacementNamed(
            AppRoutes.orderDetail,
            arguments: state.order.id,
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<CreateOrderCubit>();

        return Scaffold(
          appBar: AppBar(title: const CustomText.title('Create Order')),
          body: switch (state) {
            CreateOrderLoading() || CreateOrderSuccess() =>
              const LoadingShimmerList(itemCount: 4, itemHeight: 84),
            CreateOrderError(:final message) => ErrorStateView(
                message: message,
                onRetry: cubit.load,
              ),
            CreateOrderReady(
              :final customers,
              :final selectedCustomer,
              :final cart,
              :final isSubmitting,
            ) =>
              Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      children: [
                        const CustomText.title('1. Select Customer', fontSize: 15),
                        const SizedBox(height: AppSpacing.sm),
                        AppCard(
                          onTap: () async {
                            final picked = await showCustomerPickerSheet(
                              context,
                              customers: customers,
                              onAddCustomer: () async {
                                final created = await Navigator.of(context)
                                    .pushNamed(AppRoutes.customerForm);
                                if (created is CustomerModel &&
                                    context.mounted) {
                                  await cubit.refreshCustomers(
                                    selectCustomer: created,
                                  );
                                }
                              },
                            );
                            if (picked != null) cubit.selectCustomer(picked);
                          },
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.storefront_outlined,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: selectedCustomer == null
                                    ? const CustomText.subtitle(
                                        'Tap to choose a shop / customer',
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          CustomText(
                                            selectedCustomer.name,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          CustomText.caption(
                                            '${selectedCustomer.phone} • Due: ${Formatters.currency(selectedCustomer.currentDue)}',
                                          ),
                                        ],
                                      ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        const CustomText.title('2. Add Products', fontSize: 15),
                        const SizedBox(height: AppSpacing.sm),
                        CustomTextFormField(
                          controller: _searchController,
                          hintText: 'Search active products by name or SKU...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 12,
                          ),
                          onChanged: cubit.setProductSearch,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ...state.filteredProducts.map((product) {
                          final qty = cart[product.id] ?? 0;
                          final outOfStock = product.stockQty <= 0;
                          final tint = Color(product.colorHex);

                          return AppCard(
                            margin:
                                const EdgeInsets.only(bottom: AppSpacing.sm + 2),
                            padding: const EdgeInsets.all(AppSpacing.md),
                            color: outOfStock
                                ? AppColors.surfaceMuted
                                : AppColors.surface,
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: tint.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    productIconFor(product.iconName),
                                    color: tint,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        product.name,
                                        fontWeight: FontWeight.w600,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      CustomText.caption(
                                        '${Formatters.currency(product.price)} • Stock: ${product.stockQty}',
                                        color: outOfStock
                                            ? AppColors.error
                                            : AppColors.textSecondary,
                                      ),
                                      if (qty > 0)
                                        CustomText.caption(
                                          'Subtotal: ${Formatters.currency(product.price * qty)}',
                                          color: AppColors.primaryDark,
                                          fontWeight: FontWeight.w600,
                                        ),
                                    ],
                                  ),
                                ),
                                if (outOfStock)
                                  const StatusBadge(
                                    label: 'Out',
                                    backgroundColor: AppColors.errorLight,
                                    textColor: AppColors.error,
                                  )
                                else
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: qty > 0
                                            ? () => cubit.decrementItem(product)
                                            : null,
                                        icon: const Icon(
                                          Icons.remove_circle_outline_rounded,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 24,
                                        child: CustomText(
                                          '$qty',
                                          textAlign: TextAlign.center,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        color: AppColors.primary,
                                        onPressed: () =>
                                            cubit.incrementItem(product),
                                        icon: const Icon(
                                          Icons.add_circle_rounded,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: AppSpacing.lg),
                        const CustomText.title(
                          '3. Order Notes (Optional)',
                          fontSize: 15,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        CustomTextFormField(
                          controller: _notesController,
                          hintText: 'Delivery instructions or remarks...',
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: const Border(
                        top: BorderSide(color: AppColors.border),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CustomText.caption(
                                '${state.totalItems} item(s) in cart',
                                fontWeight: FontWeight.w600,
                              ),
                              CustomText(
                                Formatters.currency(state.totalAmount),
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          CustomButton(
                            text: 'Place Order',
                            isLoading: isSubmitting,
                            onPressed: () =>
                                cubit.placeOrder(notes: _notesController.text),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          },
        );
      },
    );
  }
}
