import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/order_model.dart';

Future<String?> showCancelOrderDialog(
  BuildContext context, {
  required OrderModel order,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _CancelOrderDialog(order: order),
  );
}

class _CancelOrderDialog extends StatefulWidget {
  const _CancelOrderDialog({required this.order});

  final OrderModel order;

  @override
  State<_CancelOrderDialog> createState() => _CancelOrderDialogState();
}

class _CancelOrderDialogState extends State<_CancelOrderDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: CustomText.title('Cancel ${widget.order.orderNo}?'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CustomText.subtitle(
                'All ordered item quantities will be restored to stock automatically.',
                fontSize: 13.5,
              ),
              if (widget.order.paidAmount > 0) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm + 2),
                  decoration: BoxDecoration(
                    color: AppColors.errorLight,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: CustomText.caption(
                    'Note: ${Formatters.currency(widget.order.paidAmount)} was already paid. Cancelling will flag this order for Refund / Credit Review.',
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              CustomTextFormField(
                controller: _reasonController,
                headerLabel: 'Cancellation Reason',
                hintText: 'e.g. Customer changed order...',
                maxLines: 2,
                validator: (v) =>
                    Validators.required(v, label: 'Cancellation reason'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        CustomButton.text(
          text: 'Keep Order',
          foregroundColor: AppColors.textSecondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        CustomButton(
          text: 'Cancel Order',
          isFullWidth: false,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          backgroundColor: AppColors.error,
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.of(context).pop(_reasonController.text.trim());
          },
        ),
      ],
    );
  }
}
