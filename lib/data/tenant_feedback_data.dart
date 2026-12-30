import '../models/tenant_feedback.dart';

abstract final class TenantFeedbackData {
  static List<TenantFeedbackEntry> sampleFeedback() {
    return [
      TenantFeedbackEntry(
        id: 'fb_1',
        rating: 5,
        category: FeedbackCategory.appExperience,
        comment:
            'The agreement checklist and move-in inspection report made handover smooth.',
        featureSuggestion: 'Add PDF export for signed inspection summaries.',
        authorName: 'Arjun Nair',
        submittedAt: DateTime(2026, 12, 28),
      ),
      TenantFeedbackEntry(
        id: 'fb_2',
        rating: 4,
        category: FeedbackCategory.featureSuggestion,
        comment:
            'Utility bill history is helpful for splitting monthly expenses.',
        featureSuggestion: 'Support recurring monthly reminders for gas bills.',
        authorName: 'Meera Krishnan',
        submittedAt: DateTime(2026, 12, 25),
      ),
    ];
  }
}
