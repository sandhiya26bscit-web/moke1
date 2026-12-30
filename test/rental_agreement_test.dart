import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/main.dart';

void main() {
  testWidgets('renders rental agreement header, metrics, and all tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    expect(find.text('Rental Agreement'), findsOneWidget);
    expect(find.text('Clauses'), findsOneWidget);
    expect(find.text('Responsibilities'), findsOneWidget);
    expect(find.text('Duration'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);
    expect(find.text('6 clauses'), findsOneWidget);
    expect(find.text('5 duties'), findsOneWidget);
    expect(find.text('0/7 docs ready'), findsOneWidget);
  });

  testWidgets('expands and collapses important clause details', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    expect(find.text('Key points'), findsNothing);
    expect(find.text('Rent & Payment Schedule'), findsOneWidget);

    await tester.tap(find.text('Rent & Payment Schedule').last);
    await tester.pumpAndSettle();

    expect(find.text('Key points'), findsOneWidget);
    expect(
      find.text('Specify exact rent amount and currency'),
      findsOneWidget,
    );

    await tester.tap(find.text('Rent & Payment Schedule').last);
    await tester.pumpAndSettle();

    expect(find.text('Key points'), findsNothing);
  });

  testWidgets('navigates across Responsibilities and Duration tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    await tester.tap(find.text('Responsibilities'));
    await tester.pumpAndSettle();

    expect(find.text('Timely Rent & Utility Payments'), findsOneWidget);
    expect(find.text('Property Care & Cleanliness'), findsOneWidget);

    await tester.tap(find.text('Duration'));
    await tester.pumpAndSettle();

    expect(find.text('Agreement Duration Snapshot'), findsOneWidget);
    expect(
      find.text('11 months (residential) / 12–36 months (long-term)'),
      findsOneWidget,
    );

    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('Standard 11-Month Term'), findsOneWidget);
  });

  testWidgets('tracks and resets documentation checklist progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    await tester.tap(find.text('Documents'));
    await tester.pumpAndSettle();

    expect(find.text('0 of 7 documents checked'), findsOneWidget);
    expect(find.text('Signed Agreement & Stamp Paper'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('1 of 7 documents checked'), findsOneWidget);
    expect(find.text('1/7 docs ready'), findsOneWidget);

    await tester.tap(find.byKey(const Key('reset_docs_button')));
    await tester.pumpAndSettle();

    expect(find.text('0 of 7 documents checked'), findsOneWidget);
    expect(find.text('0/7 docs ready'), findsOneWidget);
  });

  testWidgets('filters items with search and clears query', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    await tester.enterText(
      find.byKey(const Key('agreement_search_field')),
      'Security Deposit',
    );
    await tester.pumpAndSettle();

    expect(find.text('Security Deposit & Refund'), findsOneWidget);
    expect(find.text('Rent & Payment Schedule'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('agreement_search_field')),
      'nonexistent-clause-xyz',
    );
    await tester.pumpAndSettle();

    expect(find.text('No clauses match your search.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('agreement_search_clear')));
    await tester.pumpAndSettle();

    expect(find.text('Rent & Payment Schedule'), findsOneWidget);
  });
}
