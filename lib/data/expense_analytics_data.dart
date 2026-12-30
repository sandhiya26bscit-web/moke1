import '../models/expense_analytics.dart';

abstract final class ExpenseAnalyticsData {
  static List<MonthlyExpenseBreakdown> sampleMonths() {
    return [
      MonthlyExpenseBreakdown(
        month: DateTime(2026, 7, 1),
        rent: 22000,
        utilities: 3900,
        maintenance: 2500,
        other: 0,
        paidAmount: 28400,
        pendingAmount: 0,
      ),
      MonthlyExpenseBreakdown(
        month: DateTime(2026, 8, 1),
        rent: 22000,
        utilities: 4200,
        maintenance: 2500,
        other: 800,
        paidAmount: 29500,
        pendingAmount: 0,
      ),
      MonthlyExpenseBreakdown(
        month: DateTime(2026, 9, 1),
        rent: 22000,
        utilities: 4100,
        maintenance: 2500,
        other: 0,
        paidAmount: 28600,
        pendingAmount: 0,
      ),
      MonthlyExpenseBreakdown(
        month: DateTime(2026, 10, 1),
        rent: 22000,
        utilities: 4600,
        maintenance: 2500,
        other: 1200,
        paidAmount: 30300,
        pendingAmount: 0,
      ),
      MonthlyExpenseBreakdown(
        month: DateTime(2026, 11, 1),
        rent: 22000,
        utilities: 4350,
        maintenance: 2500,
        other: 0,
        paidAmount: 28850,
        pendingAmount: 0,
      ),
      MonthlyExpenseBreakdown(
        month: DateTime(2026, 12, 1),
        rent: 22000,
        utilities: 5149,
        maintenance: 2500,
        other: 1550,
        paidAmount: 27570,
        pendingAmount: 3629,
      ),
    ];
  }
}
