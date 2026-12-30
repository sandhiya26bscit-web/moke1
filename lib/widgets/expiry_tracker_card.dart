import 'package:material_ui/material_ui.dart';

import '../models/agreement_expiry.dart';
import '../theme/app_theme.dart';

class ExpiryTrackerCard extends StatelessWidget {
  const ExpiryTrackerCard({
    super.key,
    required this.agreement,
    required this.referenceDate,
    required this.onToggleReminder,
    required this.onToggleRenewed,
    required this.onDelete,
  });

  final TrackedAgreement agreement;
  final DateTime referenceDate;
  final ValueChanged<bool> onToggleReminder;
  final VoidCallback onToggleRenewed;
  final VoidCallback onDelete;

  Color _statusBg(AgreementStatus status) {
    switch (status) {
      case AgreementStatus.active:
        return AgreementColors.accentSoft;
      case AgreementStatus.expiringSoon:
        return AgreementColors.warningBg;
      case AgreementStatus.expired:
        return const Color(0xFFFCE8E6);
      case AgreementStatus.renewed:
        return AgreementColors.primarySoft;
    }
  }

  Color _statusFg(AgreementStatus status) {
    switch (status) {
      case AgreementStatus.active:
        return AgreementColors.accent;
      case AgreementStatus.expiringSoon:
        return AgreementColors.warningText;
      case AgreementStatus.expired:
        return const Color(0xFFB3261E);
      case AgreementStatus.renewed:
        return AgreementColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = agreement.statusAt(referenceDate);
    final showReminder = agreement.shouldShowReminder(referenceDate);
    final progress = agreement.elapsedProgress(referenceDate);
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
                        agreement.propertyName,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tenant: ${agreement.tenantName}',
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          color: AgreementColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusBg(status),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    status.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _statusFg(status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _DateBlock(
                    label: 'Start Date',
                    value: formatAgreementDate(agreement.startDate),
                    icon: Icons.play_circle_outline,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DateBlock(
                    label: 'Expiry Date',
                    value: formatAgreementDate(agreement.expiryDate),
                    icon: Icons.event_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  agreement.remainingSummary(referenceDate),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _statusFg(status),
                  ),
                ),
                Text(
                  '${agreement.totalDurationDays} days tenure',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AgreementColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              borderRadius: BorderRadius.circular(999),
              backgroundColor: AgreementColors.primarySoft,
              valueColor: AlwaysStoppedAnimation<Color>(_statusFg(status)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: showReminder
                    ? AgreementColors.warningBg
                    : AgreementColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: showReminder
                      ? AgreementColors.warningText.withValues(alpha: 0.25)
                      : AgreementColors.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    showReminder
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_none_outlined,
                    size: 18,
                    color: showReminder
                        ? AgreementColors.warningText
                        : AgreementColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          showReminder
                              ? 'Renewal reminder due (${agreement.reminderDaysBefore}d before expiry)'
                              : 'Reminder: ${agreement.reminderDaysBefore} days before expiry',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: showReminder
                                ? AgreementColors.warningText
                                : AgreementColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Reminder date: ${formatAgreementDate(agreement.reminderDate)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AgreementColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    key: Key('reminder_switch_${agreement.id}'),
                    value: agreement.reminderEnabled,
                    onChanged:
                        agreement.isRenewed ? null : onToggleReminder,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  key: Key('delete_agreement_${agreement.id}'),
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Remove'),
                  style: TextButton.styleFrom(
                    foregroundColor: AgreementColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 4),
                FilledButton.tonalIcon(
                  key: Key('renew_agreement_${agreement.id}'),
                  onPressed: onToggleRenewed,
                  icon: Icon(
                    agreement.isRenewed ? Icons.undo : Icons.autorenew,
                    size: 18,
                  ),
                  label: Text(
                    agreement.isRenewed ? 'Reopen' : 'Mark Renewed',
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

class _DateBlock extends StatelessWidget {
  const _DateBlock({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AgreementColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AgreementColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AgreementColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AgreementColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AgreementColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
