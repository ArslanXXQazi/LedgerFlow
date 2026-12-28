import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class OnboardingModel extends Equatable {
  const OnboardingModel({
    this.id = '',
    this.order = 0,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.iconKey = 'receipt_long',
  });

  final String id;
  final int order;
  final String title;
  final String subtitle;
  final IconData icon;
  final String iconKey;

  static IconData iconFromKey(String? key) {
    return switch (key?.toLowerCase()) {
      'receipt_long' => Icons.receipt_long_rounded,
      'insights' => Icons.insights_rounded,
      'verified_user' => Icons.verified_user_rounded,
      'wifi_off' => Icons.wifi_off_rounded,
      'star' => Icons.star_rounded,
      'inventory_2' => Icons.inventory_2_rounded,
      'payments' => Icons.payments_rounded,
      _ => Icons.auto_awesome_rounded,
    };
  }

  factory OnboardingModel.fromJson(Map<String, dynamic> json) {
    final key = json['icon_key'] as String? ?? 'receipt_long';
    return OnboardingModel(
      id: json['id'] as String? ?? '',
      order: (json['order'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      iconKey: key,
      icon: iconFromKey(key),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order': order,
      'title': title,
      'subtitle': subtitle,
      'icon_key': iconKey,
    };
  }

  @override
  List<Object?> get props => [id, order, title, subtitle, icon, iconKey];
}
