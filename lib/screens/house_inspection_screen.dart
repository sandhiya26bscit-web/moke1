import 'package:material_ui/material_ui.dart';

import '../data/house_inspection_data.dart';
import '../l10n/app_localizations.dart';
import '../models/agreement_expiry.dart';
import '../models/house_inspection.dart';
import '../theme/app_theme.dart';
import '../widgets/add_inspection_entry_dialogs.dart';
import '../widgets/room_inspection_card.dart';

class HouseInspectionScreen extends StatefulWidget {
  const HouseInspectionScreen({
    super.key,
    this.initialReport,
  });

  final HouseInspectionReport? initialReport;

  @override
  State<HouseInspectionScreen> createState() => _HouseInspectionScreenState();
}

class _HouseInspectionScreenState extends State<HouseInspectionScreen> {
  late HouseInspectionReport _report;
  final Set<String> _expandedRoomIds = {};
  ConditionRating? _selectedRating;

  @override
  void initState() {
    super.initState();
    _report = widget.initialReport ?? HouseInspectionData.sampleReport();
    if (_report.rooms.isNotEmpty) {
      _expandedRoomIds.add(_report.rooms.first.id);
    }
  }

  List<RoomInspection> get _filteredRooms {
    if (_selectedRating == null) return _report.rooms;
    return _report.rooms
        .where((room) => room.condition == _selectedRating)
        .toList();
  }

  void _updateRoom(
    String roomId,
    RoomInspection Function(RoomInspection room) transform,
  ) {
    setState(() {
      _report = _report.copyWith(
        rooms: _report.rooms
            .map((room) => room.id == roomId ? transform(room) : room)
            .toList(),
      );
    });
  }

  Future<void> _addDamage(RoomInspection room) async {
    final created = await showDialog<ExistingDamage>(
      context: context,
      builder: (_) => AddDamageDialog(roomName: room.roomName),
    );
    if (created == null) return;
    _updateRoom(
      room.id,
      (r) => r.copyWith(damages: [...r.damages, created]),
    );
  }

  Future<void> _addPhoto(RoomInspection room) async {
    final created = await showDialog<PhotoRecord>(
      context: context,
      builder: (_) => AddPhotoRecordDialog(roomName: room.roomName),
    );
    if (created == null) return;
    _updateRoom(
      room.id,
      (r) => r.copyWith(photos: [...r.photos, created]),
    );
  }

  Future<void> _editRoomNotes(RoomInspection room) async {
    final updated = await showDialog<String>(
      context: context,
      builder: (_) => _EditRoomNotesDialog(
        roomName: room.roomName,
        initialNotes: room.notes,
      ),
    );
    if (updated == null) return;
    _updateRoom(room.id, (r) => r.copyWith(notes: updated));
  }

  @override
  Widget build(BuildContext context) {
    final filteredRooms = _filteredRooms;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.houseInspectionTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AgreementColors.primarySoft.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _report.propertyName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AgreementColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Inspected by: ${_report.inspectorName}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                  Text(
                    'Date: ${formatAgreementDate(_report.inspectionDate)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ReportMetric(
                        label: '${_report.rooms.length} rooms',
                        icon: Icons.meeting_room_outlined,
                      ),
                      _ReportMetric(
                        label: '${_report.totalFurniture} furniture',
                        icon: Icons.chair_outlined,
                      ),
                      _ReportMetric(
                        label: '${_report.totalDamages} damages',
                        icon: Icons.report_problem_outlined,
                      ),
                      _ReportMetric(
                        label: '${_report.totalPhotos} photos',
                        icon: Icons.photo_camera_outlined,
                      ),
                    ],
                  ),
                  if (_report.overallNotes.isNotEmpty) ...[
                    const Divider(height: 22, color: AgreementColors.border),
                    const Text(
                      'Overall Inspection Notes',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AgreementColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _report.overallNotes,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AgreementColors.textPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  key: const Key('inspection_filter_all'),
                  label: const Text('All Rooms'),
                  selected: _selectedRating == null,
                  onSelected: (_) => setState(() => _selectedRating = null),
                ),
                const SizedBox(width: 8),
                for (final rating in ConditionRating.values) ...[
                  FilterChip(
                    key: Key('inspection_filter_${rating.name}'),
                    label: Text(rating.label),
                    selected: _selectedRating == rating,
                    onSelected: (_) => setState(() => _selectedRating = rating),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (filteredRooms.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Center(
                  child: Text(
                    'No rooms match this condition filter.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                ),
              ),
            )
          else
            for (final room in filteredRooms) ...[
              RoomInspectionCard(
                room: room,
                isExpanded: _expandedRoomIds.contains(room.id),
                onToggleExpand: () {
                  setState(() {
                    if (!_expandedRoomIds.add(room.id)) {
                      _expandedRoomIds.remove(room.id);
                    }
                  });
                },
                onConditionChanged: (rating) {
                  _updateRoom(room.id, (r) => r.copyWith(condition: rating));
                },
                onAddDamage: () => _addDamage(room),
                onAddPhoto: () => _addPhoto(room),
                onEditNotes: () => _editRoomNotes(room),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _EditRoomNotesDialog extends StatefulWidget {
  const _EditRoomNotesDialog({
    required this.roomName,
    required this.initialNotes,
  });

  final String roomName;
  final String initialNotes;

  @override
  State<_EditRoomNotesDialog> createState() => _EditRoomNotesDialogState();
}

class _EditRoomNotesDialogState extends State<_EditRoomNotesDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNotes);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Notes — ${widget.roomName}'),
      content: TextField(
        key: const Key('room_notes_field'),
        controller: _controller,
        maxLines: 4,
        decoration: const InputDecoration(
          hintText: 'Record observations and agreed follow-ups',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save_room_notes_button'),
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _ReportMetric extends StatelessWidget {
  const _ReportMetric({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AgreementColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AgreementColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AgreementColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AgreementColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
