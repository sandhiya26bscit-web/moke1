import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/expense_analytics_data.dart';
import 'package:moke1/models/expense_analytics.dart';
import 'package:moke1/screens/expense_analytics_screen.dart';
import 'package:moke1/screens/payment_calendar_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('ExpenseAnalyticsSummary unit tests', () {
    test('calculates totals, averages, trend, and category shares', () {
      final months = ExpenseAnalyticsData.sampleMonths();
      final summary = ExpenseAnalyticsSummary(months: months);

      expect(summary.totalSpent, 176849);
      expect(summary.totalPaid, 173220);
      expect(summary.totalPending, 3629);
      expect(summary.totalUtilities, 26299);
      expect(summary.averageMonthlyExpense, closeTo(29474.83, 0.01));
      expect(summary.highestSpendMonth?.month, DateTime(2026, 12, 1));
      expect(summary.trendDeltaPercent, closeTo(8.14, 0.01));

      final shares = summary.categoryShares;
      expect(shares.length, 4);
      expect(shares[0].label, 'Rent');
      expect(shares[0].amount, 132000);
      expect(shares[1].label, 'Utilities');
      expect(shares[1].amount, 26299);
      final pctSum = shares.fold<double>(0, (sum, s) => sum + s.percentage);
      expect(pctSum, closeTo(100.0, 0.01));
    });

    test('handles empty and single-month datasets safely', () {
      const empty = ExpenseAnalyticsSummary(months: []);
      expect(empty.totalSpent, 0);
      expect(empty.averageMonthlyExpense, 0);
      expect(empty.highestSpendMonth, isNull);
      expect(empty.trendDeltaPercent, 0);

      final single = ExpenseAnalyticsSummary(
        months: [ExpenseAnalyticsData.sampleMonths().first],
      );
      expect(single.trendDeltaPercent, 0);
      expect(formatShortMonth(DateTime(2026, 7, 1)), 'Jul 26');
    });
  });

  group('ExpenseAnalyticsScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: ExpenseAnalyticsScreen(
          initialMonths: ExpenseAnalyticsData.sampleMonths(),
        ),
      );
    }

    testWidgets(
      'renders KPI cards, monthly bar chart, trend line chart, and cost breakdown',
      (WidgetTester tester) async {
        await tester.pumpWidget(wrapScreen());

        expect(find.text('Expense Analytics'), findsOneWidget);
        expect(find.text('₹176,849'), findsOneWidget);
        expect(find.text('₹173,220'), findsOneWidget);
        expect(find.text('₹3,629'), findsOneWidget);
        expect(find.text('₹26,299'), findsOneWidget);
        expect(find.text('+8.1%'), findsOneWidget);
        expect(find.text('Monthly Expenses Breakdown'), findsOneWidget);
        expect(find.text('December 2026 Summary'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.byKey(const Key('spending_trend_chart')),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.byKey(const Key('spending_trend_chart')), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Cost Distribution'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Cost Distribution'), findsOneWidget);
      },
    );

    testWidgets('switches period to 3 months and selects another month bar', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('analytics_period_threeMonths')));
      await tester.pumpAndSettle();

      expect(find.text('₹90,349'), findsOneWidget);

      await tester.tap(find.byKey(const Key('analytics_bar_0')));
      await tester.pumpAndSettle();

      expect(find.text('October 2026 Summary'), findsOneWidget);
      expect(find.text('₹30,300'), findsOneWidget);
    });
  });

  testWidgets('PaymentCalendarScreen opens Expense Analytics from AppBar', (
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

    await tester.tap(find.byKey(const Key('open_expense_analytics_button')));
    await tester.pumpAndSettle();

    expect(find.text('Expense Analytics'), findsOneWidget);
    expect(find.text('Monthly Expenses Breakdown'), findsOneWidget);
  });
}
