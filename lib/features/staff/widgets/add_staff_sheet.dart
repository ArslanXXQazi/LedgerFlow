import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_widgets.dart';

class NewStaffPayload {
  const NewStaffPayload({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
  });

  final String fullName;
  final String email;
  final String phone;
  final String password;
}

Future<NewStaffPayload?> showAddStaffSheet(BuildContext context) {
  return showModalBottomSheet<NewStaffPayload>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _AddStaffSheet(),
  );
}

class _AddStaffSheet extends StatefulWidget {
  const _AddStaffSheet();

  @override
  State<_AddStaffSheet> createState() => _AddStaffSheetState();
}

class _AddStaffSheetState extends State<_AddStaffSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController(text: '123456');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xl + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CustomText.title('Add Staff Member'),
              const SizedBox(height: 4),
              const CustomText.caption(
                'New accounts are assigned the STAFF role by default.',
              ),
              const SizedBox(height: AppSpacing.lg),
              CustomTextFormField(
                controller: _nameController,
                headerLabel: 'Full Name',
                hintText: 'e.g. Kamran Ali',
                textCapitalization: TextCapitalization.words,
                validator: (v) => Validators.required(v, label: 'Full name'),
              ),
              const SizedBox(height: AppSpacing.md),
              CustomTextFormField(
                controller: _emailController,
                headerLabel: 'Email',
                hintText: 'staff2@ledgerflow.app',
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: AppSpacing.md),
              CustomTextFormField(
                controller: _phoneController,
                headerLabel: 'Phone',
                hintText: '0300-1234567',
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              const SizedBox(height: AppSpacing.md),
              CustomTextFormField(
                controller: _passwordController,
                headerLabel: 'Temporary Password',
                obscureText: true,
                validator: Validators.password,
              ),
              const SizedBox(height: AppSpacing.xl),
              CustomButton(
                text: 'Create Staff Account',
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  Navigator.of(context).pop(
                    NewStaffPayload(
                      fullName: _nameController.text.trim(),
                      email: _emailController.text.trim(),
                      phone: _phoneController.text.trim(),
                      password: _passwordController.text,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
