enum FeedbackCategory {
  appExperience,
  featureSuggestion,
  contentQuality,
  bugOrIssue,
}

extension FeedbackCategoryX on FeedbackCategory {
  String get label {
    switch (this) {
      case FeedbackCategory.appExperience:
        return 'App Experience';
      case FeedbackCategory.featureSuggestion:
        return 'Feature Suggestion';
      case FeedbackCategory.contentQuality:
        return 'Content Quality';
      case FeedbackCategory.bugOrIssue:
        return 'Improvement / Issue';
    }
  }
}

class TenantFeedbackEntry {
  const TenantFeedbackEntry({
    required this.id,
    required this.rating,
    required this.category,
    required this.comment,
    this.featureSuggestion = '',
    required this.authorName,
    required this.submittedAt,
  });

  final String id;
  final int rating;
  final FeedbackCategory category;
  final String comment;
  final String featureSuggestion;
  final String authorName;
  final DateTime submittedAt;
}

extension TenantFeedbackListX on List<TenantFeedbackEntry> {
  double get averageRating {
    if (isEmpty) return 0;
    final total = fold<int>(0, (sum, entry) => sum + entry.rating);
    return total / length;
  }

  int countByCategory(FeedbackCategory category) {
    return where((entry) => entry.category == category).length;
  }
}
