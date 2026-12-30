import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/utility_bill_data.dart';
import 'package:moke1/models/utility_bill.dart';
import 'package:moke1/screens/payment_calendar_screen.dart';
import 'package:moke1/screens/utility_bill_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('UtilityBillList unit tests', () {
    test('calculates totals, counts, and monthly grouping accurately', () {
      final bills = UtilityBillData.sampleBills();

      expect(bills.length, 6);
      expect(bills.totalAmount, 8508);
      expect(bills.paidAmount, 4879);
      expect(bills.unpaidAmount, 3629);
      expect(bills.pendingCount, 1);
      expect(bills.overdueCount, 1);
      expect(bills.paidCount, 4);

      final grouped = bills.groupedByMonth();
      expect(grouped.keys.length, 2);
      expect(grouped[DateTime(2026, 12, 1)]?.length, 4);
      expect(grouped[DateTime(2026, 11, 1)]?.length, 2);
    });

    test('copyWith clears paidDate when reverting to pending', () {
      final paidBill = UtilityBillData.sampleBills()[1];
      expect(paidBill.paidDate, isNotNull);

      final reverted = paidBill.copyWith(
        status: BillPaymentStatus.pending,
        clearPaidDate: true,
      );
      expect(reverted.status, BillPaymentStatus.pending);
      expect(reverted.paidDate, isNull);
      expect(UtilityType.gas.label, 'Gas');
      expect(BillPaymentStatus.overdue.label, 'Overdue');
    });
  });

  group('UtilityBillTrackerScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: UtilityBillTrackerScreen(
          initialBills: UtilityBillData.sampleBills(),
        ),
      );
    }

    testWidgets(
      'renders summary totals, utility types, and monthly bill history',
      (WidgetTester tester) async {
        await tester.pumpWidget(wrapScreen());

        expect(find.text('Utility Bill Tracker'), findsOneWidget);
        expect(find.text('₹8,508'), findsOneWidget);
        expect(find.text('₹4,879'), findsOneWidget);
        expect(find.text('₹3,629'), findsOneWidget);

        expect(find.text('December 2026'), findsOneWidget);
        expect(find.text('Gas • Indane Piped Gas'), findsOneWidget);
        expect(find.text('Water • Metro Water Board'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Electricity • BESCOM Power'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Electricity • BESCOM Power'), findsWidgets);

        await tester.scrollUntilVisible(
          find.text('November 2026'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('November 2026'), findsOneWidget);
      },
    );

    testWidgets('filters bills by utility type and payment status', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('bill_type_internet')));
      await tester.pumpAndSettle();

      expect(find.text('Internet • ACT Fibernet'), findsWidgets);
      expect(find.text('Water • Metro Water Board'), findsNothing);

      await tester.tap(find.byKey(const Key('bill_type_all')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('bill_status_overdue')));
      await tester.pumpAndSettle();

      expect(find.text('Electricity • BESCOM Power'), findsOneWidget);
      expect(find.text('Internet • ACT Fibernet'), findsNothing);
    });

    testWidgets('toggles unpaid bill to paid and updates summary totals', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final toggleElec = find.byKey(const Key('toggle_bill_paid_bill_elec_dec'));
      await tester.scrollUntilVisible(
        toggleElec,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(toggleElec);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('₹7,329'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('₹7,329'), findsOneWidget);
      expect(find.text('₹1,179'), findsWidgets);
    });

    testWidgets('validates and adds a new utility bill', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('add_utility_bill_fab')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('save_bill_button')));
      await tester.pumpAndSettle();

      expect(find.text('Enter a provider name.'), findsOneWidget);
      expect(find.text('Enter a valid bill amount.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('bill_provider_field')),
        'Airtel Fiber',
      );
      await tester.enterText(
        find.byKey(const Key('bill_amount_field')),
        '1000',
      );
      await tester.enterText(
        find.byKey(const Key('bill_units_field')),
        '200 Mbps',
      );
      await tester.tap(find.byKey(const Key('save_bill_button')));
      await tester.pumpAndSettle();

      expect(find.text('Electricity • Airtel Fiber'), findsOneWidget);
      expect(find.text('₹9,508'), findsOneWidget);
    });
  });

  testWidgets('PaymentCalendarScreen opens Utility Bill Tracker from AppBar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AgreementTheme.light,
        home: PaymentCalendarScreen(
          referenceDate: DateTime(2026, 12, 30),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open_utility_bills_button')));
    await tester.pumpAndSettle();

    expect(find.text('Utility Bill Tracker'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
  });
}
