import 'package:material_ui/material_ui.dart';

import '../data/document_reminder_data.dart';
import '../models/agreement_expiry.dart';
import '../models/document_reminder.dart';
import '../theme/app_theme.dart';
import '../widgets/add_document_reminder_dialog.dart';

class DocumentReminderScreen extends StatefulWidget {
  const DocumentReminderScreen({
    super.key,
    this.initialDocuments,
    this.referenceDate,
  });

  final List<TrackedDocument>? initialDocuments;
  final DateTime? referenceDate;

  @override
  State<DocumentReminderScreen> createState() => _DocumentReminderScreenState();
}

class _DocumentReminderScreenState extends State<DocumentReminderScreen> {
  late final DateTime _referenceDate;
  late List<TrackedDocument> _documents;
  NotificationSettings _settings = const NotificationSettings();
  DocumentCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _referenceDate = widget.referenceDate ?? DateTime.now();
    _documents = List<TrackedDocument>.from(
      widget.initialDocuments ??
          DocumentReminderData.sampleDocuments(_referenceDate),
    );
  }

  List<TrackedDocument> get _filteredDocuments {
    final list = _selectedCategory == null
        ? List<TrackedDocument>.from(_documents)
        : _documents.where((d) => d.category == _selectedCategory).toList();
    list.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    return list;
  }

  Future<void> _openAddDialog() async {
    final created = await showDialog<TrackedDocument>(
      context: context,
      builder: (_) => AddDocumentReminderDialog(
        referenceDate: _referenceDate,
        defaultLeadDays: _settings.defaultLeadDays,
      ),
    );
    if (created == null) return;
    setState(() {
      _documents.add(created);
    });
  }

  void _toggleDocReminder(String id, bool enabled) {
    setState(() {
      _documents = _documents
          .map(
            (doc) =>
                doc.id == id ? doc.copyWith(reminderEnabled: enabled) : doc,
          )
          .toList();
    });
  }

  void _updateDocLeadDays(String id, int days) {
    setState(() {
      _documents = _documents
          .map(
            (doc) =>
                doc.id == id ? doc.copyWith(reminderDaysBefore: days) : doc,
          )
          .toList();
    });
  }

  Color _statusBg(DocumentExpiryStatus status) {
    switch (status) {
      case DocumentExpiryStatus.valid:
        return AgreementColors.accentSoft;
      case DocumentExpiryStatus.expiringSoon:
        return AgreementColors.warningBg;
      case DocumentExpiryStatus.expired:
        return const Color(0xFFFCE8E6);
    }
  }

  Color _statusFg(DocumentExpiryStatus status) {
    switch (status) {
      case DocumentExpiryStatus.valid:
        return AgreementColors.accent;
      case DocumentExpiryStatus.expiringSoon:
        return AgreementColors.warningText;
      case DocumentExpiryStatus.expired:
        return const Color(0xFFB3261E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredDocuments;
    final dueAlerts = _documents.dueNotificationsCount(_referenceDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Reminders'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_document_reminder_fab'),
        heroTag: 'document_reminder_fab',
        onPressed: _openAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Document'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _DocStatBadge(
                label: 'Documents',
                value: '${_documents.length}',
                bgColor: AgreementColors.surface,
                fgColor: AgreementColors.textPrimary,
              ),
              _DocStatBadge(
                label: 'Expiring Soon',
                value: '${_documents.expiringSoonCount(_referenceDate)}',
                bgColor: AgreementColors.warningBg,
                fgColor: AgreementColors.warningText,
              ),
              _DocStatBadge(
                label: 'Expired',
                value: '${_documents.expiredCount(_referenceDate)}',
                bgColor: const Color(0xFFFCE8E6),
                fgColor: const Color(0xFFB3261E),
              ),
            ],
          ),
          if (dueAlerts > 0) ...[
            const SizedBox(height: 12),
            Container(
              key: const Key('doc_alerts_banner'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AgreementColors.warningBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AgreementColors.warningText.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_outlined,
                    color: AgreementColors.warningText,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      dueAlerts == 1
                          ? '1 document reminder is active.'
                          : '$dueAlerts document reminders are active.',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AgreementColors.warningText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.tune_outlined,
                        size: 18,
                        color: AgreementColors.primary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Notification Settings',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.primary,
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    key: const Key('setting_push_alerts_switch'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Push Alerts',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Receive device alerts when a document nears expiry',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _settings.pushAlertsEnabled,
                    onChanged: (v) => setState(
                      () => _settings = _settings.copyWith(pushAlertsEnabled: v),
                    ),
                  ),
                  SwitchListTile(
                    key: const Key('setting_email_digest_switch'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Weekly Email Digest',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Summary of upcoming renewals and policy dates',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _settings.emailDigestEnabled,
                    onChanged: (v) => setState(
                      () => _settings = _settings.copyWith(emailDigestEnabled: v),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Default lead time',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      DropdownButton<int>(
                        key: const Key('setting_default_lead_dropdown'),
                        value: _settings.defaultLeadDays,
                        items: const [
                          DropdownMenuItem(value: 7, child: Text('7 days')),
                          DropdownMenuItem(value: 15, child: Text('15 days')),
                          DropdownMenuItem(value: 30, child: Text('30 days')),
                          DropdownMenuItem(value: 60, child: Text('60 days')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(
                              () => _settings =
                                  _settings.copyWith(defaultLeadDays: value),
                            );
                          }
                        },
                      ),
                    ],
                  ),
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
                  key: const Key('doc_filter_all'),
                  label: const Text('All'),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
                for (final category in DocumentCategory.values) ...[
                  FilterChip(
                    key: Key('doc_filter_${category.name}'),
                    label: Text(category.label),
                    selected: _selectedCategory == category,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final doc in filtered) ...[
            _DocumentCard(
              doc: doc,
              referenceDate: _referenceDate,
              statusBg: _statusBg(doc.statusAt(_referenceDate)),
              statusFg: _statusFg(doc.statusAt(_referenceDate)),
              onToggleReminder: (v) => _toggleDocReminder(doc.id, v),
              onLeadDaysChanged: (days) => _updateDocLeadDays(doc.id, days),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.doc,
    required this.referenceDate,
    required this.statusBg,
    required this.statusFg,
    required this.onToggleReminder,
    required this.onLeadDaysChanged,
  });

  final TrackedDocument doc;
  final DateTime referenceDate;
  final Color statusBg;
  final Color statusFg;
  final ValueChanged<bool> onToggleReminder;
  final ValueChanged<int> onLeadDaysChanged;

  @override
  Widget build(BuildContext context) {
    final status = doc.statusAt(referenceDate);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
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
                        doc.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${doc.category.label} • Ref: ${doc.referenceNumber}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AgreementColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    status.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: statusFg,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                Text(
                  'Issued: ${formatAgreementDate(doc.issuedDate)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AgreementColors.textSecondary,
                  ),
                ),
                Text(
                  'Expires: ${formatAgreementDate(doc.expiryDate)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AgreementColors.textPrimary,
                  ),
                ),
                Text(
                  doc.remainingLabel(referenceDate),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: statusFg,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AgreementColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AgreementColors.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.alarm_outlined,
                    size: 16,
                    color: AgreementColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        key: Key('doc_lead_dropdown_${doc.id}'),
                        isDense: true,
                        value: doc.reminderDaysBefore,
                        items: const [
                          DropdownMenuItem(value: 7, child: Text('7 days before')),
                          DropdownMenuItem(value: 15, child: Text('15 days before')),
                          DropdownMenuItem(value: 30, child: Text('30 days before')),
                          DropdownMenuItem(value: 60, child: Text('60 days before')),
                        ],
                        onChanged: doc.reminderEnabled
                            ? (v) {
                                if (v != null) onLeadDaysChanged(v);
                              }
                            : null,
                      ),
                    ),
                  ),
                  Switch(
                    key: Key('doc_reminder_switch_${doc.id}'),
                    value: doc.reminderEnabled,
                    onChanged: onToggleReminder,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocStatBadge extends StatelessWidget {
  const _DocStatBadge({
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
