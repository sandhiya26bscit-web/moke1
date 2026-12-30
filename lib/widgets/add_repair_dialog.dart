import 'package:material_ui/material_ui.dart';

import '../models/repair_record.dart';

class AddRepairDialog extends StatefulWidget {
  const AddRepairDialog({super.key});

  @override
  State<AddRepairDialog> createState() => _AddRepairDialogState();
}

class _AddRepairDialogState extends State<AddRepairDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _areaController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _expenseController = TextEditingController();
  final _workSummaryController = TextEditingController();
  RepairPaidBy _paidBy = RepairPaidBy.landlord;
  RepairStatus _status = RepairStatus.pending;

  @override
  void dispose() {
    _titleController.dispose();
    _areaController.dispose();
    _descriptionController.dispose();
    _expenseController.dispose();
    _workSummaryController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final now = DateTime.now();
    final amount = double.tryParse(_expenseController.text.trim()) ?? 0;

    final record = RepairRecord(
      id: 'rep_${now.microsecondsSinceEpoch}',
      problemTitle: _titleController.text.trim(),
      area: _areaController.text.trim(),
      description: _descriptionController.text.trim(),
      reportedDate: now,
      repairDate: _status == RepairStatus.completed ? now : null,
      expenseAmount: amount,
      paidBy: _paidBy,
      status: _status,
      workSummary: _workSummaryController.text.trim(),
    );
    Navigator.of(context).pop(record);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Repair Record'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('repair_title_field'),
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Reported problem',
                  hintText: 'e.g. Geyser thermostat issue',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter the reported problem.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('repair_area_field'),
                controller: _areaController,
                decoration: const InputDecoration(
                  labelText: 'Room / area',
                  hintText: 'e.g. Kitchen',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter the room or area.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('repair_description_field'),
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Problem details',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter problem details.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('repair_expense_field'),
                controller: _expenseController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Maintenance expense (₹)',
                  hintText: 'e.g. 1200',
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  final parsed = double.tryParse(text);
                  if (parsed == null || parsed < 0) {
                    return 'Enter a valid expense amount.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<RepairPaidBy>(
                key: const Key('repair_paid_by_dropdown'),
                initialValue: _paidBy,
                decoration: const InputDecoration(labelText: 'Paid by'),
                items: RepairPaidBy.values
                    .map(
                      (p) => DropdownMenuItem(value: p, child: Text(p.label)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _paidBy = value);
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<RepairStatus>(
                key: const Key('repair_status_dropdown'),
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: RepairStatus.values
                    .map(
                      (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _status = value);
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('repair_work_summary_field'),
                controller: _workSummaryController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Completed work / notes (optional)',
                ),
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
          key: const Key('save_repair_button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
