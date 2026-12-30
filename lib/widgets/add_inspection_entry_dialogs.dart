import 'package:material_ui/material_ui.dart';

import '../models/house_inspection.dart';

class AddDamageDialog extends StatefulWidget {
  const AddDamageDialog({
    super.key,
    required this.roomName,
  });

  final String roomName;

  @override
  State<AddDamageDialog> createState() => _AddDamageDialogState();
}

class _AddDamageDialogState extends State<AddDamageDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  DamageSeverity _severity = DamageSeverity.low;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final damage = ExistingDamage(
      id: 'dmg_${DateTime.now().microsecondsSinceEpoch}',
      description: _descriptionController.text.trim(),
      severity: _severity,
      recordedAt: DateTime.now(),
    );
    Navigator.of(context).pop(damage);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add Damage — ${widget.roomName}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('damage_description_field'),
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Damage description',
                hintText: 'e.g. Hairline crack near window corner',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a damage description.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<DamageSeverity>(
              key: const Key('damage_severity_dropdown'),
              initialValue: _severity,
              decoration: const InputDecoration(labelText: 'Severity'),
              items: DamageSeverity.values
                  .map(
                    (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _severity = value);
                }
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
          key: const Key('save_damage_button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class AddPhotoRecordDialog extends StatefulWidget {
  const AddPhotoRecordDialog({
    super.key,
    required this.roomName,
  });

  final String roomName;

  @override
  State<AddPhotoRecordDialog> createState() => _AddPhotoRecordDialogState();
}

class _AddPhotoRecordDialogState extends State<AddPhotoRecordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _captionController = TextEditingController();
  final _fileRefController = TextEditingController();
  PhotoTag _tag = PhotoTag.roomOverview;

  @override
  void dispose() {
    _captionController.dispose();
    _fileRefController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final rawRef = _fileRefController.text.trim();
    final fileRef = rawRef.isEmpty
        ? 'IMG_${DateTime.now().millisecondsSinceEpoch}.jpg'
        : rawRef;
    final photo = PhotoRecord(
      id: 'photo_${DateTime.now().microsecondsSinceEpoch}',
      caption: _captionController.text.trim(),
      fileRef: fileRef,
      tag: _tag,
      capturedAt: DateTime.now(),
    );
    Navigator.of(context).pop(photo);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add Photo Record — ${widget.roomName}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('photo_caption_field'),
              controller: _captionController,
              decoration: const InputDecoration(
                labelText: 'Photo caption',
                hintText: 'e.g. Ceiling corner after repaint',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a photo caption.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('photo_fileref_field'),
              controller: _fileRefController,
              decoration: const InputDecoration(
                labelText: 'File reference (optional)',
                hintText: 'e.g. IMG_living_wall.jpg',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<PhotoTag>(
              key: const Key('photo_tag_dropdown'),
              initialValue: _tag,
              decoration: const InputDecoration(labelText: 'Category tag'),
              items: PhotoTag.values
                  .map(
                    (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _tag = value);
                }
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
          key: const Key('save_photo_button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
