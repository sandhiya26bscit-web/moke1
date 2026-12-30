import 'package:material_ui/material_ui.dart';

import '../models/complaint.dart';

class SubmitComplaintDialog extends StatefulWidget {
  const SubmitComplaintDialog({super.key});

  @override
  State<SubmitComplaintDialog> createState() => _SubmitComplaintDialogState();
}

class _SubmitComplaintDialogState extends State<SubmitComplaintDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  ComplaintCategory _category = ComplaintCategory.plumbing;
  ComplaintPriority _priority = ComplaintPriority.medium;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final now = DateTime.now();
    final complaint = PropertyComplaint(
      id: 'cmp_${now.microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      priority: _priority,
      status: ComplaintStatus.open,
      location: _locationController.text.trim(),
      createdAt: now,
      updatedAt: now,
    );
    Navigator.of(context).pop(complaint);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Submit Complaint'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('complaint_title_field'),
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Issue title',
                  hintText: 'e.g. Water heater not heating',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter an issue title.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('complaint_location_field'),
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Room / location',
                  hintText: 'e.g. Master Bathroom',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter the affected location.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('complaint_description_field'),
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Issue details',
                  hintText: 'Describe the problem clearly',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter issue details.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ComplaintCategory>(
                key: const Key('complaint_category_dropdown'),
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ComplaintCategory.values
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ComplaintPriority>(
                key: const Key('complaint_priority_dropdown'),
                initialValue: _priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: ComplaintPriority.values
                    .map(
                      (p) => DropdownMenuItem(value: p, child: Text(p.label)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _priority = value);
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
          key: const Key('save_complaint_button'),
          onPressed: _submit,
          child: const Text('Submit'),
        ),
      ],
    );
  }
}

class AddComplaintNoteDialog extends StatefulWidget {
  const AddComplaintNoteDialog({
    super.key,
    required this.complaintTitle,
  });

  final String complaintTitle;

  @override
  State<AddComplaintNoteDialog> createState() => _AddComplaintNoteDialogState();
}

class _AddComplaintNoteDialogState extends State<AddComplaintNoteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _authorController = TextEditingController(text: 'Tenant');
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _authorController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final rawAuthor = _authorController.text.trim();
    final note = ComplaintNote(
      id: 'note_${DateTime.now().microsecondsSinceEpoch}',
      author: rawAuthor.isEmpty ? 'Tenant' : rawAuthor,
      text: _noteController.text.trim(),
      createdAt: DateTime.now(),
    );
    Navigator.of(context).pop(note);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add Note — ${widget.complaintTitle}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('complaint_note_author_field'),
              controller: _authorController,
              decoration: const InputDecoration(labelText: 'Added by'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('complaint_note_text_field'),
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Note',
                hintText: 'Add follow-up update or remark',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a note.';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save_complaint_note_button'),
          onPressed: _submit,
          child: const Text('Attach Note'),
        ),
      ],
    );
  }
}
