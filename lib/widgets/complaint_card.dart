import 'package:material_ui/material_ui.dart';

import '../models/agreement_expiry.dart';
import '../models/complaint.dart';
import '../theme/app_theme.dart';

class ComplaintCard extends StatelessWidget {
  const ComplaintCard({
    super.key,
    required this.complaint,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onStatusChanged,
    required this.onAddNote,
  });

  final PropertyComplaint complaint;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final ValueChanged<ComplaintStatus> onStatusChanged;
  final VoidCallback onAddNote;

  Color _statusBg(ComplaintStatus status) {
    switch (status) {
      case ComplaintStatus.open:
        return const Color(0xFFFCE8E6);
      case ComplaintStatus.inProgress:
        return AgreementColors.warningBg;
      case ComplaintStatus.resolved:
        return AgreementColors.accentSoft;
      case ComplaintStatus.closed:
        return AgreementColors.primarySoft;
    }
  }

  Color _statusFg(ComplaintStatus status) {
    switch (status) {
      case ComplaintStatus.open:
        return const Color(0xFFB3261E);
      case ComplaintStatus.inProgress:
        return AgreementColors.warningText;
      case ComplaintStatus.resolved:
        return AgreementColors.accent;
      case ComplaintStatus.closed:
        return AgreementColors.primary;
    }
  }

  Color _priorityFg(ComplaintPriority priority) {
    switch (priority) {
      case ComplaintPriority.low:
        return AgreementColors.primary;
      case ComplaintPriority.medium:
        return AgreementColors.warningText;
      case ComplaintPriority.high:
        return const Color(0xFFB3261E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Column(
        children: [
          InkWell(
            key: Key('complaint_header_${complaint.id}'),
            borderRadius: BorderRadius.circular(14),
            onTap: onToggleExpand,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                complaint.title,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AgreementColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _statusBg(complaint.status),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                complaint.status.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: _statusFg(complaint.status),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          children: [
                            Text(
                              complaint.category.label,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AgreementColors.primary,
                              ),
                            ),
                            Text(
                              '${complaint.priority.label} priority',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _priorityFg(complaint.priority),
                              ),
                            ),
                            Text(
                              complaint.location,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AgreementColors.textSecondary,
                              ),
                            ),
                            Text(
                              '${complaint.notes.length} notes',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AgreementColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: AgreementColors.primary,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 12, color: AgreementColors.border),
                  const SizedBox(height: 6),
                  Text(
                    complaint.description,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AgreementColors.textPrimary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Submitted: ${formatAgreementDate(complaint.createdAt)} • Updated: ${formatAgreementDate(complaint.updatedAt)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Track Status',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AgreementColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: ComplaintStatus.values.map((status) {
                      return ChoiceChip(
                        key: Key('complaint_status_${complaint.id}_${status.name}'),
                        label: Text(status.label),
                        selected: complaint.status == status,
                        onSelected: (_) => onStatusChanged(status),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Attached Notes',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.primary,
                        ),
                      ),
                      TextButton.icon(
                        key: Key('add_note_${complaint.id}'),
                        onPressed: onAddNote,
                        icon: const Icon(Icons.note_add_outlined, size: 16),
                        label: const Text('Add Note'),
                      ),
                    ],
                  ),
                  if (complaint.notes.isEmpty)
                    const Text(
                      'No notes attached yet.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AgreementColors.textSecondary,
                      ),
                    )
                  else
                    ...complaint.notes.map(
                      (note) => Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AgreementColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AgreementColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  note.author,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AgreementColors.primary,
                                  ),
                                ),
                                Text(
                                  formatAgreementDate(note.createdAt),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AgreementColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              note.text,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AgreementColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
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
