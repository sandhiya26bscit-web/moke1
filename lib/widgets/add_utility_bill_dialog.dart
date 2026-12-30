import 'package:material_ui/material_ui.dart';

import '../models/utility_bill.dart';

class AddUtilityBillDialog extends StatefulWidget {
  const AddUtilityBillDialog({super.key});

  @override
  State<AddUtilityBillDialog> createState() => _AddUtilityBillDialogState();
}

class _AddUtilityBillDialogState extends State<AddUtilityBillDialog> {
  final _formKey = GlobalKey<FormState>();
  final _providerController = TextEditingController();
  final _amountController = TextEditingController();
  final _unitsController = TextEditingController();
  UtilityType _utilityType = UtilityType.electricity;
  BillPaymentStatus _status = BillPaymentStatus.pending;

  @override
  void dispose() {
    _providerController.dispose();
    _amountController.dispose();
    _unitsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final now = DateTime.now();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;

    final bill = UtilityBill(
      id: 'bill_${now.microsecondsSinceEpoch}',
      utilityType: _utilityType,
      providerName: _providerController.text.trim(),
      amount: amount,
      billingDate: now,
      dueDate: now.add(const Duration(days: 14)),
      paidDate: _status == BillPaymentStatus.paid ? now : null,
      status: _status,
      unitsOrPlan: _unitsController.text.trim(),
    );
    Navigator.of(context).pop(bill);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Utility Bill'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<UtilityType>(
                key: const Key('bill_type_dropdown'),
                initialValue: _utilityType,
                decoration: const InputDecoration(labelText: 'Utility type'),
                items: UtilityType.values
                    .map(
                      (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _utilityType = value);
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('bill_provider_field'),
                controller: _providerController,
                decoration: const InputDecoration(
                  labelText: 'Provider name',
                  hintText: 'e.g. BESCOM Power',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a provider name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('bill_amount_field'),
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Bill amount (₹)',
                  hintText: 'e.g. 1850',
                ),
                validator: (value) {
                  final parsed = double.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid bill amount.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('bill_units_field'),
                controller: _unitsController,
                decoration: const InputDecoration(
                  labelText: 'Units / plan (optional)',
                  hintText: 'e.g. 220 kWh or 300 Mbps',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<BillPaymentStatus>(
                key: const Key('bill_status_dropdown'),
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Payment status'),
                items: BillPaymentStatus.values
                    .map(
                      (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _status = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save_bill_button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
