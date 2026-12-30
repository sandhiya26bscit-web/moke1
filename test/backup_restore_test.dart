import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/l10n/app_localizations.dart';
import 'package:moke1/models/learning_recommendation.dart';
import 'package:moke1/models/privacy_security.dart';
import 'package:moke1/screens/backup_restore_screen.dart';
import 'package:moke1/screens/privacy_security_screen.dart';
import 'package:moke1/services/backup_restore_service.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('BackupRestoreService unit tests', () {
    test('serializes and restores preferences, bookmarks, checklists, and learning progress', () async {
      final original = BackupRestoreService.createSnapshot(
        language: AppLanguage.tamil,
        privacySettings: const PrivacySecuritySettings(
          appLockEnabled: true,
          biometricEnabled: true,
          hideSensitiveAmounts: true,
          requireAuthForExport: false,
          blurInAppSwitcher: true,
          autoLockTimeout: AutoLockTimeout.fiveMinutes,
        ),
        bookmarkedTopicIds: ['clause_rent_payment', 'faq_deposit_refund'],
        completedChecklistIds: ['chk_doc_id', 'chk_pay_rent', 'chk_sig_stamp'],
        completedLessonIds: ['les_movein_photos', 'les_deposit_rules'],
        savedInterests: {
          LearningInterest.depositsAndRent,
          LearningInterest.legalClauses,
        },
        exportedAt: DateTime(2026, 12, 30, 19, 30),
      );

      final jsonString = original.toJsonString();
      final restored = BackupRestoreService.restoreFromJson(jsonString);

      expect(restored.language, AppLanguage.tamil);
      expect(restored.privacySettings.hideSensitiveAmounts, isTrue);
      expect(restored.privacySettings.requireAuthForExport, isFalse);
      expect(restored.privacySettings.autoLockTimeout, AutoLockTimeout.fiveMinutes);
      expect(restored.bookmarkedTopicIds, ['clause_rent_payment', 'faq_deposit_refund']);
      expect(restored.completedChecklistIds.length, 3);
      expect(restored.completedLessonIds, ['les_movein_photos', 'les_deposit_rules']);
      expect(
        restored.savedInterests,
        {LearningInterest.depositsAndRent, LearningInterest.legalClauses},
      );

      final tempDir = await Directory.systemTemp.createTemp('moke1_backup_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final file = await BackupRestoreService.saveBackupToFile(original, tempDir);
      expect(await file.exists(), isTrue);

      final fromFile = await BackupRestoreService.loadBackupFromFile(file);
      expect(fromFile.language, AppLanguage.tamil);
      expect(fromFile.completedChecklistIds.length, 3);
    });

    test('throws FormatException on invalid or unrecognized backup JSON', () {
      expect(
        () => BackupRestoreService.restoreFromJson(''),
        throwsFormatException,
      );
      expect(
        () => BackupRestoreService.restoreFromJson('{"app": "OtherApp"}'),
        throwsFormatException,
      );
    });
  });

  group('BackupRestoreScreen widget tests', () {
    testWidgets('exports backup JSON and restores valid/invalid payloads', (
      WidgetTester tester,
    ) async {
      final localeController = LocaleController(AppLanguage.english);
      final securityController = SecurityController();

      await tester.pumpWidget(
        SecurityScope(
          controller: securityController,
          child: LocaleScope(
            controller: localeController,
            child: MaterialApp(
              theme: AgreementTheme.light,
              home: const BackupRestoreScreen(),
            ),
          ),
        ),
      );

      expect(find.text('Backup & Restore'), findsOneWidget);
      expect(find.text('Language: English'), findsOneWidget);

      await tester.tap(find.byKey(const Key('export_backup_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byKey(const Key('backup_json_preview')), findsOneWidget);
      expect(find.byKey(const Key('copy_backup_button')), findsOneWidget);

      // Wait for export SnackBar to dismiss before tapping restore at bottom
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Test invalid restore JSON
      await tester.enterText(
        find.byKey(const Key('restore_json_field')),
        '{"app": "Unknown"}',
      );
      final restoreBtn = find.byKey(const Key('restore_backup_button'));
      await tester.scrollUntilVisible(
        restoreBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(restoreBtn);
      await tester.pumpAndSettle();

      expect(
        find.text('Unrecognized backup format (expected Rentora).'),
        findsOneWidget,
      );

      // Test restoring valid backup with Hindi language & updated bookmarks/checklist
      final customBackup = BackupRestoreService.createSnapshot(
        language: AppLanguage.hindi,
        privacySettings: const PrivacySecuritySettings(
          hideSensitiveAmounts: true,
        ),
        bookmarkedTopicIds: ['b1', 'b2', 'b3'],
        completedChecklistIds: ['c1', 'c2', 'c3', 'c4'],
        completedLessonIds: ['l1', 'l2'],
      ).toJsonString();

      await tester.enterText(
        find.byKey(const Key('restore_json_field')),
        customBackup,
      );
      await tester.ensureVisible(restoreBtn);
      await tester.pumpAndSettle();
      await tester.tap(restoreBtn);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('restore_success_banner')), findsOneWidget);
      expect(localeController.language, AppLanguage.hindi);
      expect(securityController.settings.hideSensitiveAmounts, isTrue);

      await tester.scrollUntilVisible(
        find.text('Language: Hindi'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Language: Hindi'), findsOneWidget);
      expect(find.text('Bookmarks: 3'), findsOneWidget);
      expect(find.text('Checklist: 4'), findsOneWidget);
    });
  });

  testWidgets('PrivacySecurityScreen opens Backup & Restore from AppBar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AgreementTheme.light,
        home: const PrivacySecurityScreen(),
      ),
    );

    await tester.tap(find.byKey(const Key('open_backup_restore_button')));
    await tester.pumpAndSettle();

    expect(find.text('Backup & Restore'), findsOneWidget);
    expect(find.text('Current Rentora Snapshot'), findsOneWidget);
  });
}
