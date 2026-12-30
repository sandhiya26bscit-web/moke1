import 'package:material_ui/material_ui.dart';

import '../data/payment_reminder_data.dart';
import '../models/agreement_expiry.dart';
import '../models/payment_reminder.dart';
import '../theme/app_theme.dart';
import '../widgets/monthly_payment_calendar.dart';
import 'expense_analytics_screen.dart';
import 'utility_bill_screen.dart';

class PaymentCalendarScreen extends StatefulWidget {
  const PaymentCalendarScreen({
    super.key,
    this.initialPayments,
    this.referenceDate,
  });

  final List<RentPayment>? initialPayments;
  final DateTime? referenceDate;

  @override
  State<PaymentCalendarScreen> createState() => _PaymentCalendarScreenState();
}

class _PaymentCalendarScreenState extends State<PaymentCalendarScreen> {
  late final DateTime _referenceDate;
  late DateTime _displayedMonth;
  late List<RentPayment> _payments;
  DateTime? _selectedDate;
  PaymentStatus? _selectedFilter;

  @override
  void initState() {
    super.initState();
    _referenceDate = widget.referenceDate ?? DateTime.now();
    _displayedMonth = DateTime(_referenceDate.year, _referenceDate.month, 1);
    _payments = List<RentPayment>.from(
      widget.initialPayments ??
          PaymentReminderData.samplePayments(_referenceDate),
    );
  }

  List<RentPayment> get _filteredPayments {
    final items = _payments.where((p) {
      if (_selectedDate != null && !isSameCalendarDay(p.dueDate, _selectedDate!)) {
        return false;
      }
      if (_selectedFilter != null && p.status != _selectedFilter) {
        return false;
      }
      return true;
    }).toList();
    items.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return items;
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
        1,
      );
    });
  }

  void _toggleSelectedDate(DateTime date) {
    setState(() {
      if (_selectedDate != null && isSameCalendarDay(_selectedDate!, date)) {
        _selectedDate = null;
      } else {
        _selectedDate = date;
      }
    });
  }

  void _togglePaid(String id) {
    setState(() {
      _payments = _payments.map((payment) {
        if (payment.id != id) return payment;
        if (payment.status == PaymentStatus.paid) {
          return payment.copyWith(
            status: PaymentStatus.pending,
            clearPaidDate: true,
          );
        }
        return payment.copyWith(
          status: PaymentStatus.paid,
          paidDate: _referenceDate,
        );
      }).toList();
    });
  }

  void _toggleReminder(String id, bool enabled) {
    setState(() {
      _payments = _payments
          .map(
            (payment) => payment.id == id
                ? payment.copyWith(reminderEnabled: enabled)
                : payment,
          )
          .toList();
    });
  }

  void _updateReminderDays(String id, int days) {
    setState(() {
      _payments = _payments
          .map(
            (payment) => payment.id == id
                ? payment.copyWith(reminderDaysBefore: days)
                : payment,
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPayments;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Calendar'),
        actions: [
          IconButton(
            key: const Key('open_expense_analytics_button'),
            tooltip: 'Expense Analytics',
            icon: const Icon(Icons.bar_chart_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ExpenseAnalyticsScreen(),
                ),
              );
            },
          ),
          IconButton(
            key: const Key('open_utility_bills_button'),
            tooltip: 'Utility Bill Tracker',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const UtilityBillTrackerScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PaymentStat(
                label: 'Upcoming',
                value: '${_payments.upcomingPayments.length}',
                bgColor: AgreementColors.primarySoft,
                fgColor: AgreementColors.primary,
              ),
              _PaymentStat(
                label: 'Pending',
                value: formatPaymentAmount(_payments.totalPendingAmount),
                bgColor: const Color(0xFFFCE8E6),
                fgColor: const Color(0xFFB3261E),
              ),
              _PaymentStat(
                label: 'Paid',
                value: formatPaymentAmount(_payments.totalPaidAmount),
                bgColor: AgreementColors.accentSoft,
                fgColor: AgreementColors.accent,
              ),
            ],
          ),
          const SizedBox(height: 12),
          MonthlyPaymentCalendar(
            displayedMonth: _displayedMonth,
            referenceDate: _referenceDate,
            selectedDate: _selectedDate,
            payments: _payments,
            onPreviousMonth: () => _changeMonth(-1),
            onNextMonth: () => _changeMonth(1),
            onSelectDate: _toggleSelectedDate,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        key: const Key('payment_filter_all'),
                        label: const Text('All'),
                        selected: _selectedFilter == null,
                        onSelected: (_) =>
                            setState(() => _selectedFilter = null),
                      ),
                      const SizedBox(width: 8),
                      for (final status in PaymentStatus.values) ...[
                        FilterChip(
                          key: Key('payment_filter_${status.name}'),
                          label: Text(status.label),
                          selected: _selectedFilter == status,
                          onSelected: (_) =>
                              setState(() => _selectedFilter = status),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ),
              if (_selectedDate != null)
                TextButton(
                  key: const Key('clear_selected_date_button'),
                  onPressed: () => setState(() => _selectedDate = null),
                  child: const Text('Clear Day'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No payments found for this selection.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                ),
              ),
            )
          else
            for (final payment in filtered) ...[
              _PaymentCard(
                payment: payment,
                onTogglePaid: () => _togglePaid(payment.id),
                onToggleReminder: (enabled) =>
                    _toggleReminder(payment.id, enabled),
                onReminderDaysChanged: (days) =>
                    _updateReminderDays(payment.id, days),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.payment,
    required this.onTogglePaid,
    required this.onToggleReminder,
    required this.onReminderDaysChanged,
  });

  final RentPayment payment;
  final VoidCallback onTogglePaid;
  final ValueChanged<bool> onToggleReminder;
  final ValueChanged<int> onReminderDaysChanged;

  Color _statusBg(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.upcoming:
        return AgreementColors.primarySoft;
      case PaymentStatus.pending:
        return const Color(0xFFFCE8E6);
      case PaymentStatus.paid:
        return AgreementColors.accentSoft;
    }
  }

  Color _statusFg(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.upcoming:
        return AgreementColors.primary;
      case PaymentStatus.pending:
        return const Color(0xFFB3261E);
      case PaymentStatus.paid:
        return AgreementColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPaid = payment.status == PaymentStatus.paid;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        payment.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Due: ${formatAgreementDate(payment.dueDate)} • ${payment.paymentMethod}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AgreementColors.textSecondary,
                        ),
                      ),
                      if (isPaid && payment.paidDate != null)
                        Text(
                          'Paid on: ${formatAgreementDate(payment.paidDate!)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AgreementColors.accent,
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatPaymentAmount(payment.amount),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AgreementColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _statusBg(payment.status),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        payment.status.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _statusFg(payment.status),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (!isPaid) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AgreementColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AgreementColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.alarm_outlined,
                      size: 16,
                      color: AgreementColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          key: Key('payment_reminder_days_${payment.id}'),
                          isDense: true,
                          value: payment.reminderDaysBefore,
                          items: const [
                            DropdownMenuItem(value: 1, child: Text('1 day before')),
                            DropdownMenuItem(value: 3, child: Text('3 days before')),
                            DropdownMenuItem(value: 5, child: Text('5 days before')),
                            DropdownMenuItem(value: 7, child: Text('7 days before')),
                          ],
                          onChanged: payment.reminderEnabled
                              ? (value) {
                                  if (value != null) {
                                    onReminderDaysChanged(value);
                                  }
                                }
                              : null,
                        ),
                      ),
                    ),
                    Switch(
                      key: Key('payment_reminder_switch_${payment.id}'),
                      value: payment.reminderEnabled,
                      onChanged: onToggleReminder,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                key: Key('toggle_paid_${payment.id}'),
                onPressed: onTogglePaid,
                icon: Icon(
                  isPaid ? Icons.undo : Icons.check_circle_outline,
                  size: 18,
                ),
                label: Text(isPaid ? 'Mark Pending' : 'Mark Paid'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentStat extends StatelessWidget {
  const _PaymentStat({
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: fgColor,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}
