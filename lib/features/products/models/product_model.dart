import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  const ProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.price,
    required this.stockQty,
    required this.lowStockThreshold,
    this.isActive = true,
    this.iconName = 'inventory_2',
    this.colorHex = 0xFF0F766E,
    this.imageLabel,
    this.description = '',
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String sku;
  final String category;
  final double price;
  final int stockQty;
  final int lowStockThreshold;
  final bool isActive;
  final String iconName;
  final int colorHex;
  final String? imageLabel;
  final String description;
  final DateTime updatedAt;

  bool get isOutOfStock => stockQty <= 0;
  bool get isLowStock => stockQty > 0 && stockQty <= lowStockThreshold;
  bool get needsAlert => stockQty <= lowStockThreshold;

  ProductModel copyWith({
    String? id,
    String? name,
    String? sku,
    String? category,
    double? price,
    int? stockQty,
    int? lowStockThreshold,
    bool? isActive,
    String? iconName,
    int? colorHex,
    String? imageLabel,
    String? description,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      price: price ?? this.price,
      stockQty: stockQty ?? this.stockQty,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      isActive: isActive ?? this.isActive,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      imageLabel: imageLabel ?? this.imageLabel,
      description: description ?? this.description,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      category: json['category'] as String? ?? 'Grocery',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      stockQty: (json['stock_qty'] as num?)?.toInt() ?? 0,
      lowStockThreshold: (json['low_stock_threshold'] as num?)?.toInt() ?? 5,
      isActive: json['is_active'] as bool? ?? true,
      iconName: json['icon_name'] as String? ?? 'inventory_2',
      colorHex: (json['color_hex'] as num?)?.toInt() ?? 0xFF0F766E,
      imageLabel: json['image_label'] as String?,
      description: json['description'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'category': category,
      'price': price,
      'stock_qty': stockQty,
      'low_stock_threshold': lowStockThreshold,
      'is_active': isActive,
      'icon_name': iconName,
      'color_hex': colorHex,
      'image_label': imageLabel,
      'description': description,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        sku,
        category,
        price,
        stockQty,
        lowStockThreshold,
        isActive,
        iconName,
        colorHex,
        imageLabel,
        description,
        updatedAt,
      ];
}
