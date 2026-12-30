import 'package:material_ui/material_ui.dart';

import '../models/rental_timeline.dart';

class AddTimelineEventDialog extends StatefulWidget {
  const AddTimelineEventDialog({
    super.key,
    required this.referenceDate,
  });

  final DateTime referenceDate;

  @override
  State<AddTimelineEventDialog> createState() => _AddTimelineEventDialogState();
}

class _AddTimelineEventDialogState extends State<AddTimelineEventDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _referenceController = TextEditingController();
  TimelineEventType _type = TimelineEventType.activity;
  TimelineEventStatus _status = TimelineEventStatus.upcoming;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final event = RentalTimelineEvent(
      id: 'tl_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      date: widget.referenceDate,
      type: _type,
      status: _status,
      referenceLabel: _referenceController.text.trim(),
    );
    Navigator.of(context).pop(event);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Timeline Event'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('timeline_title_field'),
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Event title',
                  hintText: 'e.g. Society Move-In Permit',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter an event title.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                key: const Key('timeline_description_field'),
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a description.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<TimelineEventType>(
                key: const Key('timeline_type_dropdown'),
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Category'),
                items: TimelineEventType.values
                    .map(
                      (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _type = value);
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<TimelineEventStatus>(
                key: const Key('timeline_status_dropdown'),
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: TimelineEventStatus.values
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
                key: const Key('timeline_reference_field'),
                controller: _referenceController,
                decoration: const InputDecoration(
                  labelText: 'Reference tag (optional)',
                  hintText: 'e.g. Permit #42',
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
          key: const Key('save_timeline_event_button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
