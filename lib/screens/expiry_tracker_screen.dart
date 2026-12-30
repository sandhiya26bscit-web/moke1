import 'package:material_ui/material_ui.dart';

import '../data/agreement_expiry_data.dart';
import '../l10n/app_localizations.dart';
import '../models/agreement_expiry.dart';
import '../theme/app_theme.dart';
import '../widgets/add_agreement_dialog.dart';
import '../widgets/expiry_tracker_card.dart';
import 'payment_calendar_screen.dart';
import 'rental_timeline_screen.dart';

class ExpiryTrackerScreen extends StatefulWidget {
  const ExpiryTrackerScreen({
    super.key,
    this.initialAgreements,
    this.referenceDate,
  });

  final List<TrackedAgreement>? initialAgreements;
  final DateTime? referenceDate;

  @override
  State<ExpiryTrackerScreen> createState() => _ExpiryTrackerScreenState();
}

class _ExpiryTrackerScreenState extends State<ExpiryTrackerScreen> {
  late final DateTime _referenceDate;
  late List<TrackedAgreement> _agreements;
  AgreementStatus? _selectedFilter;

  @override
  void initState() {
    super.initState();
    _referenceDate = widget.referenceDate ?? DateTime.now();
    _agreements = List<TrackedAgreement>.from(
      widget.initialAgreements ??
          AgreementExpiryData.sampleAgreements(_referenceDate),
    );
  }

  List<TrackedAgreement> get _filteredAgreements {
    final items = _selectedFilter == null
        ? List<TrackedAgreement>.from(_agreements)
        : _agreements
            .where((item) => item.statusAt(_referenceDate) == _selectedFilter)
            .toList();

    items.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    return items;
  }

  int _countByStatus(AgreementStatus status) {
    return _agreements
        .where((item) => item.statusAt(_referenceDate) == status)
        .length;
  }

  int get _dueRemindersCount {
    return _agreements
        .where((item) => item.shouldShowReminder(_referenceDate))
        .length;
  }

  Future<void> _openAddDialog() async {
    final created = await showDialog<TrackedAgreement>(
      context: context,
      builder: (_) => AddAgreementDialog(referenceDate: _referenceDate),
    );
    if (created == null) return;
    setState(() {
      _agreements.add(created);
    });
  }

  void _toggleReminder(String id, bool enabled) {
    setState(() {
      _agreements = _agreements
          .map(
            (item) =>
                item.id == id ? item.copyWith(reminderEnabled: enabled) : item,
          )
          .toList();
    });
  }

  void _toggleRenewed(String id) {
    setState(() {
      _agreements = _agreements
          .map(
            (item) => item.id == id
                ? item.copyWith(isRenewed: !item.isRenewed)
                : item,
          )
          .toList();
    });
  }

  void _deleteAgreement(String id) {
    setState(() {
      _agreements.removeWhere((item) => item.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredAgreements;
    final dueReminders = _dueRemindersCount;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.expiryTrackerTitle),
        actions: [
          IconButton(
            key: const Key('open_rental_timeline_button'),
            tooltip: 'Rental Timeline',
            icon: const Icon(Icons.timeline_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const RentalTimelineScreen(),
                ),
              );
            },
          ),
          IconButton(
            key: const Key('open_payment_calendar_button'),
            tooltip: 'Payment Calendar',
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PaymentCalendarScreen(),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_agreement_fab'),
        heroTag: 'expiry_tracker_fab',
        onPressed: _openAddDialog,
        icon: const Icon(Icons.add),
        label: Text(l10n.addAgreement),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
        children: [
          _SummaryStrip(
            total: _agreements.length,
            active: _countByStatus(AgreementStatus.active),
            expiringSoon: _countByStatus(AgreementStatus.expiringSoon),
            expired: _countByStatus(AgreementStatus.expired),
            renewed: _countByStatus(AgreementStatus.renewed),
          ),
          if (dueReminders > 0) ...[
            const SizedBox(height: 12),
            Container(
              key: const Key('renewal_reminders_banner'),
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
                      dueReminders == 1
                          ? '1 renewal reminder requires attention.'
                          : '$dueReminders renewal reminders require attention.',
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  key: const Key('filter_chip_all'),
                  label: const Text('All'),
                  selected: _selectedFilter == null,
                  onSelected: (_) => setState(() => _selectedFilter = null),
                ),
                const SizedBox(width: 8),
                for (final status in AgreementStatus.values) ...[
                  FilterChip(
                    key: Key('filter_chip_${status.name}'),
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
                child: Column(
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      size: 38,
                      color: AgreementColors.textSecondary,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'No agreements match this status filter.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AgreementColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final agreement in filtered) ...[
              ExpiryTrackerCard(
                agreement: agreement,
                referenceDate: _referenceDate,
                onToggleReminder: (enabled) =>
                    _toggleReminder(agreement.id, enabled),
                onToggleRenewed: () => _toggleRenewed(agreement.id),
                onDelete: () => _deleteAgreement(agreement.id),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({
    required this.total,
    required this.active,
    required this.expiringSoon,
    required this.expired,
    required this.renewed,
  });

  final int total;
  final int active;
  final int expiringSoon;
  final int expired;
  final int renewed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _StatBadge(
          label: 'Total',
          value: '$total',
          bgColor: AgreementColors.surface,
          fgColor: AgreementColors.textPrimary,
        ),
        _StatBadge(
          label: 'Active',
          value: '$active',
          bgColor: AgreementColors.accentSoft,
          fgColor: AgreementColors.accent,
        ),
        _StatBadge(
          label: 'Expiring Soon',
          value: '$expiringSoon',
          bgColor: AgreementColors.warningBg,
          fgColor: AgreementColors.warningText,
        ),
        _StatBadge(
          label: 'Expired',
          value: '$expired',
          bgColor: const Color(0xFFFCE8E6),
          fgColor: const Color(0xFFB3261E),
        ),
        _StatBadge(
          label: 'Renewed',
          value: '$renewed',
          bgColor: AgreementColors.primarySoft,
          fgColor: AgreementColors.primary,
        ),
      ],
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({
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
