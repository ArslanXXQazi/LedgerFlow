import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../view_models/audit_logs_cubit.dart';
import '../widgets/audit_log_tile.dart';

class AuditLogsView extends StatefulWidget {
  const AuditLogsView({super.key});

  @override
  State<AuditLogsView> createState() => _AuditLogsViewState();
}

class _AuditLogsViewState extends State<AuditLogsView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<AuditLogsCubit>();
    const types = [
      'All',
      'Order',
      'Product',
      'Category',
      'Payment',
      'Customer',
      'Staff',
      'Auth',
    ];

    return Scaffold(
      appBar: AppBar(title: const CustomText.title('Audit Logs')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: CustomTextFormField(
              controller: _searchController,
              hintText: 'Search action, summary, or user...',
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
              onChanged: (v) {
                setState(() {});
                cubit.setSearch(v);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              scrollDirection: Axis.horizontal,
              itemCount: types.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, index) {
                final t = types[index];
                final selected = cubit.entityType == t;
                return ChoiceChip(
                  label: Text(t),
                  selected: selected,
                  selectedColor: AppColors.primaryLight,
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: selected
                        ? AppColors.primaryDark
                        : AppColors.textSecondary,
                  ),
                  onSelected: (_) => cubit.setEntityType(t),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            child: BlocBuilder<AuditLogsCubit, AuditLogsState>(
              builder: (context, state) {
                return switch (state) {
                  AuditLogsInitial() || AuditLogsLoading() =>
                    const LoadingShimmerList(itemCount: 6, itemHeight: 88),
                  AuditLogsError(:final message) => RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: ErrorStateView(
                        message: message,
                        onRetry: () => cubit.load(),
                      ),
                    ),
                  AuditLogsEmpty(:final hasFilters) => RefreshIndicator(
                      onRefresh: () => cubit.load(),
                      child: EmptyStateView(
                        icon: Icons.history_rounded,
                        title: hasFilters
                            ? 'No matching logs'
                            : 'No audit events yet',
                        subtitle: hasFilters
                            ? 'Try clearing your filter chips or search text.'
                            : 'Every order, payment, and stock action is recorded here.',
                        actionLabel: hasFilters ? 'Clear Filters' : null,
                        onAction: hasFilters
                            ? () {
                                _searchController.clear();
                                cubit.clearFilters();
                                setState(() {});
                              }
                            : null,
                      ),
                    ),
                  AuditLogsLoaded(:final logs) => RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => cubit.load(),
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: logs.length,
                        itemBuilder: (_, index) =>
                            AuditLogTile(log: logs[index]),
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
