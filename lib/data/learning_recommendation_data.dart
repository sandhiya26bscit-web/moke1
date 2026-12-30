import '../models/learning_recommendation.dart';

abstract final class LearningRecommendationData {
  static List<LearningLesson> sampleLessons() {
    return const [
      LearningLesson(
        id: 'les_deposit_rules',
        title: 'Security Deposit Deductions & Refund Timelines',
        summary:
            'Understand lawful deductions, normal wear vs. damage, and 15–30 day refund norms.',
        interest: LearningInterest.depositsAndRent,
        estimatedMinutes: 4,
        relatedKnowledgeEntryId: 'faq_deposit_refund',
        isCompleted: false,
      ),
      LearningLesson(
        id: 'les_lockin_clauses',
        title: 'Navigating Lock-In & Notice Period Clauses',
        summary:
            'Learn how lock-in windows affect early exit, notice delivery, and replacement tenants.',
        interest: LearningInterest.legalClauses,
        estimatedMinutes: 5,
        relatedKnowledgeEntryId: 'faq_notice_period',
        isCompleted: false,
      ),
      LearningLesson(
        id: 'les_repair_caps',
        title: 'Minor Upkeep vs. Major Structural Repairs',
        summary:
            'How repair cost thresholds protect tenants from unexpected plumbing or wiring bills.',
        interest: LearningInterest.maintenanceAndRepairs,
        estimatedMinutes: 3,
        relatedKnowledgeEntryId: 'exp_repair_thresholds',
        isCompleted: false,
      ),
      LearningLesson(
        id: 'les_movein_photos',
        title: 'Documenting Move-In Condition & Meter Readings',
        summary:
            'Step-by-step guide to creating timestamped room and appliance evidence.',
        interest: LearningInterest.inspectionAndSafety,
        estimatedMinutes: 4,
        relatedKnowledgeEntryId: 'ex_wear_and_tear',
        isCompleted: true,
      ),
      LearningLesson(
        id: 'les_renewal_caps',
        title: 'Negotiating Renewal Escalation & Addendums',
        summary:
            'Prepare 30 days before expiry to cap annual rent increases and avoid holdover fees.',
        interest: LearningInterest.renewalsAndNotices,
        estimatedMinutes: 4,
        relatedKnowledgeEntryId: 'gls_holdover',
        isCompleted: false,
      ),
      LearningLesson(
        id: 'les_rent_receipts',
        title: 'Tracking Rent & Utility Payment Proof',
        summary:
            'Keep clean digital transfer remarks and receipts for tax claims and handover.',
        interest: LearningInterest.depositsAndRent,
        estimatedMinutes: 3,
        relatedKnowledgeEntryId: 'ex_rent_receipt_hra',
        isCompleted: false,
      ),
    ];
  }

  static List<QuizTopicScore> sampleQuizScores() {
    return const [
      QuizTopicScore(
        interest: LearningInterest.depositsAndRent,
        correctAnswers: 2,
        totalQuestions: 5,
      ),
      QuizTopicScore(
        interest: LearningInterest.legalClauses,
        correctAnswers: 3,
        totalQuestions: 5,
      ),
      QuizTopicScore(
        interest: LearningInterest.inspectionAndSafety,
        correctAnswers: 9,
        totalQuestions: 10,
      ),
    ];
  }

  static Set<LearningInterest> defaultSavedInterests() {
    return {
      LearningInterest.depositsAndRent,
      LearningInterest.renewalsAndNotices,
    };
  }
}
