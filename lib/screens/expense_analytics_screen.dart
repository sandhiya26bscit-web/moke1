import 'package:material_ui/material_ui.dart';

import '../data/expense_analytics_data.dart';
import '../models/expense_analytics.dart';
import '../models/payment_reminder.dart';
import '../theme/app_theme.dart';
import '../widgets/expense_charts.dart';
import 'rental_export_screen.dart';

enum AnalyticsPeriod {
  threeMonths,
  sixMonths,
}

extension AnalyticsPeriodX on AnalyticsPeriod {
  String get label {
    switch (this) {
      case AnalyticsPeriod.threeMonths:
        return 'Last 3 Months';
      case AnalyticsPeriod.sixMonths:
        return 'Last 6 Months';
    }
  }
}

class ExpenseAnalyticsScreen extends StatefulWidget {
  const ExpenseAnalyticsScreen({
    super.key,
    this.initialMonths,
  });

  final List<MonthlyExpenseBreakdown>? initialMonths;

  @override
  State<ExpenseAnalyticsScreen> createState() => _ExpenseAnalyticsScreenState();
}

class _ExpenseAnalyticsScreenState extends State<ExpenseAnalyticsScreen> {
  late final List<MonthlyExpenseBreakdown> _allMonths;
  AnalyticsPeriod _period = AnalyticsPeriod.sixMonths;
  int _selectedMonthIndex = 0;

  @override
  void initState() {
    super.initState();
    _allMonths = List<MonthlyExpenseBreakdown>.from(
      widget.initialMonths ?? ExpenseAnalyticsData.sampleMonths(),
    );
    _selectedMonthIndex =
        _visibleMonths.isEmpty ? 0 : _visibleMonths.length - 1;
  }

  List<MonthlyExpenseBreakdown> get _visibleMonths {
    if (_period == AnalyticsPeriod.threeMonths && _allMonths.length > 3) {
      return _allMonths.sublist(_allMonths.length - 3);
    }
    return _allMonths;
  }

  void _changePeriod(AnalyticsPeriod period) {
    setState(() {
      _period = period;
      _selectedMonthIndex =
          _visibleMonths.isEmpty ? 0 : _visibleMonths.length - 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleMonths;
    final summary = ExpenseAnalyticsSummary(months: visible);
    final selectedMonth = visible.isEmpty
        ? null
        : visible[_selectedMonthIndex.clamp(0, visible.length - 1)];
    final trend = summary.trendDeltaPercent;
    final trendPrefix = trend >= 0 ? '+' : '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Analytics'),
        actions: [
          IconButton(
            key: const Key('open_rental_export_button'),
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const RentalExportScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: AnalyticsPeriod.values.map((period) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  key: Key('analytics_period_${period.name}'),
                  label: Text(period.label),
                  selected: _period == period,
                  onSelected: (_) => _changePeriod(period),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _AnalyticsKpiCard(
                label: 'Total Spent',
                value: formatPaymentAmount(summary.totalSpent),
                bgColor: AgreementColors.surface,
                fgColor: AgreementColors.textPrimary,
              ),
              _AnalyticsKpiCard(
                label: 'Paid',
                value: formatPaymentAmount(summary.totalPaid),
                bgColor: AgreementColors.accentSoft,
                fgColor: AgreementColors.accent,
              ),
              _AnalyticsKpiCard(
                label: 'Pending',
                value: formatPaymentAmount(summary.totalPending),
                bgColor: const Color(0xFFFCE8E6),
                fgColor: const Color(0xFFB3261E),
              ),
              _AnalyticsKpiCard(
                label: 'Utilities',
                value: formatPaymentAmount(summary.totalUtilities),
                bgColor: AgreementColors.primarySoft,
                fgColor: AgreementColors.primary,
              ),
              _AnalyticsKpiCard(
                label: 'Monthly Avg',
                value: formatPaymentAmount(summary.averageMonthlyExpense),
                bgColor: AgreementColors.surface,
                fgColor: AgreementColors.textPrimary,
              ),
              _AnalyticsKpiCard(
                label: 'MoM Trend',
                value: '$trendPrefix${trend.toStringAsFixed(1)}%',
                bgColor: trend > 0
                    ? AgreementColors.warningBg
                    : AgreementColors.accentSoft,
                fgColor: trend > 0
                    ? AgreementColors.warningText
                    : AgreementColors.accent,
              ),
            ],
          ),
          const SizedBox(height: 14),
          MonthlySpendingBarChart(
            months: visible,
            selectedIndex: _selectedMonthIndex.clamp(
              0,
              visible.isEmpty ? 0 : visible.length - 1,
            ),
            onSelectMonth: (index) =>
                setState(() => _selectedMonthIndex = index),
          ),
          if (selectedMonth != null) ...[
            const SizedBox(height: 12),
            Card(
              key: const Key('selected_month_detail_card'),
              color: AgreementColors.primarySoft.withValues(alpha: 0.45),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${formatCalendarMonth(selectedMonth.month)} Summary',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AgreementColors.textPrimary,
                          ),
                        ),
                        Text(
                          formatPaymentAmount(selectedMonth.totalExpense),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AgreementColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Rent: ${formatPaymentAmount(selectedMonth.rent)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          'Utilities: ${formatPaymentAmount(selectedMonth.utilities)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          'Maintenance: ${formatPaymentAmount(selectedMonth.maintenance)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        if (selectedMonth.other > 0)
                          Text(
                            'Other: ${formatPaymentAmount(selectedMonth.other)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SpendingTrendLineChart(months: visible),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cost Distribution',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AgreementColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final share in summary.categoryShares) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          share.label,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AgreementColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${formatPaymentAmount(share.amount)} (${share.percentage.toStringAsFixed(1)}%)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AgreementColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: (share.percentage / 100).clamp(0.0, 1.0),
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(999),
                      backgroundColor: AgreementColors.primarySoft,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AgreementColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsKpiCard extends StatelessWidget {
  const _AnalyticsKpiCard({
    required this.label,
    required this.value,
    required this.bgColor,
    required this.fgColor,
  });

  final String label;
  final String value;
  final Color bgColor;
  final Color fgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AgreementColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fgColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}
