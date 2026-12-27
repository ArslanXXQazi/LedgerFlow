import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../models/onboarding_model.dart';
import 'widgets/onboarding_page_content.dart';

class OnboardingThirdView extends StatelessWidget {
  const OnboardingThirdView({super.key});

  static const _item = OnboardingModel(
    title: AppStrings.onboardingThreeTitle,
    subtitle: AppStrings.onboardingThreeSubtitle,
    icon: Icons.verified_user_rounded,
  );

  @override
  Widget build(BuildContext context) {
    return const OnboardingPageContent(item: _item);
  }
}
