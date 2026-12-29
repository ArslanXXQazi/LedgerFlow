import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/category_model.dart';
import '../repositories/category_repository.dart';

Future<String?> showCategoryNameDialog(
  BuildContext context, {
  String title = 'New Category',
  String confirmLabel = 'Add',
  String initialValue = '',
  String? helperText,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _CategoryNameDialog(
      title: title,
      confirmLabel: confirmLabel,
      initialValue: initialValue,
      helperText: helperText,
    ),
  );
}

class _CategoryNameDialog extends StatefulWidget {
  const _CategoryNameDialog({
    required this.title,
    required this.confirmLabel,
    required this.initialValue,
    this.helperText,
  });

  final String title;
  final String confirmLabel;
  final String initialValue;
  final String? helperText;

  @override
  State<_CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<_CategoryNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextFormField(
              controller: _controller,
              hintText: 'e.g. Bakery, Frozen, Stationery',
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                final trimmed = (v ?? '').trim();
                if (trimmed.length < 2 || trimmed.length > 40) {
                  return 'Name must be 2 to 40 characters.';
                }
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
            if (widget.helperText != null) ...[
              const SizedBox(height: AppSpacing.sm),
              CustomText.caption(widget.helperText!),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

Future<void> showManageCategoriesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _ManageCategoriesSheet(),
  );
}

class _ManageCategoriesSheet extends StatefulWidget {
  const _ManageCategoriesSheet();

  @override
  State<_ManageCategoriesSheet> createState() => _ManageCategoriesSheetState();
}

class _ManageCategoriesSheetState extends State<_ManageCategoriesSheet> {
  final _repo = ApiCategoryRepository();
  final _addController = TextEditingController();

  List<CategoryModel> _categories = const [];
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _addController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _repo.getCategories();
      if (!mounted) return;
      setState(() {
        _categories = list;
        _loading = false;
      });
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load categories.';
        _loading = false;
      });
    }
  }

  Future<void> _addCategory() async {
    final name = _addController.text.trim();
    if (name.length < 2 || name.length > 40) {
      _showSnack('Category name must be 2 to 40 characters.', isError: true);
      return;
    }
    setState(() => _submitting = true);
    try {
      await _repo.createCategory(name);
      _addController.clear();
      _showSnack('Category "$name" added.');
      await _load();
    } on AppException catch (e) {
      _showSnack(e.message, isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _renameCategory(CategoryModel category) async {
    final newName = await showCategoryNameDialog(
      context,
      title: 'Rename Category',
      confirmLabel: 'Save',
      initialValue: category.name,
      helperText: category.productCount > 0
          ? 'Renaming updates ${category.productCount} linked product(s) automatically.'
          : null,
    );

    if (newName == null ||
        newName.isEmpty ||
        newName == category.name ||
        !mounted) {
      return;
    }

    setState(() => _submitting = true);
    try {
      await _repo.updateCategory(id: category.id, name: newName);
      _showSnack('Renamed "${category.name}" to "$newName".');
      await _load();
    } on AppException catch (e) {
      _showSnack(e.message, isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _deleteCategory(CategoryModel category) async {
    if (category.productCount > 0) {
      _showSnack(
        'Cannot delete "${category.name}" — ${category.productCount} product(s) still use it.',
        isError: true,
      );
      return;
    }
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete Category?',
      message: 'Remove "${category.name}" from your store categories?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _submitting = true);
    try {
      await _repo.deleteCategory(category.id);
      _showSnack('Category "${category.name}" deleted.');
      await _load();
    } on AppException catch (e) {
      _showSnack(e.message, isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.78;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg + bottomInset,
        ),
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
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText.title('Manage Categories'),
                      SizedBox(height: 2),
                      CustomText.caption(
                        'Add, rename, or remove categories for your store',
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomTextFormField(
                    controller: _addController,
                    hintText: 'e.g. Bakery, Frozen, Stationery',
                    textCapitalization: TextCapitalization.words,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 12,
                    ),
                    onFieldSubmitted: (_) {
                      if (!_submitting) _addCategory();
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: _submitting ? null : _addCategory,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: _submitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: _loading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : _error != null
                      ? Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xl,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomText.caption(
                                _error!,
                                color: AppColors.error,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              TextButton.icon(
                                onPressed: _load,
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      : _categories.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.xxl,
                              ),
                              child: Center(
                                child: CustomText.caption(
                                  'No categories yet. Add one above.',
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              itemCount: _categories.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, index) {
                                final cat = _categories[index];
                                final hasProducts = cat.productCount > 0;
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 2,
                                  ),
                                  title: CustomText(
                                    cat.name,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  subtitle: CustomText.caption(
                                    hasProducts
                                        ? '${cat.productCount} product${cat.productCount == 1 ? '' : 's'}'
                                        : 'No products',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Rename',
                                        onPressed: _submitting
                                            ? null
                                            : () => _renameCategory(cat),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 20,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: hasProducts
                                            ? 'In use by products'
                                            : 'Delete',
                                        onPressed: _submitting
                                            ? null
                                            : () => _deleteCategory(cat),
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          size: 20,
                                          color: hasProducts
                                              ? AppColors.border
                                              : AppColors.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
