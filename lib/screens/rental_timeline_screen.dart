import 'package:material_ui/material_ui.dart';

import '../data/rental_timeline_data.dart';
import '../models/agreement_expiry.dart';
import '../models/rental_timeline.dart';
import '../theme/app_theme.dart';
import '../widgets/add_timeline_event_dialog.dart';

class RentalTimelineScreen extends StatefulWidget {
  const RentalTimelineScreen({
    super.key,
    this.initialEvents,
    this.referenceDate,
  });

  final List<RentalTimelineEvent>? initialEvents;
  final DateTime? referenceDate;

  @override
  State<RentalTimelineScreen> createState() => _RentalTimelineScreenState();
}

class _RentalTimelineScreenState extends State<RentalTimelineScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final DateTime _referenceDate;
  late List<RentalTimelineEvent> _events;
  TimelineEventType? _selectedType;

  @override
  void initState() {
    super.initState();
    _referenceDate = widget.referenceDate ?? DateTime.now();
    _events = List<RentalTimelineEvent>.from(
      widget.initialEvents ?? RentalTimelineData.sampleEvents(_referenceDate),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddDialog() async {
    final created = await showDialog<RentalTimelineEvent>(
      context: context,
      builder: (_) => AddTimelineEventDialog(referenceDate: _referenceDate),
    );
    if (created == null) return;
    setState(() {
      _events.add(created);
    });
  }

  void _toggleCompleted(String id) {
    setState(() {
      _events = _events.map((event) {
        if (event.id != id) return event;
        final nextStatus = event.status == TimelineEventStatus.completed
            ? TimelineEventStatus.upcoming
            : TimelineEventStatus.completed;
        return event.copyWith(status: nextStatus);
      }).toList();
    });
  }

  Color _typeColor(TimelineEventType type) {
    switch (type) {
      case TimelineEventType.agreement:
        return AgreementColors.primary;
      case TimelineEventType.payment:
        return const Color(0xFF00695C);
      case TimelineEventType.inspection:
        return const Color(0xFF512DA8);
      case TimelineEventType.maintenance:
        return AgreementColors.warningText;
      case TimelineEventType.activity:
        return AgreementColors.accent;
    }
  }

  IconData _typeIcon(TimelineEventType type) {
    switch (type) {
      case TimelineEventType.agreement:
        return Icons.description_outlined;
      case TimelineEventType.payment:
        return Icons.payments_outlined;
      case TimelineEventType.inspection:
        return Icons.fact_check_outlined;
      case TimelineEventType.maintenance:
        return Icons.build_outlined;
      case TimelineEventType.activity:
        return Icons.flag_outlined;
    }
  }

  Color _statusBg(TimelineEventStatus status) {
    switch (status) {
      case TimelineEventStatus.completed:
        return AgreementColors.accentSoft;
      case TimelineEventStatus.upcoming:
        return AgreementColors.primarySoft;
      case TimelineEventStatus.dueSoon:
        return AgreementColors.warningBg;
    }
  }

  Color _statusFg(TimelineEventStatus status) {
    switch (status) {
      case TimelineEventStatus.completed:
        return AgreementColors.accent;
      case TimelineEventStatus.upcoming:
        return AgreementColors.primary;
      case TimelineEventStatus.dueSoon:
        return AgreementColors.warningText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _events.filterAndSort(
      type: _selectedType,
      query: _searchController.text,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rental Timeline'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_timeline_event_fab'),
        heroTag: 'rental_timeline_fab',
        onPressed: _openAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Event'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _TimelineStat(
                label: 'Events',
                value: '${_events.length}',
                bgColor: AgreementColors.surface,
                fgColor: AgreementColors.textPrimary,
              ),
              _TimelineStat(
                label: 'Upcoming',
                value: '${_events.upcomingCount}',
                bgColor: AgreementColors.warningBg,
                fgColor: AgreementColors.warningText,
              ),
              _TimelineStat(
                label: 'Completed',
                value: '${_events.completedCount}',
                bgColor: AgreementColors.accentSoft,
                fgColor: AgreementColors.accent,
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('timeline_search_field'),
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search timeline events, dates, or references...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      key: const Key('timeline_search_clear'),
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  key: const Key('timeline_filter_all'),
                  label: const Text('All'),
                  selected: _selectedType == null,
                  onSelected: (_) => setState(() => _selectedType = null),
                ),
                const SizedBox(width: 8),
                for (final type in TimelineEventType.values) ...[
                  FilterChip(
                    key: Key('timeline_filter_${type.name}'),
                    label: Text(type.label),
                    selected: _selectedType == type,
                    onSelected: (_) => setState(() => _selectedType = type),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Center(
                  child: Text(
                    'No timeline events match your filters.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < filtered.length; i++) ...[
              _TimelineRow(
                event: filtered[i],
                isLast: i == filtered.length - 1,
                typeColor: _typeColor(filtered[i].type),
                typeIcon: _typeIcon(filtered[i].type),
                statusBg: _statusBg(filtered[i].status),
                statusFg: _statusFg(filtered[i].status),
                onToggleCompleted: () => _toggleCompleted(filtered[i].id),
              ),
            ],
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.event,
    required this.isLast,
    required this.typeColor,
    required this.typeIcon,
    required this.statusBg,
    required this.statusFg,
    required this.onToggleCompleted,
  });

  final RentalTimelineEvent event;
  final bool isLast;
  final Color typeColor;
  final IconData typeIcon;
  final Color statusBg;
  final Color statusFg;
  final VoidCallback onToggleCompleted;

  @override
  Widget build(BuildContext context) {
    final isCompleted = event.status == TimelineEventStatus.completed;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(color: typeColor, width: 1.5),
                  ),
                  child: Icon(typeIcon, size: 15, color: typeColor),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AgreementColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            formatAgreementDate(event.date),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: typeColor,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              event.status.label,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: statusFg,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        event.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        event.description,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: AgreementColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AgreementColors.background,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AgreementColors.border),
                            ),
                            child: Text(
                              event.type.label,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AgreementColors.textPrimary,
                              ),
                            ),
                          ),
                          if (event.referenceLabel.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                event.referenceLabel,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AgreementColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          TextButton(
                            key: Key('toggle_timeline_${event.id}'),
                            onPressed: onToggleCompleted,
                            child: Text(
                              isCompleted ? 'Reopen' : 'Complete',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineStat extends StatelessWidget {
  const _TimelineStat({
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
