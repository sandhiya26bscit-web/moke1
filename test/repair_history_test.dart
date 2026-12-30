import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/repair_history_data.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/repair_record.dart';
import 'package:moke1/screens/repair_history_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('RepairRecordList unit tests', () {
    test('calculates counts and expense totals accurately', () {
      final records = RepairHistoryData.sampleRecords();

      expect(records.length, 4);
      expect(records.pendingCount, 1);
      expect(records.inProgressCount, 1);
      expect(records.completedCount, 2);
      expect(records.totalExpenses, 4250);
      expect(records.completedExpenses, 2700);
      expect(formatRepairExpense(4250), '₹4,250');
      expect(formatRepairExpense(650), '₹650');
      expect(formatRepairExpense(0), '₹0');
      expect(formatRepairExpense(125000), '₹125,000');
      expect(RepairStatus.inProgress.label, 'In Progress');
      expect(RepairPaidBy.shared.label, 'Shared');
    });
  });

  group('RepairHistoryScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: RepairHistoryScreen(
          initialRecords: RepairHistoryData.sampleRecords(),
        ),
      );
    }

    testWidgets(
      'renders summary totals, problems, dates, expenses, and work notes',
      (WidgetTester tester) async {
        await tester.pumpWidget(wrapScreen());

        expect(find.text('Repair History'), findsOneWidget);
        expect(find.text('₹4,250'), findsOneWidget);
        expect(find.text('Washbasin cold tap drip'), findsOneWidget);
        expect(find.text('₹650'), findsOneWidget);
        expect(
          find.text('Awaiting plumber visit to replace tap washer.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('filters repairs by status chip', (WidgetTester tester) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('repair_filter_completed')));
      await tester.pumpAndSettle();

      expect(find.text('Balcony LED driver replacement'), findsOneWidget);
      expect(find.text('Washbasin cold tap drip'), findsNothing);

      await tester.tap(find.byKey(const Key('repair_filter_pending')));
      await tester.pumpAndSettle();

      expect(find.text('Washbasin cold tap drip'), findsOneWidget);
      expect(find.text('Balcony LED driver replacement'), findsNothing);
    });

    testWidgets('marks a pending repair as completed and updates counts', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final toggleButton = find.byKey(const Key('toggle_repair_rep_tap_washer'));
      await tester.ensureVisible(toggleButton);
      await tester.pumpAndSettle();
      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('repair_filter_completed')),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('repair_filter_completed')));
      await tester.pumpAndSettle();

      expect(find.text('Washbasin cold tap drip'), findsOneWidget);
    });

    testWidgets('validates and adds a new repair record', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('add_repair_fab')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('save_repair_button')));
      await tester.pumpAndSettle();

      expect(find.text('Enter the reported problem.'), findsOneWidget);
      expect(find.text('Enter the room or area.'), findsOneWidget);
      expect(find.text('Enter problem details.'), findsOneWidget);
      expect(find.text('Enter a valid expense amount.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('repair_title_field')),
        'Geyser thermostat replacement',
      );
      await tester.enterText(
        find.byKey(const Key('repair_area_field')),
        'Bathroom',
      );
      await tester.enterText(
        find.byKey(const Key('repair_description_field')),
        'Water heater cuts off prematurely.',
      );
      await tester.enterText(
        find.byKey(const Key('repair_expense_field')),
        '1000',
      );
      await tester.enterText(
        find.byKey(const Key('repair_work_summary_field')),
        'New thermostat ordered.',
      );
      await tester.tap(find.byKey(const Key('save_repair_button')));
      await tester.pumpAndSettle();

      expect(find.text('Geyser thermostat replacement'), findsOneWidget);
      expect(find.text('₹5,250'), findsOneWidget);
    });
  });

  testWidgets('AppShell navigates to Repairs tab', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    await tester.tap(find.text('Repairs'));
    await tester.pumpAndSettle();

    expect(find.text('Repair History'), findsOneWidget);
    expect(find.text('Add Repair'), findsOneWidget);
  });
}
