import 'dart:io';

import '../data/learning_recommendation_data.dart';
import '../l10n/app_localizations.dart';
import '../models/data_backup.dart';
import '../models/learning_recommendation.dart';
import '../models/privacy_security.dart';

abstract final class BackupRestoreService {
  static RentoraBackupPayload createSnapshot({
    AppLanguage language = AppLanguage.english,
    PrivacySecuritySettings privacySettings = const PrivacySecuritySettings(),
    List<String> bookmarkedTopicIds = const [
      'clause_security_deposit',
      'faq_deposit_refund',
    ],
    List<String> completedChecklistIds = const [
      'chk_doc_id',
      'chk_pay_rent',
    ],
    List<String>? completedLessonIds,
    Set<LearningInterest>? savedInterests,
    List<QuizTopicScore>? quizScores,
    DateTime? exportedAt,
  }) {
    final defaultLessons = LearningRecommendationData.sampleLessons()
        .where((l) => l.isCompleted)
        .map((l) => l.id)
        .toList();

    return RentoraBackupPayload(
      exportedAt: exportedAt ?? DateTime.now(),
      language: language,
      privacySettings: privacySettings,
      bookmarkedTopicIds: List<String>.from(bookmarkedTopicIds),
      completedChecklistIds: List<String>.from(completedChecklistIds),
      completedLessonIds: completedLessonIds ?? defaultLessons,
      savedInterests: savedInterests ??
          LearningRecommendationData.defaultSavedInterests(),
      quizScores:
          quizScores ?? LearningRecommendationData.sampleQuizScores(),
    );
  }

  static RentoraBackupPayload restoreFromJson(String rawJson) {
    if (rawJson.trim().isEmpty) {
      throw const FormatException('Paste or load backup JSON before restoring.');
    }
    return RentoraBackupPayload.fromJsonString(rawJson);
  }

  static Future<File> saveBackupToFile(
    RentoraBackupPayload payload,
    Directory directory, {
    String fileName = 'rentora_backup.json',
  }) async {
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    final file = File('${directory.path}${Platform.pathSeparator}$fileName');
    return file.writeAsString(payload.toJsonString(), flush: true);
  }

  static Future<RentoraBackupPayload> loadBackupFromFile(File file) async {
    final raw = await file.readAsString();
    return restoreFromJson(raw);
  }
}
