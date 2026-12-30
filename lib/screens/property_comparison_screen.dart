import 'package:material_ui/material_ui.dart';

import '../data/property_comparison_data.dart';
import '../models/payment_reminder.dart';
import '../models/property_comparison.dart';
import '../theme/app_theme.dart';
import '../widgets/add_property_option_dialog.dart';

class PropertyComparisonScreen extends StatefulWidget {
  const PropertyComparisonScreen({
    super.key,
    this.initialProperties,
  });

  final List<RentalPropertyOption>? initialProperties;

  @override
  State<PropertyComparisonScreen> createState() =>
      _PropertyComparisonScreenState();
}

class _PropertyComparisonScreenState extends State<PropertyComparisonScreen> {
  late List<RentalPropertyOption> _properties;

  @override
  void initState() {
    super.initState();
    _properties = List<RentalPropertyOption>.from(
      widget.initialProperties ?? PropertyComparisonData.sampleProperties(),
    );
  }

  void _toggleSelection(String id, bool selected) {
    setState(() {
      _properties = _properties
          .map(
            (p) => p.id == id ? p.copyWith(isSelected: selected) : p,
          )
          .toList();
    });
  }

  Future<void> _openAddDialog() async {
    final created = await showDialog<RentalPropertyOption>(
      context: context,
      builder: (_) => const AddPropertyOptionDialog(),
    );
    if (created == null) return;
    setState(() {
      _properties.add(created);
    });
  }

  @override
  Widget build(BuildContext context) {
    final selected = _properties.selectedProperties;
    final lowestOutlay = _properties.lowestMonthlyOutlay;
    final lowestDeposit = _properties.lowestDeposit;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Property Comparison'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_property_option_fab'),
        heroTag: 'property_comparison_fab',
        onPressed: _openAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Property'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
        children: [
          const Text(
            'Select properties to compare side by side',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AgreementColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _properties.map((property) {
              return FilterChip(
                key: Key('compare_chip_${property.id}'),
                label: Text(property.name),
                selected: property.isSelected,
                onSelected: (value) => _toggleSelection(property.id, value),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          if (selected.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Center(
                  child: Text(
                    'Select at least one property above to view comparison.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                ),
              ),
            )
          else ...[
            if (lowestOutlay != null && lowestDeposit != null)
              Card(
                color: AgreementColors.accentSoft,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.insights_outlined,
                            size: 18,
                            color: AgreementColors.accent,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Comparison Highlights',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AgreementColors.accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Lowest monthly expense: ${lowestOutlay.name} (${formatPaymentAmount(lowestOutlay.totalMonthlyExpense)}/mo)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Lowest security deposit: ${lowestDeposit.name} (${formatPaymentAmount(lowestDeposit.securityDeposit)})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final property in selected) ...[
                    SizedBox(
                      width: 240,
                      child: _PropertyCompareColumn(
                        property: property,
                        isBestMonthly: lowestOutlay?.id == property.id &&
                            selected.length > 1,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PropertyCompareColumn extends StatelessWidget {
  const _PropertyCompareColumn({
    required this.property,
    required this.isBestMonthly,
  });

  final RentalPropertyOption property;
  final bool isBestMonthly;

  @override
  Widget build(BuildContext context) {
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
                  child: Text(
                    property.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AgreementColors.textPrimary,
                    ),
                  ),
                ),
                if (isBestMonthly)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AgreementColors.accentSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Best Value',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AgreementColors.accent,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              property.configuration,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AgreementColors.primary,
              ),
            ),
            const Divider(height: 20, color: AgreementColors.border),
            _CompareField(
              label: 'Location',
              value: '${property.locality}\n${property.distanceToTransit}',
            ),
            _CompareField(
              label: 'Monthly Rent',
              value: formatPaymentAmount(property.monthlyRent),
            ),
            _CompareField(
              label: 'Security Deposit',
              value: formatPaymentAmount(property.securityDeposit),
            ),
            _CompareField(
              label: 'Maintenance',
              value: formatPaymentAmount(property.maintenanceFee),
            ),
            _CompareField(
              label: 'Est. Utilities',
              value: formatPaymentAmount(property.estimatedUtilities),
            ),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 4, bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AgreementColors.primarySoft.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Monthly Expense',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AgreementColors.primary,
                    ),
                  ),
                  Text(
                    formatPaymentAmount(property.totalMonthlyExpense),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AgreementColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            _CompareField(
              label: 'Upfront Move-in',
              value: formatPaymentAmount(property.upfrontMoveInCost),
            ),
            const Text(
              'Facilities',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AgreementColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: property.facilities
                  .map(
                    (f) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AgreementColors.background,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AgreementColors.border),
                      ),
                      child: Text(
                        f,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompareField extends StatelessWidget {
  const _CompareField({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AgreementColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AgreementColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
