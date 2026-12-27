import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/product_model.dart';
import '../repositories/product_repository.dart';

class RestockAdjustResult {
  const RestockAdjustResult({
    required this.mode,
    required this.quantity,
    required this.note,
  });

  final StockAdjustMode mode;
  final int quantity;
  final String note;
}

Future<RestockAdjustResult?> showRestockAdjustSheet(
  BuildContext context, {
  required ProductModel product,
}) {
  return showModalBottomSheet<RestockAdjustResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _RestockAdjustSheet(product: product),
  );
}

class _RestockAdjustSheet extends StatefulWidget {
  const _RestockAdjustSheet({required this.product});

  final ProductModel product;

  @override
  State<_RestockAdjustSheet> createState() => _RestockAdjustSheetState();
}

class _RestockAdjustSheetState extends State<_RestockAdjustSheet> {
  final _formKey = GlobalKey<FormState>();
  final _qtyController = TextEditingController();
  final _noteController = TextEditingController();
  StockAdjustMode _mode = StockAdjustMode.restock;

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int? get _previewQty {
    final parsed = int.tryParse(_qtyController.text.trim());
    if (parsed == null) return null;
    return switch (_mode) {
      StockAdjustMode.restock => widget.product.stockQty + parsed,
      StockAdjustMode.remove => widget.product.stockQty - parsed,
      StockAdjustMode.setExact => parsed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final preview = _previewQty;
    final invalidNegative = preview != null && preview < 0;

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
              const CustomText.title('Restock / Adjust Stock'),
              const SizedBox(height: 4),
              CustomText.caption(
                '${widget.product.name} • Current stock: ${widget.product.stockQty} pcs',
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  ChoiceChip(
                    label: const Text('Restock +'),
                    selected: _mode == StockAdjustMode.restock,
                    onSelected: (_) =>
                        setState(() => _mode = StockAdjustMode.restock),
                  ),
                  ChoiceChip(
                    label: const Text('Remove -'),
                    selected: _mode == StockAdjustMode.remove,
                    onSelected: (_) =>
                        setState(() => _mode = StockAdjustMode.remove),
                  ),
                  ChoiceChip(
                    label: const Text('Set Exact'),
                    selected: _mode == StockAdjustMode.setExact,
                    onSelected: (_) =>
                        setState(() => _mode = StockAdjustMode.setExact),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              CustomTextFormField(
                controller: _qtyController,
                headerLabel: _mode == StockAdjustMode.setExact
                    ? 'Exact New Stock Quantity'
                    : 'Quantity',
                hintText: 'Enter units',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(() {}),
                validator: (value) {
                  if (_mode == StockAdjustMode.setExact) {
                    return Validators.nonNegativeInt(value, label: 'Stock');
                  }
                  final err = Validators.positiveInt(value, label: 'Quantity');
                  if (err != null) return err;
                  final parsed = int.parse(value!.trim());
                  if (_mode == StockAdjustMode.remove &&
                      widget.product.stockQty - parsed < 0) {
                    return 'Cannot go below 0 (available: ${widget.product.stockQty})';
                  }
                  return null;
                },
              ),
              if (preview != null) ...[
                const SizedBox(height: AppSpacing.sm),
                CustomText.caption(
                  invalidNegative
                      ? 'Resulting stock cannot be negative ($preview)'
                      : 'New stock will be: $preview pcs',
                  color: invalidNegative ? AppColors.error : AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              CustomTextFormField(
                controller: _noteController,
                headerLabel: 'Note (optional)',
                hintText: 'e.g. Supplier delivery, damaged goods...',
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.xl),
              CustomButton(
                text: 'Apply Stock Update',
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  Navigator.of(context).pop(
                    RestockAdjustResult(
                      mode: _mode,
                      quantity: int.parse(_qtyController.text.trim()),
                      note: _noteController.text.trim(),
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
