import 'package:material_ui/material_ui.dart';

import '../models/rental_agreement.dart';
import '../theme/app_theme.dart';

class AgreementClauseCard extends StatelessWidget {
  const AgreementClauseCard({
    super.key,
    required this.item,
    required this.isExpanded,
    required this.onTap,
  });

  final AgreementItem item;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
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
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.title,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AgreementColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _StatusBadge(isMandatory: item.isMandatory),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.summary,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AgreementColors.textSecondary,
                          ),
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
              if (isExpanded) ...[
                const Divider(height: 24, color: AgreementColors.border),
                Text(
                  item.details,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AgreementColors.textPrimary,
                    height: 1.45,
                  ),
                ),
                if (item.keyPoints.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Key points',
                    style: textTheme.labelLarge?.copyWith(
                      color: AgreementColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...item.keyPoints.map(
                    (point) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.check_circle_outline,
                              size: 16,
                              color: AgreementColors.accent,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              point,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 13,
                                color: AgreementColors.textPrimary,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isMandatory});

  final bool isMandatory;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isMandatory
            ? AgreementColors.primarySoft
            : AgreementColors.accentSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isMandatory ? 'Essential' : 'Recommended',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isMandatory
              ? AgreementColors.primary
              : AgreementColors.accent,
        ),
      ),
    );
  }
}
