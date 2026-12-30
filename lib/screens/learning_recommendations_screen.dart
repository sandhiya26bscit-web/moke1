import 'package:material_ui/material_ui.dart';

import '../data/learning_recommendation_data.dart';
import '../models/learning_recommendation.dart';
import '../theme/app_theme.dart';
import 'knowledge_library_screen.dart';

class LearningRecommendationsScreen extends StatefulWidget {
  const LearningRecommendationsScreen({
    super.key,
    this.initialLessons,
    this.initialQuizScores,
    this.initialInterests,
  });

  final List<LearningLesson>? initialLessons;
  final List<QuizTopicScore>? initialQuizScores;
  final Set<LearningInterest>? initialInterests;

  @override
  State<LearningRecommendationsScreen> createState() =>
      _LearningRecommendationsScreenState();
}

class _LearningRecommendationsScreenState
    extends State<LearningRecommendationsScreen> {
  late List<LearningLesson> _lessons;
  late List<QuizTopicScore> _quizScores;
  late Set<LearningInterest> _savedInterests;

  @override
  void initState() {
    super.initState();
    _lessons = List<LearningLesson>.from(
      widget.initialLessons ?? LearningRecommendationData.sampleLessons(),
    );
    _quizScores = List<QuizTopicScore>.from(
      widget.initialQuizScores ?? LearningRecommendationData.sampleQuizScores(),
    );
    _savedInterests = Set<LearningInterest>.from(
      widget.initialInterests ??
          LearningRecommendationData.defaultSavedInterests(),
    );
  }

  void _toggleInterest(LearningInterest interest, bool selected) {
    setState(() {
      if (selected) {
        _savedInterests.add(interest);
      } else {
        _savedInterests.remove(interest);
      }
    });
  }

  void _toggleLessonCompleted(String lessonId) {
    setState(() {
      _lessons = _lessons
          .map(
            (lesson) => lesson.id == lessonId
                ? lesson.copyWith(isCompleted: !lesson.isCompleted)
                : lesson,
          )
          .toList();
    });
  }

  void _openRelatedGuide(String? entryId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KnowledgeLibraryScreen(initialExpandedId: entryId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recommendations = RecommendationEngine.recommend(
      lessons: _lessons,
      quizScores: _quizScores,
      savedInterests: _savedInterests,
    );
    final completedLessons = _lessons.where((l) => l.isCompleted).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommended Learning'),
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
                  Text(
                    '${completedLessons.length} of ${_lessons.length} lessons completed',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AgreementColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _lessons.isEmpty
                        ? 0
                        : completedLessons.length / _lessons.length,
                    minHeight: 7,
                    borderRadius: BorderRadius.circular(999),
                    backgroundColor: AgreementColors.surface,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AgreementColors.accent,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Recent Quiz Scores',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AgreementColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _quizScores.map((score) {
                      final isWeak = score.accuracyPercent < 70;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isWeak
                              ? AgreementColors.warningBg
                              : AgreementColors.accentSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${score.interest.label}: ${score.accuracyPercent}%',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isWeak
                                ? AgreementColors.warningText
                                : AgreementColors.accent,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Saved Interests',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AgreementColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: LearningInterest.values.map((interest) {
              return FilterChip(
                key: Key('interest_chip_${interest.name}'),
                label: Text(interest.label),
                selected: _savedInterests.contains(interest),
                onSelected: (selected) => _toggleInterest(interest, selected),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'Recommended For You',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AgreementColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (recommendations.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'All rental awareness lessons are completed!',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AgreementColors.accent,
                    ),
                  ),
                ),
              ),
            )
          else
            for (final rec in recommendations) ...[
              Card(
                key: Key('rec_card_${rec.lesson.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AgreementColors.primarySoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              rec.lesson.interest.label,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AgreementColors.primary,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${rec.lesson.estimatedMinutes} min read',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AgreementColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        rec.lesson.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rec.lesson.summary,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AgreementColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AgreementColors.accentSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          rec.reason,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AgreementColors.accent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (rec.lesson.relatedKnowledgeEntryId != null)
                            TextButton(
                              key: Key('open_guide_${rec.lesson.id}'),
                              onPressed: () => _openRelatedGuide(
                                rec.lesson.relatedKnowledgeEntryId,
                              ),
                              child: const Text('Open Guide'),
                            ),
                          const SizedBox(width: 4),
                          FilledButton.tonalIcon(
                            key: Key('complete_lesson_${rec.lesson.id}'),
                            onPressed: () =>
                                _toggleLessonCompleted(rec.lesson.id),
                            icon: const Icon(
                              Icons.check_circle_outline,
                              size: 18,
                            ),
                            label: const Text('Mark Complete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          if (completedLessons.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Completed Lessons',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AgreementColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            for (final lesson in completedLessons) ...[
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.check_circle,
                    color: AgreementColors.accent,
                  ),
                  title: Text(
                    lesson.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    lesson.interest.label,
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: TextButton(
                    key: Key('reopen_lesson_${lesson.id}'),
                    onPressed: () => _toggleLessonCompleted(lesson.id),
                    child: const Text('Reopen'),
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ],
        ],
      ),
    );
  }
}
