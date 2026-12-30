import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/agreement_expiry.dart';
import '../models/data_backup.dart';
import '../models/privacy_security.dart';
import '../services/backup_restore_service.dart';
import '../theme/app_theme.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({
    super.key,
    this.initialPayload,
  });

  final RentoraBackupPayload? initialPayload;

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  final TextEditingController _restoreJsonController = TextEditingController();
  late RentoraBackupPayload _activeState;
  String? _exportedJson;
  String? _restoreError;
  String? _restoreStatusMessage;

  @override
  void initState() {
    super.initState();
    _activeState =
        widget.initialPayload ?? BackupRestoreService.createSnapshot();
  }

  @override
  void dispose() {
    _restoreJsonController.dispose();
    super.dispose();
  }

  void _exportBackup() {
    final localeController = LocaleScope.maybeOf(context);
    final securityController = SecurityScope.maybeOf(context);

    final payload = BackupRestoreService.createSnapshot(
      language: localeController?.language ?? _activeState.language,
      privacySettings:
          securityController?.settings ?? _activeState.privacySettings,
      bookmarkedTopicIds: _activeState.bookmarkedTopicIds,
      completedChecklistIds: _activeState.completedChecklistIds,
      completedLessonIds: _activeState.completedLessonIds,
      savedInterests: _activeState.savedInterests,
      quizScores: _activeState.quizScores,
    );

    final jsonString = payload.toJsonString();
    setState(() {
      _activeState = payload;
      _exportedJson = jsonString;
      _restoreJsonController.text = jsonString;
      _restoreError = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Rentora backup exported to JSON.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _copyBackupJson() async {
    final json = _exportedJson;
    if (json == null || json.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Backup JSON copied to clipboard.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _restoreBackup() {
    try {
      final restored = BackupRestoreService.restoreFromJson(
        _restoreJsonController.text,
      );

      LocaleScope.maybeOf(context)?.setLanguage(restored.language);
      SecurityScope.maybeOf(context)?.updatePrivacyPreferences(
        hideSensitiveAmounts: restored.privacySettings.hideSensitiveAmounts,
        requireAuthForExport: restored.privacySettings.requireAuthForExport,
        blurInAppSwitcher: restored.privacySettings.blurInAppSwitcher,
        autoLockTimeout: restored.privacySettings.autoLockTimeout,
      );

      setState(() {
        _activeState = restored;
        _restoreError = null;
        _restoreStatusMessage =
            'Restored ${restored.bookmarkedTopicIds.length} bookmarks, '
            '${restored.completedChecklistIds.length} checklist items, and '
            '${restored.completedLessonIds.length} completed lessons '
            '(${restored.language.englishName}).';
      });
    } on FormatException catch (e) {
      setState(() {
        _restoreError = e.message;
        _restoreStatusMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup & Restore'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AgreementColors.primarySoft.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current Rentora Snapshot',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AgreementColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _SnapshotPill(
                        label: 'Language',
                        value: _activeState.language.englishName,
                      ),
                      _SnapshotPill(
                        label: 'Bookmarks',
                        value: '${_activeState.bookmarkedTopicIds.length}',
                      ),
                      _SnapshotPill(
                        label: 'Checklist',
                        value: '${_activeState.completedChecklistIds.length}',
                      ),
                      _SnapshotPill(
                        label: 'Lessons',
                        value: '${_activeState.completedLessonIds.length}',
                      ),
                      _SnapshotPill(
                        label: 'Interests',
                        value: '${_activeState.savedInterests.length}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Last snapshot: ${formatAgreementDate(_activeState.exportedAt)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Export Complete Backup',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AgreementColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Bundle your preferences, bookmarks, checklist progress, and learning history into portable JSON.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const Key('export_backup_button'),
                          onPressed: _exportBackup,
                          icon: const Icon(Icons.backup_outlined, size: 18),
                          label: const Text('Export Backup'),
                        ),
                      ),
                      if (_exportedJson != null) ...[
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          key: const Key('copy_backup_button'),
                          onPressed: _copyBackupJson,
                          icon: const Icon(Icons.copy_outlined, size: 18),
                          label: const Text('Copy'),
                        ),
                      ],
                    ],
                  ),
                  if (_exportedJson != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      key: const Key('backup_json_preview'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AgreementColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AgreementColors.border),
                      ),
                      child: Text(
                        _exportedJson!,
                        maxLines: 8,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontFamily: 'monospace',
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Restore from Backup',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AgreementColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Paste your Rentora backup JSON below to restore preferences, bookmarks, checklists, and learning progress.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AgreementColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('restore_json_field'),
                    controller: _restoreJsonController,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: 'Backup JSON',
                      hintText: '{"app": "Rentora", ...}',
                      errorText: _restoreError,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      key: const Key('restore_backup_button'),
                      onPressed: _restoreBackup,
                      icon: const Icon(Icons.restore_outlined, size: 18),
                      label: const Text('Restore Data'),
                    ),
                  ),
                  if (_restoreStatusMessage != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      key: const Key('restore_success_banner'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AgreementColors.accentSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: AgreementColors.accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _restoreStatusMessage!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AgreementColors.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SnapshotPill extends StatelessWidget {
  const _SnapshotPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AgreementColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AgreementColors.border),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AgreementColors.textPrimary,
        ),
      ),
    );
  }
}
