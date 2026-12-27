import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerflow/core/constants/app_strings.dart';
import 'package:ledgerflow/main.dart';

void main() {
  testWidgets('App launches on splash and navigates to onboarding',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LedgerFlowApp());

    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.splashTagline), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.onboardingOneTitle), findsOneWidget);
  });
}
