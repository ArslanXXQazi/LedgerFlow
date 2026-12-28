import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../view_models/customers_cubit.dart';
import '../widgets/customer_card.dart';

class CustomersListView extends StatefulWidget {
  const CustomersListView({super.key});

  @override
  State<CustomersListView> createState() => _CustomersListViewState();
}

class _CustomersListViewState extends State<CustomersListView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CustomersCubit>();
    const filters = ['All', 'Has Dues', 'Settled'];

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: AppSpacing.lg,
        title: const CustomText.title('Customers & Ledger'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_customers',
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () =>
            Navigator.of(context).pushNamed(AppRoutes.customerForm),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Customer'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: CustomTextFormField(
              controller: _searchController,
              hintText: 'Search by name or phone...',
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
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm + 2,
            ),
            child: Row(
              children: filters.map((f) {
                final selected = cubit.filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: selected,
                    selectedColor: AppColors.primaryLight,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: selected
                          ? AppColors.primaryDark
                          : AppColors.textSecondary,
                    ),
                    onSelected: (_) => cubit.setFilter(f),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: BlocBuilder<CustomersCubit, CustomersState>(
              builder: (context, state) {
                return switch (state) {
                  CustomersInitial() || CustomersLoading() =>
                    const LoadingShimmerList(itemCount: 6, itemHeight: 78),
                  CustomersError(:final message) => RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: ErrorStateView(
                        message: message,
                        onRetry: () => cubit.load(),
                      ),
                    ),
                  CustomersEmpty(:final hasFilters) => RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: EmptyStateView(
                        icon: Icons.people_outline_rounded,
                        title: hasFilters
                            ? 'No matching customers'
                            : 'No customers yet',
                        subtitle: hasFilters
                            ? 'Try clearing your search or filter.'
                            : 'Add shops and buyers to track orders and udhaar dues.',
                        actionLabel:
                            hasFilters ? 'Clear Filters' : 'Add Customer',
                        onAction: hasFilters
                            ? () {
                                _searchController.clear();
                                cubit.clearFilters();
                                setState(() {});
                              }
                            : () => Navigator.of(context)
                                .pushNamed(AppRoutes.customerForm),
                      ),
                    ),
                  CustomersLoaded(:final customers) => RefreshIndicator(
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
                        itemCount: customers.length,
                        itemBuilder: (_, index) {
                          final customer = customers[index];
                          return CustomerCard(
                            customer: customer,
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.customerLedger,
                              arguments: customer.id,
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
