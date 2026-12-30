import 'dart:convert';

import '../l10n/app_localizations.dart';
import 'learning_recommendation.dart';
import 'privacy_security.dart';

class RentoraBackupPayload {
  const RentoraBackupPayload({
    this.schemaVersion = 1,
    required this.exportedAt,
    required this.language,
    required this.privacySettings,
    required this.bookmarkedTopicIds,
    required this.completedChecklistIds,
    required this.completedLessonIds,
    required this.savedInterests,
    required this.quizScores,
  });

  final int schemaVersion;
  final DateTime exportedAt;
  final AppLanguage language;
  final PrivacySecuritySettings privacySettings;
  final List<String> bookmarkedTopicIds;
  final List<String> completedChecklistIds;
  final List<String> completedLessonIds;
  final Set<LearningInterest> savedInterests;
  final List<QuizTopicScore> quizScores;

  Map<String, dynamic> toJson() {
    return {
      'app': 'Rentora',
      'schemaVersion': schemaVersion,
      'exportedAt': exportedAt.toIso8601String(),
      'preferences': {
        'language': language.code,
        'appLockEnabled': privacySettings.appLockEnabled,
        'biometricEnabled': privacySettings.biometricEnabled,
        'hideSensitiveAmounts': privacySettings.hideSensitiveAmounts,
        'requireAuthForExport': privacySettings.requireAuthForExport,
        'blurInAppSwitcher': privacySettings.blurInAppSwitcher,
        'autoLockTimeout': privacySettings.autoLockTimeout.name,
      },
      'bookmarks': bookmarkedTopicIds,
      'checklists': {
        'completedIds': completedChecklistIds,
      },
      'learningProgress': {
        'completedLessonIds': completedLessonIds,
        'savedInterests': savedInterests.map((i) => i.name).toList(),
        'quizScores': quizScores
            .map(
              (q) => {
                'interest': q.interest.name,
                'correctAnswers': q.correctAnswers,
                'totalQuestions': q.totalQuestions,
              },
            )
            .toList(),
      },
    };
  }

  String toJsonString({bool pretty = true}) {
    final encoder =
        pretty ? const JsonEncoder.withIndent('  ') : const JsonEncoder();
    return encoder.convert(toJson());
  }

  static RentoraBackupPayload fromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup root must be a JSON object.');
    }
    if (decoded['app'] != 'Rentora') {
      throw const FormatException('Unrecognized backup format (expected Rentora).');
    }

    final prefs = (decoded['preferences'] as Map<String, dynamic>?) ?? const {};
    final langCode = prefs['language'] as String? ?? 'en';
    final language = AppLanguage.values.firstWhere(
      (l) => l.code == langCode,
      orElse: () => AppLanguage.english,
    );

    final timeoutName = prefs['autoLockTimeout'] as String? ?? 'oneMinute';
    final timeout = AutoLockTimeout.values.firstWhere(
      (t) => t.name == timeoutName,
      orElse: () => AutoLockTimeout.oneMinute,
    );

    final privacy = PrivacySecuritySettings(
      appLockEnabled: prefs['appLockEnabled'] as bool? ?? false,
      biometricEnabled: prefs['biometricEnabled'] as bool? ?? false,
      hideSensitiveAmounts: prefs['hideSensitiveAmounts'] as bool? ?? false,
      requireAuthForExport: prefs['requireAuthForExport'] as bool? ?? true,
      blurInAppSwitcher: prefs['blurInAppSwitcher'] as bool? ?? true,
      autoLockTimeout: timeout,
    );

    final bookmarks = (decoded['bookmarks'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList();

    final checklists =
        (decoded['checklists'] as Map<String, dynamic>?) ?? const {};
    final completedChecklistIds =
        (checklists['completedIds'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList();

    final learning =
        (decoded['learningProgress'] as Map<String, dynamic>?) ?? const {};
    final completedLessonIds =
        (learning['completedLessonIds'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList();

    final interestNames =
        (learning['savedInterests'] as List<dynamic>? ?? const [])
            .whereType<String>();
    final savedInterests = <LearningInterest>{};
    for (final name in interestNames) {
      for (final value in LearningInterest.values) {
        if (value.name == name) {
          savedInterests.add(value);
        }
      }
    }

    final rawScores =
        (learning['quizScores'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>();
    final quizScores = <QuizTopicScore>[];
    for (final item in rawScores) {
      final interestName = item['interest'] as String?;
      final interest = LearningInterest.values.where(
        (v) => v.name == interestName,
      );
      if (interest.isEmpty) continue;
      quizScores.add(
        QuizTopicScore(
          interest: interest.first,
          correctAnswers: item['correctAnswers'] as int? ?? 0,
          totalQuestions: item['totalQuestions'] as int? ?? 0,
        ),
      );
    }

    return RentoraBackupPayload(
      schemaVersion: decoded['schemaVersion'] as int? ?? 1,
      exportedAt: DateTime.tryParse(decoded['exportedAt'] as String? ?? '') ??
          DateTime.now(),
      language: language,
      privacySettings: privacy,
      bookmarkedTopicIds: bookmarks,
      completedChecklistIds: completedChecklistIds,
      completedLessonIds: completedLessonIds,
      savedInterests: savedInterests,
      quizScores: quizScores,
    );
  }
}
