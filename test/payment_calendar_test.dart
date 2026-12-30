import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/payment_reminder_data.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/payment_reminder.dart';
import 'package:moke1/screens/payment_calendar_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  final referenceDate = DateTime(2026, 12, 30);

  group('RentPaymentList unit tests', () {
    test('computes totals, statuses, reminder dates, and day lookups', () {
      final payments = PaymentReminderData.samplePayments(referenceDate);

      expect(payments.upcomingPayments.length, 2);
      expect(payments.pendingPayments.length, 1);
      expect(payments.paidPayments.length, 2);
      expect(payments.totalPendingAmount, 2500);
      expect(payments.totalPaidAmount, 44000);
      expect(formatPaymentAmount(44000), '₹44,000');

      final maint = payments.pendingPayments.first;
      expect(maint.reminderDate, DateTime(2026, 12, 12));
      expect(payments.paymentsOnDay(DateTime(2026, 12, 15)).length, 1);
      expect(payments.paymentsInMonth(2026, 12).length, 1);
    });
  });

  group('PaymentCalendarScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: PaymentCalendarScreen(
          initialPayments: PaymentReminderData.samplePayments(referenceDate),
          referenceDate: referenceDate,
        ),
      );
    }

    testWidgets('renders calendar month, summary totals, and payment cards', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      expect(find.text('Payment Calendar'), findsOneWidget);
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('₹2,500'), findsWidgets);
      expect(find.text('₹44,000'), findsOneWidget);
      expect(find.text('Upcoming'), findsWidgets);
      expect(find.text('Pending'), findsWidgets);
      expect(find.text('Paid'), findsWidgets);
    });

    testWidgets('navigates between previous and next months', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('calendar_next_month')));
      await tester.pumpAndSettle();
      expect(find.text('January 2027'), findsOneWidget);

      await tester.tap(find.byKey(const Key('calendar_prev_month')));
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsOneWidget);
    });

    testWidgets('selects calendar day and clears selection', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final day15 = find.byKey(const Key('calendar_day_2026_12_15'));
      await tester.ensureVisible(day15);
      await tester.pumpAndSettle();
      await tester.tap(day15);
      await tester.pumpAndSettle();

      final clearBtn = find.byKey(const Key('clear_selected_date_button'));
      await tester.scrollUntilVisible(
        clearBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(clearBtn, findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Maintenance Charge'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Maintenance Charge'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('clear_selected_date_button')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('clear_selected_date_button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('clear_selected_date_button')),
        findsNothing,
      );
    });

    testWidgets('filters by status and marks pending payment as paid', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final pendingChip = find.byKey(const Key('payment_filter_pending'));
      await tester.scrollUntilVisible(
        pendingChip,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(pendingChip);
      await tester.pumpAndSettle();

      final markPaidBtn = find.byKey(const Key('toggle_paid_pay_current_maint'));
      await tester.scrollUntilVisible(
        markPaidBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(markPaidBtn);
      await tester.pumpAndSettle();

      expect(
        find.text('No payments found for this selection.'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('₹46,500'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('₹46,500'), findsOneWidget);
    });
  });

  testWidgets('ExpiryTrackerScreen opens Payment Calendar from AppBar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    await tester.tap(find.text('Expiry'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_payment_calendar_button')));
    await tester.pumpAndSettle();

    expect(find.text('Payment Calendar'), findsOneWidget);
  });
}
