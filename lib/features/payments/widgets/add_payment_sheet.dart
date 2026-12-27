import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../orders/models/order_model.dart';
import '../models/payment_model.dart';
import '../view_models/add_payment_cubit.dart';

Future<bool> showAddPaymentSheet(
  BuildContext context, {
  required OrderModel order,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => BlocProvider(
      create: (_) => AddPaymentCubit(),
      child: _AddPaymentSheet(order: order),
    ),
  );
  return result ?? false;
}

class _AddPaymentSheet extends StatefulWidget {
  const _AddPaymentSheet({required this.order});

  final OrderModel order;

  @override
  State<_AddPaymentSheet> createState() => _AddPaymentSheetState();
}

class _AddPaymentSheetState extends State<_AddPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _refController = TextEditingController();
  final _noteController = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;
  String? _receiptLabel;

  static const _sampleReceipts = [
    'cash_slip_photo.jpg',
    'bank_transfer_ss.png',
    'easypaisa_receipt.png',
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _refController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _pickMockReceipt() {
    final idx = _receiptLabel == null
        ? 0
        : (_sampleReceipts.indexOf(_receiptLabel!) + 1) %
            _sampleReceipts.length;
    setState(() => _receiptLabel = _sampleReceipts[idx]);
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.order.dueAmount;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return BlocConsumer<AddPaymentCubit, AddPaymentState>(
      listener: (context, state) {
        if (state is AddPaymentError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        } else if (state is AddPaymentSuccess) {
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        final isSubmitting = state is AddPaymentSubmitting;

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
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CustomText.title('Add Payment • ${widget.order.orderNo}'),
                  const SizedBox(height: 4),
                  CustomText.caption(widget.order.customerName),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.warningLight,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const CustomText.caption(
                                'Remaining Due',
                                color: AppColors.warning,
                              ),
                              CustomText(
                                Formatters.currency(remaining),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.warning,
                              ),
                            ],
                          ),
                        ),
                        ActionChip(
                          label: const Text('Pay Full'),
                          backgroundColor: AppColors.surface,
                          labelStyle: const TextStyle(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w600,
                          ),
                          onPressed: () {
                            _amountController.text =
                                remaining.round().toString();
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CustomTextFormField(
                    controller: _amountController,
                    headerLabel: 'Amount (Rs.)',
                    hintText: 'Enter payment amount',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    prefixIcon: const Icon(Icons.payments_outlined),
                    validator: (value) {
                      final err =
                          Validators.positiveNumber(value, label: 'Amount');
                      if (err != null) return err;
                      final amount = double.parse(value!.trim());
                      if (amount > remaining) {
                        return 'Cannot exceed remaining due (${Formatters.currency(remaining)})';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const CustomText(
                    'Payment Method',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: PaymentMethod.values.map((m) {
                      final selected = _method == m;
                      return ChoiceChip(
                        label: Text(m.label),
                        selected: selected,
                        selectedColor: AppColors.primaryLight,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                        ),
                        onSelected: (_) => setState(() => _method = m),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextFormField(
                    controller: _refController,
                    headerLabel: 'Transaction Reference (optional)',
                    hintText: 'e.g. EP-554192, HBL-882411',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    onTap: _pickMockReceipt,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.receipt_outlined,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm + 2),
                        Expanded(
                          child: CustomText(
                            _receiptLabel ?? 'Attach receipt slip (demo picker)',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: _receiptLabel != null
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                        if (_receiptLabel != null)
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () =>
                                setState(() => _receiptLabel = null),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextFormField(
                    controller: _noteController,
                    headerLabel: 'Note (optional)',
                    hintText: 'Optional payment remarks...',
                    maxLines: 2,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  CustomButton(
                    text: 'Record Payment',
                    isLoading: isSubmitting,
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      context.read<AddPaymentCubit>().submit(
                            orderId: widget.order.id,
                            amount: double.parse(_amountController.text.trim()),
                            method: _method,
                            referenceNo: _refController.text,
                            receiptLabel: _receiptLabel,
                            note: _noteController.text,
                          );
                    },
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
