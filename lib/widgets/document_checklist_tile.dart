import 'package:material_ui/material_ui.dart';

import '../models/rental_agreement.dart';
import '../theme/app_theme.dart';

class DocumentChecklistTile extends StatelessWidget {
  const DocumentChecklistTile({
    super.key,
    required this.item,
    required this.isChecked,
    required this.isExpanded,
    required this.onToggleChecked,
    required this.onToggleExpanded,
  });

  final AgreementItem item;
  final bool isChecked;
  final bool isExpanded;
  final ValueChanged<bool> onToggleChecked;
  final VoidCallback onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Column(
        children: [
          CheckboxListTile(
            value: isChecked,
            onChanged: (value) => onToggleChecked(value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AgreementColors.accent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            title: Text(
              item.title,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                decoration: isChecked ? TextDecoration.lineThrough : null,
                color: isChecked
                    ? AgreementColors.textSecondary
                    : AgreementColors.textPrimary,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                item.summary,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: AgreementColors.textSecondary,
                ),
              ),
            ),
            secondary: IconButton(
              tooltip: isExpanded ? 'Hide details' : 'Show details',
              icon: Icon(
                isExpanded ? Icons.expand_less : Icons.info_outline,
                color: AgreementColors.primary,
              ),
              onPressed: onToggleExpanded,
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
                    item.details,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AgreementColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  if (item.keyPoints.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ...item.keyPoints.map(
                      (point) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.arrow_right,
                                size: 18,
                                color: AgreementColors.accent,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                point,
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 13,
                                  color: AgreementColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
