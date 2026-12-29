import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/product_model.dart';
import '../repositories/category_repository.dart';
import '../view_models/product_form_cubit.dart';
import '../widgets/manage_categories_sheet.dart';

class ProductFormView extends StatefulWidget {
  const ProductFormView({super.key, this.existing});

  final ProductModel? existing;

  @override
  State<ProductFormView> createState() => _ProductFormViewState();
}

class _ProductFormViewState extends State<ProductFormView> {
  final _formKey = GlobalKey<FormState>();
  final _categoryRepo = ApiCategoryRepository();
  late final TextEditingController _nameController;
  late final TextEditingController _skuController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _thresholdController;
  late final TextEditingController _descController;
  List<String> _categories = [...AppStrings.productCategories];
  bool _loadingCategories = true;
  late String _category;
  String? _imageLabel;

  bool get isEditing => widget.existing != null;

  static const _mockPhotos = [
    'product_pack_front.jpg',
    'shelf_display_shot.jpg',
    'wholesale_carton.png',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _nameController = TextEditingController(text: p?.name ?? '');
    _skuController = TextEditingController(text: p?.sku ?? '');
    _priceController = TextEditingController(
      text: p != null ? p.price.round().toString() : '',
    );
    _stockController = TextEditingController(
      text: p != null ? p.stockQty.toString() : '0',
    );
    _thresholdController = TextEditingController(
      text: p != null ? p.lowStockThreshold.toString() : '5',
    );
    _descController = TextEditingController(text: p?.description ?? '');
    _category = p?.category ?? _categories.first;
    if (!_categories.contains(_category)) {
      _categories = [..._categories, _category];
    }
    _imageLabel = p?.imageLabel;
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final fetched = await _categoryRepo.getCategories();
      if (!mounted) return;
      final names = fetched.map((c) => c.name).toList();
      if (names.isNotEmpty) {
        if (!names.contains(_category) && widget.existing != null) {
          names.add(_category);
        } else if (!names.contains(_category)) {
          _category = names.first;
        }
        setState(() {
          _categories = names;
          _loadingCategories = false;
        });
        return;
      }
    } catch (_) {
      // Keep fallback categories if API is temporarily unreachable.
    }
    if (mounted) setState(() => _loadingCategories = false);
  }

  Future<void> _quickAddCategory() async {
    final name = await showCategoryNameDialog(context);
    if (name == null || name.isEmpty || !mounted) return;

    try {
      final created = await _categoryRepo.createCategory(name);
      if (!mounted) return;
      setState(() {
        final next = [..._categories];
        if (!next.any((c) => c.toLowerCase() == created.name.toLowerCase())) {
          next.add(created.name);
          next.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        }
        _categories = next;
        _category = created.name;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Category "${created.name}" added and selected.'),
          backgroundColor: AppColors.success,
        ),
      );
    } on AppException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _thresholdController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _pickMockPhoto() {
    final nextIndex = _imageLabel == null
        ? 0
        : (_mockPhotos.indexOf(_imageLabel!) + 1) % _mockPhotos.length;
    setState(() => _imageLabel = _mockPhotos[nextIndex]);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ProductFormCubit>().save(
          existing: widget.existing,
          name: _nameController.text,
          sku: _skuController.text,
          category: _category,
          price: double.parse(_priceController.text.trim()),
          stockQty: int.parse(_stockController.text.trim()),
          lowStockThreshold: int.parse(_thresholdController.text.trim()),
          description: _descController.text,
          imageLabel: _imageLabel,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductFormCubit, ProductFormState>(
      listener: (context, state) {
        if (state is ProductFormError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        } else if (state is ProductFormSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.of(context).pop(state.product);
        }
      },
      builder: (context, state) {
        final isSubmitting = state is ProductFormSubmitting;
        return Scaffold(
          appBar: AppBar(
            title: CustomText.title(isEditing ? 'Edit Product' : 'Add Product'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCard(
                    onTap: _pickMockPhoto,
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.add_a_photo_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                _imageLabel ?? 'Tap to attach mock photo',
                                fontWeight: FontWeight.w600,
                              ),
                              const CustomText.caption(
                                'Demo photo picker (cycles sample thumbnails)',
                              ),
                            ],
                          ),
                        ),
                        if (_imageLabel != null)
                          IconButton(
                            onPressed: () => setState(() => _imageLabel = null),
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CustomTextFormField(
                    controller: _nameController,
                    headerLabel: 'Product Name',
                    hintText: 'e.g. Basmati Rice 5kg',
                    textCapitalization: TextCapitalization.words,
                    validator: (v) =>
                        Validators.required(v, label: 'Product name'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomTextFormField(
                    controller: _skuController,
                    headerLabel: 'SKU (Unique)',
                    hintText: 'e.g. GRC-010',
                    textCapitalization: TextCapitalization.characters,
                    validator: (v) => Validators.required(v, label: 'SKU'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CustomText(
                        'Category',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      TextButton.icon(
                        onPressed: isSubmitting ? null : _quickAddCategory,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text(
                          'New Category',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  DropdownButtonFormField<String>(
                    key: ValueKey('cat_${_category}_${_categories.length}'),
                    initialValue: _category,
                    decoration: InputDecoration(
                      suffixIcon: _loadingCategories
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : null,
                    ),
                    items: _categories
                        .map(
                          (cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextFormField(
                          controller: _priceController,
                          headerLabel: 'Price (Rs.)',
                          hintText: 'e.g. 560',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (v) =>
                              Validators.positiveNumber(v, label: 'Price'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: CustomTextFormField(
                          controller: _thresholdController,
                          headerLabel: 'Low Stock Alert',
                          hintText: 'e.g. 5',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (v) => Validators.nonNegativeInt(
                            v,
                            label: 'Threshold',
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!isEditing) ...[
                    const SizedBox(height: AppSpacing.md),
                    CustomTextFormField(
                      controller: _stockController,
                      headerLabel: 'Opening Stock Quantity',
                      hintText: '0',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) =>
                          Validators.nonNegativeInt(v, label: 'Stock'),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  CustomTextFormField(
                    controller: _descController,
                    headerLabel: 'Description (optional)',
                    hintText: 'Short product note...',
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  CustomButton(
                    text: isEditing ? 'Save Changes' : 'Create Product',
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
