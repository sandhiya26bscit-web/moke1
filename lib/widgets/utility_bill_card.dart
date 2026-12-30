import 'package:material_ui/material_ui.dart';

import '../models/agreement_expiry.dart';
import '../models/payment_reminder.dart';
import '../models/utility_bill.dart';
import '../theme/app_theme.dart';

class UtilityBillCard extends StatelessWidget {
  const UtilityBillCard({
    super.key,
    required this.bill,
    required this.onTogglePaid,
  });

  final UtilityBill bill;
  final VoidCallback onTogglePaid;

  IconData _utilityIcon(UtilityType type) {
    switch (type) {
      case UtilityType.electricity:
        return Icons.bolt_outlined;
      case UtilityType.water:
        return Icons.water_drop_outlined;
      case UtilityType.internet:
        return Icons.wifi_outlined;
      case UtilityType.gas:
        return Icons.local_fire_department_outlined;
    }
  }

  Color _statusBg(BillPaymentStatus status) {
    switch (status) {
      case BillPaymentStatus.pending:
        return AgreementColors.warningBg;
      case BillPaymentStatus.overdue:
        return const Color(0xFFFCE8E6);
      case BillPaymentStatus.paid:
        return AgreementColors.accentSoft;
    }
  }

  Color _statusFg(BillPaymentStatus status) {
    switch (status) {
      case BillPaymentStatus.pending:
        return AgreementColors.warningText;
      case BillPaymentStatus.overdue:
        return const Color(0xFFB3261E);
      case BillPaymentStatus.paid:
        return AgreementColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPaid = bill.status == BillPaymentStatus.paid;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AgreementColors.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _utilityIcon(bill.utilityType),
                    color: AgreementColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${bill.utilityType.label} • ${bill.providerName}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      if (bill.unitsOrPlan.isNotEmpty)
                        Text(
                          bill.unitsOrPlan,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AgreementColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatPaymentAmount(bill.amount),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AgreementColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _statusBg(bill.status),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        bill.status.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _statusFg(bill.status),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                Text(
                  'Billed: ${formatAgreementDate(bill.billingDate)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AgreementColors.textSecondary,
                  ),
                ),
                Text(
                  'Due: ${formatAgreementDate(bill.dueDate)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AgreementColors.textSecondary,
                  ),
                ),
                if (isPaid && bill.paidDate != null)
                  Text(
                    'Paid: ${formatAgreementDate(bill.paidDate!)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AgreementColors.accent,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                key: Key('toggle_bill_paid_${bill.id}'),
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
