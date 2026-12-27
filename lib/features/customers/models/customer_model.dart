import 'package:equatable/equatable.dart';

class CustomerModel extends Equatable {
  const CustomerModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    this.openingBalance = 0,
    this.totalBilled = 0,
    this.totalPaid = 0,
    this.totalOrders = 0,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String phone;
  final String address;
  final double openingBalance;
  final double totalBilled;
  final double totalPaid;
  final int totalOrders;
  final DateTime createdAt;

  /// Dynamically computed balance: Opening + Non-cancelled Orders - Payments.
  double get currentDue => openingBalance + totalBilled - totalPaid;
  bool get hasDue => currentDue > 0;

  CustomerModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? address,
    double? openingBalance,
    double? totalBilled,
    double? totalPaid,
    int? totalOrders,
    DateTime? createdAt,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      openingBalance: openingBalance ?? this.openingBalance,
      totalBilled: totalBilled ?? this.totalBilled,
      totalPaid: totalPaid ?? this.totalPaid,
      totalOrders: totalOrders ?? this.totalOrders,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      openingBalance: (json['opening_balance'] as num?)?.toDouble() ?? 0,
      totalBilled: (json['total_billed'] as num?)?.toDouble() ?? 0,
      totalPaid: (json['total_paid'] as num?)?.toDouble() ?? 0,
      totalOrders: (json['total_orders'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'opening_balance': openingBalance,
      'total_billed': totalBilled,
      'total_paid': totalPaid,
      'total_orders': totalOrders,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        address,
        openingBalance,
        totalBilled,
        totalPaid,
        totalOrders,
        createdAt,
      ];
}
