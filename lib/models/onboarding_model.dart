import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class OnboardingModel extends Equatable {
  const OnboardingModel({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  List<Object?> get props => [title, subtitle, icon];
}
