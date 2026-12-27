import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerflow/core/widgets/custom_widgets.dart';

void main() {
  testWidgets('CustomText renders with overrides', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CustomText.heading(
            'LedgerFlow',
            color: Colors.red,
            maxLines: 1,
          ),
        ),
      ),
    );

    final textWidget = tester.widget<Text>(find.text('LedgerFlow'));
    expect(textWidget.style?.fontSize, 24);
    expect(textWidget.style?.fontWeight, FontWeight.w600);
    expect(textWidget.style?.color, Colors.red);
    expect(textWidget.maxLines, 1);
  });

  testWidgets('CustomTextFormField renders header label and validates input',
      (tester) async {
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: CustomTextFormField(
              headerLabel: 'Email',
              hintText: 'Enter email',
              validator: (value) =>
                  (value == null || value.isEmpty) ? 'Required' : null,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Enter email'), findsOneWidget);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('CustomButton handles tap, loading, and outlined variant',
      (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              CustomButton(
                text: 'Submit',
                onPressed: () => tapped = true,
              ),
              CustomButton(
                text: 'Saving',
                isLoading: true,
                onPressed: () {},
              ),
              CustomButton.outlined(
                text: 'Cancel',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Submit'));
    expect(tapped, isTrue);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });
}
