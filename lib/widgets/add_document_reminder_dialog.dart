import 'package:material_ui/material_ui.dart';

import '../models/agreement_expiry.dart';
import '../models/document_reminder.dart';

class AddDocumentReminderDialog extends StatefulWidget {
  const AddDocumentReminderDialog({
    super.key,
    required this.referenceDate,
    required this.defaultLeadDays,
  });

  final DateTime referenceDate;
  final int defaultLeadDays;

  @override
  State<AddDocumentReminderDialog> createState() =>
      _AddDocumentReminderDialogState();
}

class _AddDocumentReminderDialogState extends State<AddDocumentReminderDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _referenceController = TextEditingController();
  DocumentCategory _category = DocumentCategory.insuranceRecord;
  late DateTime _expiryDate;
  late int _leadDays;

  @override
  void initState() {
    super.initState();
    final ref = DateTime(
      widget.referenceDate.year,
      widget.referenceDate.month,
      widget.referenceDate.day,
    );
    _expiryDate = ref.add(const Duration(days: 90));
    _leadDays = widget.defaultLeadDays;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _expiryDate = picked);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ref = _referenceController.text.trim();
    final doc = TrackedDocument(
      id: 'doc_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: _category,
      referenceNumber: ref.isEmpty ? 'DOC-NEW' : ref,
      issuedDate: widget.referenceDate,
      expiryDate: _expiryDate,
      reminderDaysBefore: _leadDays,
    );
    Navigator.of(context).pop(doc);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Document Reminder'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('doc_title_field'),
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Document name',
                  hintText: 'e.g. Home Appliance Policy',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a document name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<DocumentCategory>(
                key: const Key('doc_category_dropdown'),
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: DocumentCategory.values
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('doc_reference_field'),
                controller: _referenceController,
                decoration: const InputDecoration(
                  labelText: 'Reference / policy no. (optional)',
                  hintText: 'e.g. POL-2027-01',
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('doc_expiry_date_button'),
                  onPressed: _pickExpiryDate,
                  icon: const Icon(Icons.event_outlined, size: 18),
                  label: Text('Expiry: ${formatAgreementDate(_expiryDate)}'),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                key: const Key('doc_lead_days_dropdown'),
                initialValue: _leadDays,
                decoration: const InputDecoration(
                  labelText: 'Notify before expiry',
                ),
                items: const [
                  DropdownMenuItem(value: 7, child: Text('7 days before')),
                  DropdownMenuItem(value: 15, child: Text('15 days before')),
                  DropdownMenuItem(value: 30, child: Text('30 days before')),
                  DropdownMenuItem(value: 60, child: Text('60 days before')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _leadDays = value);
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
          key: const Key('save_document_button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
