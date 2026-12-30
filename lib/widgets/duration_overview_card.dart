import 'package:material_ui/material_ui.dart';

import '../models/rental_agreement.dart';
import '../theme/app_theme.dart';

class DurationOverviewCard extends StatelessWidget {
  const DurationOverviewCard({
    super.key,
    required this.info,
  });

  final AgreementDurationInfo info;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: AgreementColors.primarySoft.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  color: AgreementColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Agreement Duration Snapshot',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AgreementColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _InfoRow(label: 'Standard term', value: info.standardTerm),
            _InfoRow(label: 'Lock-in period', value: info.lockInPeriod),
            _InfoRow(label: 'Notice period', value: info.noticePeriod),
            _InfoRow(label: 'Rent escalation', value: info.escalationRate),
            const Divider(height: 22, color: AgreementColors.border),
            _NoteBlock(title: 'Renewal policy', body: info.renewalPolicy),
            const SizedBox(height: 10),
            _NoteBlock(
              title: 'Early termination',
              body: info.earlyTerminationSummary,
            ),
            const SizedBox(height: 10),
            _NoteBlock(title: 'Holdover policy', body: info.holdoverPolicy),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AgreementColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AgreementColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteBlock extends StatelessWidget {
  const _NoteBlock({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AgreementColors.primary,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          body,
          style: const TextStyle(
            fontSize: 13,
            height: 1.4,
            color: AgreementColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
