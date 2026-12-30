import 'package:material_ui/material_ui.dart';

import '../data/repair_history_data.dart';
import '../l10n/app_localizations.dart';
import '../models/repair_record.dart';
import '../theme/app_theme.dart';
import '../widgets/add_repair_dialog.dart';
import '../widgets/repair_record_card.dart';

class RepairHistoryScreen extends StatefulWidget {
  const RepairHistoryScreen({
    super.key,
    this.initialRecords,
  });

  final List<RepairRecord>? initialRecords;

  @override
  State<RepairHistoryScreen> createState() => _RepairHistoryScreenState();
}

class _RepairHistoryScreenState extends State<RepairHistoryScreen> {
  late List<RepairRecord> _records;
  RepairStatus? _selectedFilter;

  @override
  void initState() {
    super.initState();
    _records = List<RepairRecord>.from(
      widget.initialRecords ?? RepairHistoryData.sampleRecords(),
    );
  }

  List<RepairRecord> get _filteredRecords {
    final list = _selectedFilter == null
        ? List<RepairRecord>.from(_records)
        : _records.where((r) => r.status == _selectedFilter).toList();
    list.sort((a, b) => b.reportedDate.compareTo(a.reportedDate));
    return list;
  }

  Future<void> _openAddDialog() async {
    final created = await showDialog<RepairRecord>(
      context: context,
      builder: (_) => const AddRepairDialog(),
    );
    if (created == null) return;
    setState(() {
      _records.insert(0, created);
    });
  }

  void _toggleCompleted(String id) {
    setState(() {
      _records = _records.map((record) {
        if (record.id != id) return record;
        if (record.status == RepairStatus.completed) {
          return record.copyWith(
            status: RepairStatus.pending,
            clearRepairDate: true,
          );
        }
        return record.copyWith(
          status: RepairStatus.completed,
          repairDate: DateTime.now(),
        );
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredRecords;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.repairHistoryTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_repair_fab'),
        heroTag: 'repair_history_fab',
        onPressed: _openAddDialog,
        icon: const Icon(Icons.add),
        label: Text(l10n.addRepair),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ExpenseStatBadge(
                label: 'Repairs',
                value: '${_records.length}',
                bgColor: AgreementColors.surface,
                fgColor: AgreementColors.textPrimary,
              ),
              _ExpenseStatBadge(
                label: 'Pending',
                value: '${_records.pendingCount}',
                bgColor: const Color(0xFFFCE8E6),
                fgColor: const Color(0xFFB3261E),
              ),
              _ExpenseStatBadge(
                label: 'Completed',
                value: '${_records.completedCount}',
                bgColor: AgreementColors.accentSoft,
                fgColor: AgreementColors.accent,
              ),
              _ExpenseStatBadge(
                label: 'Expenses',
                value: formatRepairExpense(_records.totalExpenses),
                bgColor: AgreementColors.primarySoft,
                fgColor: AgreementColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  key: const Key('repair_filter_all'),
                  label: const Text('All'),
                  selected: _selectedFilter == null,
                  onSelected: (_) => setState(() => _selectedFilter = null),
                ),
                const SizedBox(width: 8),
                for (final status in RepairStatus.values) ...[
                  FilterChip(
                    key: Key('repair_filter_${status.name}'),
                    label: Text(status.label),
                    selected: _selectedFilter == status,
                    onSelected: (_) => setState(() => _selectedFilter = status),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Center(
                  child: Text(
                    'No repair records match this filter.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                ),
              ),
            )
          else
            for (final record in filtered) ...[
              RepairRecordCard(
                record: record,
                onToggleCompleted: () => _toggleCompleted(record.id),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _ExpenseStatBadge extends StatelessWidget {
  const _ExpenseStatBadge({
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
