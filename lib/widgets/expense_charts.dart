import 'package:material_ui/material_ui.dart';

import '../models/expense_analytics.dart';
import '../models/payment_reminder.dart';
import '../theme/app_theme.dart';

class MonthlySpendingBarChart extends StatelessWidget {
  const MonthlySpendingBarChart({
    super.key,
    required this.months,
    required this.selectedIndex,
    required this.onSelectMonth,
  });

  final List<MonthlyExpenseBreakdown> months;
  final int selectedIndex;
  final ValueChanged<int> onSelectMonth;

  @override
  Widget build(BuildContext context) {
    if (months.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxSpend = months
        .map((m) => m.totalExpense)
        .reduce((a, b) => a > b ? a : b);
    final safeMax = maxSpend <= 0 ? 1.0 : maxSpend;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Monthly Expenses Breakdown',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AgreementColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap any month bar to inspect rent, utilities, and maintenance',
              style: TextStyle(
                fontSize: 12,
                color: AgreementColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 170,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(months.length, (index) {
                  final item = months[index];
                  final isSelected = index == selectedIndex;
                  final totalHeight = (item.totalExpense / safeMax) * 116;

                  final rentHeight = item.totalExpense == 0
                      ? 0.0
                      : (item.rent / item.totalExpense) * totalHeight;
                  final utilHeight = item.totalExpense == 0
                      ? 0.0
                      : (item.utilities / item.totalExpense) * totalHeight;
                  final extraHeight =
                      (totalHeight - rentHeight - utilHeight).clamp(0.0, 116.0);

                  return Expanded(
                    child: InkWell(
                      key: Key('analytics_bar_$index'),
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => onSelectMonth(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${(item.totalExpense / 1000).toStringAsFixed(1)}k',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AgreementColors.primary
                                    : AgreementColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 24,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                border: isSelected
                                    ? Border.all(
                                        color: AgreementColors.textPrimary,
                                        width: 1.5,
                                      )
                                    : null,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    height: extraHeight,
                                    color: const Color(0xFFD99A2B),
                                  ),
                                  Container(
                                    height: utilHeight,
                                    color: AgreementColors.accent,
                                  ),
                                  Container(
                                    height: rentHeight,
                                    color: AgreementColors.primary,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              formatShortMonth(item.month),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AgreementColors.primary
                                    : AgreementColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
            const Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _ChartLegend(label: 'Rent', color: AgreementColors.primary),
                _ChartLegend(label: 'Utilities', color: AgreementColors.accent),
                _ChartLegend(
                  label: 'Maintenance & Other',
                  color: Color(0xFFD99A2B),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SpendingTrendLineChart extends StatelessWidget {
  const SpendingTrendLineChart({
    super.key,
    required this.months,
  });

  final List<MonthlyExpenseBreakdown> months;

  @override
  Widget build(BuildContext context) {
    if (months.length < 2) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Utility & Total Spending Trend',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AgreementColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Monthly total spend trajectory across the selected period',
              style: TextStyle(
                fontSize: 12,
                color: AgreementColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 130,
              width: double.infinity,
              child: CustomPaint(
                key: const Key('spending_trend_chart'),
                painter: _TrendLinePainter(months: months),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatShortMonth(months.first.month),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AgreementColors.textSecondary,
                  ),
                ),
                Text(
                  formatPaymentAmount(months.last.totalExpense),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AgreementColors.primary,
                  ),
                ),
                Text(
                  formatShortMonth(months.last.month),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AgreementColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendLinePainter extends CustomPainter {
  const _TrendLinePainter({required this.months});

  final List<MonthlyExpenseBreakdown> months;

  @override
  void paint(Canvas canvas, Size size) {
    final values = months.map((m) => m.totalExpense).toList();
    final minVal = values.reduce((a, b) => a < b ? a : b);
    final maxVal = values.reduce((a, b) => a > b ? a : b);
    final range = (maxVal - minVal) <= 0 ? 1.0 : (maxVal - minVal);

    const horizontalPad = 14.0;
    const verticalPad = 14.0;
    final usableWidth = size.width - (horizontalPad * 2);
    final usableHeight = size.height - (verticalPad * 2);

    final gridPaint = Paint()
      ..color = AgreementColors.border
      ..strokeWidth = 1;

    for (var i = 0; i < 3; i++) {
      final y = verticalPad + (usableHeight / 2) * i;
      canvas.drawLine(
        Offset(horizontalPad, y),
        Offset(size.width - horizontalPad, y),
        gridPaint,
      );
    }

    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final dx = horizontalPad +
          (values.length == 1 ? 0 : (usableWidth * i / (values.length - 1)));
      final normalized = (values[i] - minVal) / range;
      final dy = verticalPad + usableHeight * (1 - normalized);
      points.add(Offset(dx, dy));
    }

    final areaPath = Path()..moveTo(points.first.dx, size.height - verticalPad);
    for (final p in points) {
      areaPath.lineTo(p.dx, p.dy);
    }
    areaPath.lineTo(points.last.dx, size.height - verticalPad);
    areaPath.close();

    final areaPaint = Paint()
      ..color = AgreementColors.primary.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawPath(areaPath, areaPaint);

    final linePaint = Paint()
      ..color = AgreementColors.primary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(linePath, linePaint);

    final dotFill = Paint()..color = AgreementColors.accent;
    final dotStroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (final p in points) {
      canvas.drawCircle(p, 4.5, dotFill);
      canvas.drawCircle(p, 4.5, dotStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendLinePainter oldDelegate) {
    return oldDelegate.months != months;
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AgreementColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
