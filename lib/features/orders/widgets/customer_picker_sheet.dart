import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../customers/models/customer_model.dart';

Future<CustomerModel?> showCustomerPickerSheet(
  BuildContext context, {
  required List<CustomerModel> customers,
  required VoidCallback onAddCustomer,
}) {
  return showModalBottomSheet<CustomerModel>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _CustomerPickerSheet(
      customers: customers,
      onAddCustomer: onAddCustomer,
    ),
  );
}

class _CustomerPickerSheet extends StatefulWidget {
  const _CustomerPickerSheet({
    required this.customers,
    required this.onAddCustomer,
  });

  final List<CustomerModel> customers;
  final VoidCallback onAddCustomer;

  @override
  State<_CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends State<_CustomerPickerSheet> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.customers.where((c) {
      if (query.isEmpty) return true;
      return c.name.toLowerCase().contains(query) ||
          c.phone.toLowerCase().contains(query);
    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (_, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CustomText.title('Select Customer'),
                  CustomButton.text(
                    text: '+ Add New',
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onAddCustomer();
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              CustomTextFormField(
                controller: _searchController,
                hintText: 'Search name or phone...',
                prefixIcon: const Icon(Icons.search_rounded),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyStateView(
                        icon: Icons.person_search_outlined,
                        title: 'No customers found',
                        subtitle: 'Add a new customer using the button above.',
                      )
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: filtered.length,
                        itemBuilder: (_, index) {
                          final c = filtered[index];
                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primaryLight,
                              child: CustomText(
                                c.name.isNotEmpty
                                    ? c.name[0].toUpperCase()
                                    : 'C',
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            title: CustomText(
                              c.name,
                              fontWeight: FontWeight.w600,
                            ),
                            subtitle: CustomText.caption(c.phone),
                            trailing: c.hasDue
                                ? CustomText.caption(
                                    '${Formatters.currency(c.currentDue)} Due',
                                    color: AppColors.warning,
                                    fontWeight: FontWeight.w600,
                                  )
                                : null,
                            onTap: () => Navigator.of(context).pop(c),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
