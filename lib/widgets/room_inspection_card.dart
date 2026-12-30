import 'package:material_ui/material_ui.dart';

import '../models/agreement_expiry.dart';
import '../models/house_inspection.dart';
import '../theme/app_theme.dart';

class RoomInspectionCard extends StatelessWidget {
  const RoomInspectionCard({
    super.key,
    required this.room,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onConditionChanged,
    required this.onAddDamage,
    required this.onAddPhoto,
    required this.onEditNotes,
  });

  final RoomInspection room;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final ValueChanged<ConditionRating> onConditionChanged;
  final VoidCallback onAddDamage;
  final VoidCallback onAddPhoto;
  final VoidCallback onEditNotes;

  Color _ratingBg(ConditionRating rating) {
    switch (rating) {
      case ConditionRating.good:
        return AgreementColors.accentSoft;
      case ConditionRating.fair:
        return AgreementColors.warningBg;
      case ConditionRating.needsRepair:
        return const Color(0xFFFCE8E6);
    }
  }

  Color _ratingFg(ConditionRating rating) {
    switch (rating) {
      case ConditionRating.good:
        return AgreementColors.accent;
      case ConditionRating.fair:
        return AgreementColors.warningText;
      case ConditionRating.needsRepair:
        return const Color(0xFFB3261E);
    }
  }

  Color _severityFg(DamageSeverity severity) {
    switch (severity) {
      case DamageSeverity.low:
        return AgreementColors.primary;
      case DamageSeverity.moderate:
        return AgreementColors.warningText;
      case DamageSeverity.high:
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
            key: Key('room_header_${room.id}'),
            borderRadius: BorderRadius.circular(14),
            onTap: onToggleExpand,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                room.roomName,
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
                                color: _ratingBg(room.condition),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                room.condition.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: _ratingFg(room.condition),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${room.furniture.length} furniture • ${room.damages.length} damages • ${room.photos.length} photos',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AgreementColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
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
                  const SizedBox(height: 8),
                  const _SubSectionHeader(
                    title: 'Room Condition',
                    icon: Icons.check_circle_outline,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ConditionRating.values.map((rating) {
                      return ChoiceChip(
                        key: Key('room_rating_${room.id}_${rating.name}'),
                        label: Text(rating.label),
                        selected: room.condition == rating,
                        onSelected: (_) => onConditionChanged(rating),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  const _SubSectionHeader(
                    title: 'Furniture Status',
                    icon: Icons.chair_outlined,
                  ),
                  const SizedBox(height: 6),
                  if (room.furniture.isEmpty)
                    const Text(
                      'No furniture items recorded.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AgreementColors.textSecondary,
                      ),
                    )
                  else
                    ...room.furniture.map(
                      (item) => Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AgreementColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AgreementColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AgreementColors.textPrimary,
                                    ),
                                  ),
                                  if (item.note.isNotEmpty)
                                    Text(
                                      item.note,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AgreementColors.textSecondary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _ratingBg(item.status),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                item.status.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _ratingFg(item.status),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _SubSectionHeader(
                        title: 'Existing Damages',
                        icon: Icons.report_problem_outlined,
                      ),
                      TextButton.icon(
                        key: Key('add_damage_${room.id}'),
                        onPressed: onAddDamage,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add Damage'),
                      ),
                    ],
                  ),
                  if (room.damages.isEmpty)
                    const Text(
                      'No existing damages recorded.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AgreementColors.textSecondary,
                      ),
                    )
                  else
                    ...room.damages.map(
                      (damage) => Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AgreementColors.warningBg.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _severityFg(damage.severity)
                                .withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                damage.description,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AgreementColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              damage.severity.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _severityFg(damage.severity),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _SubSectionHeader(
                        title: 'Inspection Notes',
                        icon: Icons.notes_outlined,
                      ),
                      TextButton.icon(
                        key: Key('edit_notes_${room.id}'),
                        onPressed: onEditNotes,
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Edit'),
                      ),
                    ],
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AgreementColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AgreementColors.border),
                    ),
                    child: Text(
                      room.notes.isEmpty
                          ? 'No inspection notes added yet.'
                          : room.notes,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AgreementColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _SubSectionHeader(
                        title: 'Photographic Records',
                        icon: Icons.photo_camera_outlined,
                      ),
                      TextButton.icon(
                        key: Key('add_photo_${room.id}'),
                        onPressed: onAddPhoto,
                        icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                        label: const Text('Add Photo'),
                      ),
                    ],
                  ),
                  if (room.photos.isEmpty)
                    const Text(
                      'No photographic records attached yet.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AgreementColors.textSecondary,
                      ),
                    )
                  else
                    ...room.photos.map(
                      (photo) => Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AgreementColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AgreementColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AgreementColors.primarySoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.image_outlined,
                                color: AgreementColors.primary,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    photo.caption,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AgreementColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${photo.fileRef} • ${formatAgreementDate(photo.capturedAt)}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AgreementColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AgreementColors.primarySoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                photo.tag.label,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AgreementColors.primary,
                                ),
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

class _SubSectionHeader extends StatelessWidget {
  const _SubSectionHeader({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: AgreementColors.primary),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AgreementColors.primary,
          ),
        ),
      ],
    );
  }
}
