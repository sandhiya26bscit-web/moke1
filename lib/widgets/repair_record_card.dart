import 'package:material_ui/material_ui.dart';

import '../models/agreement_expiry.dart';
import '../models/repair_record.dart';
import '../theme/app_theme.dart';

class RepairRecordCard extends StatelessWidget {
  const RepairRecordCard({
    super.key,
    required this.record,
    required this.onToggleCompleted,
  });

  final RepairRecord record;
  final VoidCallback onToggleCompleted;

  Color _statusBg(RepairStatus status) {
    switch (status) {
      case RepairStatus.pending:
        return const Color(0xFFFCE8E6);
      case RepairStatus.inProgress:
        return AgreementColors.warningBg;
      case RepairStatus.completed:
        return AgreementColors.accentSoft;
    }
  }

  Color _statusFg(RepairStatus status) {
    switch (status) {
      case RepairStatus.pending:
        return const Color(0xFFB3261E);
      case RepairStatus.inProgress:
        return AgreementColors.warningText;
      case RepairStatus.completed:
        return AgreementColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = record.status == RepairStatus.completed;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.problemTitle,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${record.area} • Paid by ${record.paidBy.label}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AgreementColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: _statusBg(record.status),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    record.status.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _statusFg(record.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              record.description,
              style: textTheme.bodyMedium?.copyWith(
                color: AgreementColors.textPrimary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _RepairMetaBox(
                    label: 'Reported',
                    value: formatAgreementDate(record.reportedDate),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _RepairMetaBox(
                    label: 'Repair Date',
                    value: record.repairDate == null
                        ? 'Pending'
                        : formatAgreementDate(record.repairDate!),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _RepairMetaBox(
                    label: 'Expense',
                    value: formatRepairExpense(record.expenseAmount),
                  ),
                ),
              ],
            ),
            if (record.workSummary.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AgreementColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AgreementColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCompleted ? 'Completed Work' : 'Work Update',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AgreementColors.primary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      record.workSummary,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AgreementColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                key: Key('toggle_repair_${record.id}'),
                onPressed: onToggleCompleted,
                icon: Icon(
                  isCompleted ? Icons.undo : Icons.check_circle_outline,
                  size: 18,
                ),
                label: Text(isCompleted ? 'Mark Pending' : 'Mark Completed'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RepairMetaBox extends StatelessWidget {
  const _RepairMetaBox({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AgreementColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AgreementColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AgreementColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AgreementColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
