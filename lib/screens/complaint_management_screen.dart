import 'package:material_ui/material_ui.dart';

import '../data/complaint_data.dart';
import '../l10n/app_localizations.dart';
import '../models/complaint.dart';
import '../theme/app_theme.dart';
import '../widgets/complaint_card.dart';
import '../widgets/complaint_dialogs.dart';
import 'tenant_feedback_screen.dart';

class ComplaintManagementScreen extends StatefulWidget {
  const ComplaintManagementScreen({
    super.key,
    this.initialComplaints,
  });

  final List<PropertyComplaint>? initialComplaints;

  @override
  State<ComplaintManagementScreen> createState() =>
      _ComplaintManagementScreenState();
}

class _ComplaintManagementScreenState extends State<ComplaintManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _expandedIds = {};
  late List<PropertyComplaint> _complaints;
  ComplaintStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _complaints = List<PropertyComplaint>.from(
      widget.initialComplaints ?? ComplaintData.sampleComplaints(),
    );
    if (_complaints.isNotEmpty) {
      _expandedIds.add(_complaints.first.id);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PropertyComplaint> get _filteredComplaints {
    final query = _searchController.text.trim().toLowerCase();
    return _complaints.where((item) {
      final statusMatches =
          _selectedStatus == null || item.status == _selectedStatus;
      if (!statusMatches) return false;
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.location.toLowerCase().contains(query) ||
          item.category.label.toLowerCase().contains(query);
    }).toList();
  }

  int _countByStatus(ComplaintStatus status) {
    return _complaints.where((c) => c.status == status).length;
  }

  Future<void> _openSubmitDialog() async {
    final created = await showDialog<PropertyComplaint>(
      context: context,
      builder: (_) => const SubmitComplaintDialog(),
    );
    if (created == null) return;
    setState(() {
      _complaints.insert(0, created);
      _expandedIds.add(created.id);
    });
  }

  Future<void> _openAddNoteDialog(PropertyComplaint complaint) async {
    final note = await showDialog<ComplaintNote>(
      context: context,
      builder: (_) => AddComplaintNoteDialog(complaintTitle: complaint.title),
    );
    if (note == null) return;
    setState(() {
      _complaints = _complaints
          .map(
            (item) => item.id == complaint.id
                ? item.copyWith(
                    updatedAt: DateTime.now(),
                    notes: [...item.notes, note],
                  )
                : item,
          )
          .toList();
    });
  }

  void _updateStatus(String id, ComplaintStatus status) {
    setState(() {
      _complaints = _complaints
          .map(
            (item) => item.id == id
                ? item.copyWith(status: status, updatedAt: DateTime.now())
                : item,
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredComplaints;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.complaintsTitle),
        actions: [
          IconButton(
            key: const Key('open_tenant_feedback_button'),
            tooltip: 'Tenant Feedback',
            icon: const Icon(Icons.rate_review_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const TenantFeedbackScreen(),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('submit_complaint_fab'),
        heroTag: 'complaint_management_fab',
        onPressed: _openSubmitDialog,
        icon: const Icon(Icons.add),
        label: Text(l10n.submitComplaint),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ComplaintStat(
                label: 'Total',
                value: '${_complaints.length}',
                bgColor: AgreementColors.surface,
                fgColor: AgreementColors.textPrimary,
              ),
              _ComplaintStat(
                label: 'Open',
                value: '${_countByStatus(ComplaintStatus.open)}',
                bgColor: const Color(0xFFFCE8E6),
                fgColor: const Color(0xFFB3261E),
              ),
              _ComplaintStat(
                label: 'In Progress',
                value: '${_countByStatus(ComplaintStatus.inProgress)}',
                bgColor: AgreementColors.warningBg,
                fgColor: AgreementColors.warningText,
              ),
              _ComplaintStat(
                label: 'Resolved',
                value: '${_countByStatus(ComplaintStatus.resolved)}',
                bgColor: AgreementColors.accentSoft,
                fgColor: AgreementColors.accent,
              ),
              _ComplaintStat(
                label: 'Closed',
                value: '${_countByStatus(ComplaintStatus.closed)}',
                bgColor: AgreementColors.primarySoft,
                fgColor: AgreementColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('complaint_search_field'),
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search complaints by title, location, or category',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      key: const Key('complaint_search_clear'),
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  key: const Key('complaint_filter_all'),
                  label: const Text('All'),
                  selected: _selectedStatus == null,
                  onSelected: (_) => setState(() => _selectedStatus = null),
                ),
                const SizedBox(width: 8),
                for (final status in ComplaintStatus.values) ...[
                  FilterChip(
                    key: Key('complaint_filter_${status.name}'),
                    label: Text(status.label),
                    selected: _selectedStatus == status,
                    onSelected: (_) => setState(() => _selectedStatus = status),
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
                    'No complaints match your current filter.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                ),
              ),
            )
          else
            for (final complaint in filtered) ...[
              ComplaintCard(
                complaint: complaint,
                isExpanded: _expandedIds.contains(complaint.id),
                onToggleExpand: () {
                  setState(() {
                    if (!_expandedIds.add(complaint.id)) {
                      _expandedIds.remove(complaint.id);
                    }
                  });
                },
                onStatusChanged: (status) =>
                    _updateStatus(complaint.id, status),
                onAddNote: () => _openAddNoteDialog(complaint),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _ComplaintStat extends StatelessWidget {
  const _ComplaintStat({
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
              fontSize: 15,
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
