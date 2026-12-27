import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/customer_model.dart';
import '../view_models/customer_form_cubit.dart';

class CustomerFormView extends StatefulWidget {
  const CustomerFormView({super.key, this.existing});

  final CustomerModel? existing;

  @override
  State<CustomerFormView> createState() => _CustomerFormViewState();
}

class _CustomerFormViewState extends State<CustomerFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _openingController;

  bool get isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _nameController = TextEditingController(text: c?.name ?? '');
    _phoneController = TextEditingController(text: c?.phone ?? '');
    _addressController = TextEditingController(text: c?.address ?? '');
    _openingController = TextEditingController(
      text: c != null ? c.openingBalance.round().toString() : '0',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _openingController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<CustomerFormCubit>().save(
          existing: widget.existing,
          name: _nameController.text,
          phone: _phoneController.text,
          address: _addressController.text,
          openingBalance: double.tryParse(_openingController.text.trim()) ?? 0,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CustomerFormCubit, CustomerFormState>(
      listener: (context, state) {
        if (state is CustomerFormError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        } else if (state is CustomerFormSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.of(context).pop(state.customer);
        }
      },
      builder: (context, state) {
        final isSubmitting = state is CustomerFormSubmitting;

        return Scaffold(
          appBar: AppBar(
            title: CustomText.title(
              isEditing ? 'Edit Customer' : 'Add Customer',
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextFormField(
                    controller: _nameController,
                    headerLabel: 'Shop / Customer Name',
                    hintText: 'e.g. Hamza General Store',
                    textCapitalization: TextCapitalization.words,
                    prefixIcon: const Icon(Icons.storefront_outlined),
                    validator: (v) =>
                        Validators.required(v, label: 'Customer name'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextFormField(
                    controller: _phoneController,
                    headerLabel: 'Phone Number (Unique)',
                    hintText: '0300-1234567',
                    keyboardType: TextInputType.phone,
                    prefixIcon: const Icon(Icons.phone_outlined),
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextFormField(
                    controller: _addressController,
                    headerLabel: 'Address',
                    hintText: 'Shop address / market area',
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    maxLines: 2,
                    validator: (v) => Validators.required(v, label: 'Address'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextFormField(
                    controller: _openingController,
                    headerLabel: 'Opening Balance (Rs.)',
                    hintText: '0',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final numVal = double.tryParse(v.trim());
                      if (numVal == null || numVal < 0) {
                        return 'Opening balance must be 0 or greater';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  CustomButton(
                    text: isEditing ? 'Save Changes' : 'Add Customer',
                    isLoading: isSubmitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
