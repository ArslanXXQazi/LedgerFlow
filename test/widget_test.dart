import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerflow/core/constants/app_strings.dart';
import 'package:ledgerflow/features/onboarding/repositories/onboarding_repository.dart';
import 'package:ledgerflow/main.dart';
import 'package:ledgerflow/models/onboarding_model.dart';
import 'package:ledgerflow/view_models/onboarding/onboarding_cubit.dart';
import 'package:ledgerflow/views/onboarding/onboarding_view.dart';

class _FakeOnboardingRepository implements OnboardingRepository {
  @override
  Future<List<OnboardingModel>> getOnboardingSlides() async {
    return [
      OnboardingModel.fromJson(const {
        'id': 'ob_1',
        'order': 1,
        'title': 'Manage Orders & Stock',
        'subtitle': 'Create shop orders in seconds.',
        'icon_key': 'receipt_long',
      }),
      OnboardingModel.fromJson(const {
        'id': 'ob_2',
        'order': 2,
        'title': 'Track Dues & Payments',
        'subtitle': 'Record payments cleanly.',
        'icon_key': 'insights',
      }),
    ];
  }
}

void main() {
  testWidgets('App launches on splash screen and navigates to onboarding',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LedgerFlowApp());

    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.splashTagline), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingView), findsOneWidget);
  });

  testWidgets('OnboardingView renders slides fetched from repository',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) => OnboardingCubit(
            repository: _FakeOnboardingRepository(),
          )..loadSlides(),
          child: const OnboardingView(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Manage Orders & Stock'), findsOneWidget);
    expect(find.text('Create shop orders in seconds.'), findsOneWidget);

    await tester.tap(find.text(AppStrings.next));
    await tester.pumpAndSettle();

    expect(find.text('Track Dues & Payments'), findsOneWidget);
    expect(find.text(AppStrings.getStarted), findsOneWidget);
  });
}
