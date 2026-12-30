const List<String> _shortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatShortMonth(DateTime date) {
  return '${_shortMonths[date.month - 1]} ${date.year % 100}';
}

class MonthlyExpenseBreakdown {
  const MonthlyExpenseBreakdown({
    required this.month,
    required this.rent,
    required this.utilities,
    required this.maintenance,
    this.other = 0,
    required this.paidAmount,
    required this.pendingAmount,
  });

  final DateTime month;
  final double rent;
  final double utilities;
  final double maintenance;
  final double other;
  final double paidAmount;
  final double pendingAmount;

  double get totalExpense => rent + utilities + maintenance + other;
}

class ExpenseCategoryShare {
  const ExpenseCategoryShare({
    required this.label,
    required this.amount,
    required this.percentage,
  });

  final String label;
  final double amount;
  final double percentage;
}

class ExpenseAnalyticsSummary {
  const ExpenseAnalyticsSummary({
    required this.months,
  });

  final List<MonthlyExpenseBreakdown> months;

  double get totalSpent =>
      months.fold(0, (sum, item) => sum + item.totalExpense);

  double get totalPaid =>
      months.fold(0, (sum, item) => sum + item.paidAmount);

  double get totalPending =>
      months.fold(0, (sum, item) => sum + item.pendingAmount);

  double get totalRent => months.fold(0, (sum, item) => sum + item.rent);

  double get totalUtilities =>
      months.fold(0, (sum, item) => sum + item.utilities);

  double get totalMaintenance =>
      months.fold(0, (sum, item) => sum + item.maintenance);

  double get totalOther => months.fold(0, (sum, item) => sum + item.other);

  double get averageMonthlyExpense =>
      months.isEmpty ? 0 : totalSpent / months.length;

  MonthlyExpenseBreakdown? get highestSpendMonth {
    if (months.isEmpty) return null;
    return months.reduce(
      (best, curr) => curr.totalExpense > best.totalExpense ? curr : best,
    );
  }

  /// Percentage change from the second-to-last month to the latest month.
  double get trendDeltaPercent {
    if (months.length < 2) return 0;
    final prev = months[months.length - 2].totalExpense;
    final latest = months.last.totalExpense;
    if (prev == 0) return 0;
    return ((latest - prev) / prev) * 100;
  }

  List<ExpenseCategoryShare> get categoryShares {
    final total = totalSpent;
    double pct(double part) => total == 0 ? 0 : (part / total) * 100;
    return [
      ExpenseCategoryShare(
        label: 'Rent',
        amount: totalRent,
        percentage: pct(totalRent),
      ),
      ExpenseCategoryShare(
        label: 'Utilities',
        amount: totalUtilities,
        percentage: pct(totalUtilities),
      ),
      ExpenseCategoryShare(
        label: 'Maintenance',
        amount: totalMaintenance,
        percentage: pct(totalMaintenance),
      ),
      ExpenseCategoryShare(
        label: 'Other',
        amount: totalOther,
        percentage: pct(totalOther),
      ),
    ];
  }
}
