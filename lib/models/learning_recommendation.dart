enum LearningInterest {
  depositsAndRent,
  legalClauses,
  maintenanceAndRepairs,
  inspectionAndSafety,
  renewalsAndNotices,
}

extension LearningInterestX on LearningInterest {
  String get label {
    switch (this) {
      case LearningInterest.depositsAndRent:
        return 'Deposits & Rent';
      case LearningInterest.legalClauses:
        return 'Legal Clauses';
      case LearningInterest.maintenanceAndRepairs:
        return 'Maintenance';
      case LearningInterest.inspectionAndSafety:
        return 'Inspection & Safety';
      case LearningInterest.renewalsAndNotices:
        return 'Renewals & Notices';
    }
  }
}

class QuizTopicScore {
  const QuizTopicScore({
    required this.interest,
    required this.correctAnswers,
    required this.totalQuestions,
  });

  final LearningInterest interest;
  final int correctAnswers;
  final int totalQuestions;

  int get accuracyPercent {
    if (totalQuestions <= 0) return 0;
    return ((correctAnswers / totalQuestions) * 100).round();
  }
}

class LearningLesson {
  const LearningLesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.interest,
    required this.estimatedMinutes,
    this.relatedKnowledgeEntryId,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String summary;
  final LearningInterest interest;
  final int estimatedMinutes;
  final String? relatedKnowledgeEntryId;
  final bool isCompleted;

  LearningLesson copyWith({bool? isCompleted}) {
    return LearningLesson(
      id: id,
      title: title,
      summary: summary,
      interest: interest,
      estimatedMinutes: estimatedMinutes,
      relatedKnowledgeEntryId: relatedKnowledgeEntryId,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class RecommendedTopic {
  const RecommendedTopic({
    required this.lesson,
    required this.score,
    required this.reason,
  });

  final LearningLesson lesson;
  final int score;
  final String reason;
}

abstract final class RecommendationEngine {
  static List<RecommendedTopic> recommend({
    required List<LearningLesson> lessons,
    required List<QuizTopicScore> quizScores,
    required Set<LearningInterest> savedInterests,
    int limit = 4,
  }) {
    final scoreByInterest = {
      for (final q in quizScores) q.interest: q,
    };

    final candidates = <RecommendedTopic>[];
    for (final lesson in lessons) {
      if (lesson.isCompleted) continue;

      var points = 10;
      String reason = 'Next unread rental awareness lesson';

      final quiz = scoreByInterest[lesson.interest];
      final matchesInterest = savedInterests.contains(lesson.interest);

      if (quiz != null && quiz.accuracyPercent < 70) {
        points += 50 + (70 - quiz.accuracyPercent);
        reason =
            'Recommended from ${quiz.accuracyPercent}% quiz score in ${lesson.interest.label}';
      } else if (quiz != null && quiz.accuracyPercent < 85) {
        points += 25;
        reason = 'Strengthen ${lesson.interest.label} (${quiz.accuracyPercent}% quiz)';
      }

      if (matchesInterest) {
        points += 30;
        if (quiz == null || quiz.accuracyPercent >= 85) {
          reason = 'Matches your saved interest: ${lesson.interest.label}';
        }
      }

      candidates.add(
        RecommendedTopic(
          lesson: lesson,
          score: points,
          reason: reason,
        ),
      );
    }

    candidates.sort((a, b) => b.score.compareTo(a.score));
    if (candidates.length <= limit) return candidates;
    return candidates.sublist(0, limit);
  }
}
