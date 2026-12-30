import 'package:material_ui/material_ui.dart';

import '../models/payment_reminder.dart';
import '../theme/app_theme.dart';

class MonthlyPaymentCalendar extends StatelessWidget {
  const MonthlyPaymentCalendar({
    super.key,
    required this.displayedMonth,
    required this.referenceDate,
    required this.selectedDate,
    required this.payments,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  final DateTime displayedMonth;
  final DateTime referenceDate;
  final DateTime? selectedDate;
  final List<RentPayment> payments;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;

  Color _dotColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return AgreementColors.accent;
      case PaymentStatus.pending:
        return const Color(0xFFB3261E);
      case PaymentStatus.upcoming:
        return AgreementColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(displayedMonth.year, displayedMonth.month, 1);
    final daysInMonth =
        DateTime(displayedMonth.year, displayedMonth.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  key: const Key('calendar_prev_month'),
                  tooltip: 'Previous month',
                  onPressed: onPreviousMonth,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  formatCalendarMonth(displayedMonth),
                  key: const Key('calendar_month_label'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AgreementColors.textPrimary,
                  ),
                ),
                IconButton(
                  key: const Key('calendar_next_month'),
                  tooltip: 'Next month',
                  onPressed: onNextMonth,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: weekdays
                  .map(
                    (day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AgreementColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemBuilder: (context, index) {
                final dayNumber = index - leadingBlanks + 1;
                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return const SizedBox.shrink();
                }

                final date = DateTime(
                  displayedMonth.year,
                  displayedMonth.month,
                  dayNumber,
                );
                final dayPayments = payments.paymentsOnDay(date);
                final isToday = isSameCalendarDay(date, referenceDate);
                final isSelected =
                    selectedDate != null && isSameCalendarDay(date, selectedDate!);

                return InkWell(
                  key: Key('calendar_day_${date.year}_${date.month}_${date.day}'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onSelectDate(date),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AgreementColors.primary
                          : (isToday
                              ? AgreementColors.primarySoft
                              : Colors.transparent),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected || isToday
                            ? AgreementColors.primary
                            : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$dayNumber',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected || isToday
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : AgreementColors.textPrimary,
                          ),
                        ),
                        if (dayPayments.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: dayPayments.take(3).map((p) {
                              return Container(
                                width: 5,
                                height: 5,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? Colors.white
                                      : _dotColor(p.status),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            const Wrap(
              spacing: 14,
              children: [
                _LegendDot(label: 'Upcoming', color: AgreementColors.primary),
                _LegendDot(label: 'Pending', color: Color(0xFFB3261E)),
                _LegendDot(label: 'Paid', color: AgreementColors.accent),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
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
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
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
