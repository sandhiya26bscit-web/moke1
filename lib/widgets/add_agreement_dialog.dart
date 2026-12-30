import 'package:material_ui/material_ui.dart';

import '../models/agreement_expiry.dart';

class AddAgreementDialog extends StatefulWidget {
  const AddAgreementDialog({
    super.key,
    required this.referenceDate,
  });

  final DateTime referenceDate;

  @override
  State<AddAgreementDialog> createState() => _AddAgreementDialogState();
}

class _AddAgreementDialogState extends State<AddAgreementDialog> {
  final _formKey = GlobalKey<FormState>();
  final _propertyController = TextEditingController();
  final _tenantController = TextEditingController();
  late DateTime _startDate;
  late DateTime _expiryDate;
  int _reminderDays = 30;
  String? _dateError;

  @override
  void initState() {
    super.initState();
    final ref = DateTime(
      widget.referenceDate.year,
      widget.referenceDate.month,
      widget.referenceDate.day,
    );
    _startDate = ref;
    _expiryDate = ref.add(const Duration(days: 330));
  }

  @override
  void dispose() {
    _propertyController.dispose();
    _tenantController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _expiryDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _expiryDate = picked;
      }
      _dateError = null;
    });
  }

  void _submit() {
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!_expiryDate.isAfter(_startDate)) {
      setState(() {
        _dateError = 'Expiry date must be after start date.';
      });
      return;
    }
    if (!formValid) return;

    final agreement = TrackedAgreement(
      id: 'agr_${DateTime.now().microsecondsSinceEpoch}',
      propertyName: _propertyController.text.trim(),
      tenantName: _tenantController.text.trim(),
      startDate: _startDate,
      expiryDate: _expiryDate,
      reminderDaysBefore: _reminderDays,
    );
    Navigator.of(context).pop(agreement);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Rental Agreement'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                key: const Key('add_property_field'),
                controller: _propertyController,
                decoration: const InputDecoration(
                  labelText: 'Property name',
                  hintText: 'e.g. Maple Residency 3B',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a property name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('add_tenant_field'),
                controller: _tenantController,
                decoration: const InputDecoration(
                  labelText: 'Tenant name',
                  hintText: 'e.g. Rahul Verma',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a tenant name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('pick_start_date_button'),
                      onPressed: () => _pickDate(isStart: true),
                      icon: const Icon(Icons.play_arrow_outlined, size: 18),
                      label: Text(
                        formatAgreementDate(_startDate),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('pick_expiry_date_button'),
                      onPressed: () => _pickDate(isStart: false),
                      icon: const Icon(Icons.event_outlined, size: 18),
                      label: Text(
                        formatAgreementDate(_expiryDate),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
              if (_dateError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _dateError!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              DropdownButtonFormField<int>(
                key: const Key('reminder_days_dropdown'),
                initialValue: _reminderDays,
                decoration: const InputDecoration(
                  labelText: 'Renewal reminder lead time',
                ),
                items: const [
                  DropdownMenuItem(value: 15, child: Text('15 days before')),
                  DropdownMenuItem(value: 30, child: Text('30 days before')),
                  DropdownMenuItem(value: 60, child: Text('60 days before')),
                  DropdownMenuItem(value: 90, child: Text('90 days before')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _reminderDays = value);
                  }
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
          key: const Key('save_agreement_button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
