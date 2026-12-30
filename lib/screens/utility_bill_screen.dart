import 'package:material_ui/material_ui.dart';

import '../data/utility_bill_data.dart';
import '../models/payment_reminder.dart';
import '../models/utility_bill.dart';
import '../theme/app_theme.dart';
import '../widgets/add_utility_bill_dialog.dart';
import '../widgets/utility_bill_card.dart';

class UtilityBillTrackerScreen extends StatefulWidget {
  const UtilityBillTrackerScreen({
    super.key,
    this.initialBills,
  });

  final List<UtilityBill>? initialBills;

  @override
  State<UtilityBillTrackerScreen> createState() =>
      _UtilityBillTrackerScreenState();
}

class _UtilityBillTrackerScreenState extends State<UtilityBillTrackerScreen> {
  late List<UtilityBill> _bills;
  UtilityType? _selectedType;
  BillPaymentStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _bills = List<UtilityBill>.from(
      widget.initialBills ?? UtilityBillData.sampleBills(),
    );
  }

  List<UtilityBill> get _filteredBills {
    return _bills.where((bill) {
      if (_selectedType != null && bill.utilityType != _selectedType) {
        return false;
      }
      if (_selectedStatus != null && bill.status != _selectedStatus) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> _openAddDialog() async {
    final created = await showDialog<UtilityBill>(
      context: context,
      builder: (_) => const AddUtilityBillDialog(),
    );
    if (created == null) return;
    setState(() {
      _bills.insert(0, created);
    });
  }

  void _togglePaid(String id) {
    setState(() {
      _bills = _bills.map((bill) {
        if (bill.id != id) return bill;
        if (bill.status == BillPaymentStatus.paid) {
          return bill.copyWith(
            status: BillPaymentStatus.pending,
            clearPaidDate: true,
          );
        }
        return bill.copyWith(
          status: BillPaymentStatus.paid,
          paidDate: DateTime.now(),
        );
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredBills;
    final grouped = filtered.groupedByMonth();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Utility Bill Tracker'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_utility_bill_fab'),
        heroTag: 'utility_bill_fab',
        onPressed: _openAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Bill'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _BillStat(
                label: 'Total Billed',
                value: formatPaymentAmount(_bills.totalAmount),
                bgColor: AgreementColors.surface,
                fgColor: AgreementColors.textPrimary,
              ),
              _BillStat(
                label: 'Paid',
                value: formatPaymentAmount(_bills.paidAmount),
                bgColor: AgreementColors.accentSoft,
                fgColor: AgreementColors.accent,
              ),
              _BillStat(
                label: 'Unpaid',
                value: formatPaymentAmount(_bills.unpaidAmount),
                bgColor: const Color(0xFFFCE8E6),
                fgColor: const Color(0xFFB3261E),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  key: const Key('bill_type_all'),
                  label: const Text('All Utilities'),
                  selected: _selectedType == null,
                  onSelected: (_) => setState(() => _selectedType = null),
                ),
                const SizedBox(width: 8),
                for (final type in UtilityType.values) ...[
                  FilterChip(
                    key: Key('bill_type_${type.name}'),
                    label: Text(type.label),
                    selected: _selectedType == type,
                    onSelected: (_) => setState(() => _selectedType = type),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  key: const Key('bill_status_all'),
                  label: const Text('All Status'),
                  selected: _selectedStatus == null,
                  onSelected: (_) => setState(() => _selectedStatus = null),
                ),
                const SizedBox(width: 8),
                for (final status in BillPaymentStatus.values) ...[
                  FilterChip(
                    key: Key('bill_status_${status.name}'),
                    label: Text(status.label),
                    selected: _selectedStatus == status,
                    onSelected: (_) => setState(() => _selectedStatus = status),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (grouped.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Center(
                  child: Text(
                    'No utility bills match your filters.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                ),
              ),
            )
          else
            for (final entry in grouped.entries) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8, left: 2, right: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatCalendarMonth(entry.key),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AgreementColors.primary,
                      ),
                    ),
                    Text(
                      '${entry.value.length} bills • ${formatPaymentAmount(entry.value.totalAmount)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AgreementColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              for (final bill in entry.value) ...[
                UtilityBillCard(
                  bill: bill,
                  onTogglePaid: () => _togglePaid(bill.id),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),
            ],
        ],
      ),
    );
  }
}

class _BillStat extends StatelessWidget {
  const _BillStat({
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
