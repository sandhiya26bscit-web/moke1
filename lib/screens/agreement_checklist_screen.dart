import 'package:material_ui/material_ui.dart';

import '../data/agreement_checklist_data.dart';
import '../models/agreement_checklist.dart';
import '../theme/app_theme.dart';
import 'document_reminder_screen.dart';

class RentalAgreementChecklistScreen extends StatefulWidget {
  const RentalAgreementChecklistScreen({
    super.key,
    this.initialItems,
  });

  final List<ChecklistItem>? initialItems;

  @override
  State<RentalAgreementChecklistScreen> createState() =>
      _RentalAgreementChecklistScreenState();
}

class _RentalAgreementChecklistScreenState
    extends State<RentalAgreementChecklistScreen> {
  late List<ChecklistItem> _items;
  ChecklistSection? _selectedSection;

  @override
  void initState() {
    super.initState();
    _items = List<ChecklistItem>.from(
      widget.initialItems ?? AgreementChecklistData.defaultItems(),
    );
  }

  void _toggleItem(String id, bool checked) {
    setState(() {
      _items = _items
          .map(
            (item) => item.id == id ? item.copyWith(isCompleted: checked) : item,
          )
          .toList();
    });
  }

  void _resetAll() {
    setState(() {
      _items = _items.map((item) => item.copyWith(isCompleted: false)).toList();
    });
  }

  List<ChecklistSection> get _visibleSections {
    if (_selectedSection != null) return [_selectedSection!];
    return ChecklistSection.values;
  }

  @override
  Widget build(BuildContext context) {
    final completed = _items.completedCount;
    final total = _items.length;
    final ready = _items.isReadyToFinalize;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agreement Checklist'),
        actions: [
          IconButton(
            key: const Key('open_document_reminders_button'),
            tooltip: 'Document Reminders',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DocumentReminderScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: ready
                ? AgreementColors.accentSoft
                : AgreementColors.primarySoft.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Verification Progress',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      if (completed > 0)
                        TextButton(
                          key: const Key('reset_checklist_button'),
                          onPressed: _resetAll,
                          child: const Text('Reset'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$completed of $total items completed',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AgreementColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Required: ${_items.completedRequiredCount}/${_items.requiredCount}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: _items.progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(999),
                    backgroundColor: AgreementColors.surface,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AgreementColors.accent,
                    ),
                  ),
                  if (ready) ...[
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        Icon(
                          Icons.verified_outlined,
                          size: 18,
                          color: AgreementColors.accent,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Ready to finalize',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AgreementColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  key: const Key('checklist_filter_all'),
                  label: const Text('All'),
                  selected: _selectedSection == null,
                  onSelected: (_) => setState(() => _selectedSection = null),
                ),
                const SizedBox(width: 8),
                for (final section in ChecklistSection.values) ...[
                  FilterChip(
                    key: Key('checklist_filter_${section.name}'),
                    label: Text(section.label),
                    selected: _selectedSection == section,
                    onSelected: (_) =>
                        setState(() => _selectedSection = section),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final section in _visibleSections) ...[
            _SectionGroup(
              section: section,
              items: _items.forSection(section),
              onToggle: _toggleItem,
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _SectionGroup extends StatelessWidget {
  const _SectionGroup({
    required this.section,
    required this.items,
    required this.onToggle,
  });

  final ChecklistSection section;
  final List<ChecklistItem> items;
  final void Function(String id, bool checked) onToggle;

  @override
  Widget build(BuildContext context) {
    final done = items.completedCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, left: 2, right: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                section.label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AgreementColors.primary,
                ),
              ),
              Text(
                '$done/${items.length}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AgreementColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        for (final item in items) ...[
          Card(
            child: CheckboxListTile(
              key: Key('checklist_tile_${item.id}'),
              value: item.isCompleted,
              onChanged: (value) => onToggle(item.id, value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AgreementColors.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        decoration: item.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: item.isCompleted
                            ? AgreementColors.textSecondary
                            : AgreementColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: item.isRequired
                          ? AgreementColors.primarySoft
                          : AgreementColors.accentSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.isRequired ? 'Required' : 'Optional',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: item.isRequired
                            ? AgreementColors.primary
                            : AgreementColors.accent,
                      ),
                    ),
                  ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  item.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AgreementColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
