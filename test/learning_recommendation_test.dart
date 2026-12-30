import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/learning_recommendation_data.dart';
import 'package:moke1/models/learning_recommendation.dart';
import 'package:moke1/screens/knowledge_library_screen.dart';
import 'package:moke1/screens/learning_recommendations_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('RecommendationEngine unit tests', () {
    test('ranks weak quiz scores & saved interests and excludes completed', () {
      final lessons = LearningRecommendationData.sampleLessons();
      final quizScores = LearningRecommendationData.sampleQuizScores();
      final interests = LearningRecommendationData.defaultSavedInterests();

      final recs = RecommendationEngine.recommend(
        lessons: lessons,
        quizScores: quizScores,
        savedInterests: interests,
      );

      expect(recs.length, 4);
      // Completed lesson (les_movein_photos) must not appear
      expect(recs.any((r) => r.lesson.id == 'les_movein_photos'), isFalse);
      // Deposits & Rent has 40% quiz score + saved interest -> highest ranked
      expect(recs.first.lesson.interest, LearningInterest.depositsAndRent);
      expect(recs.first.reason, contains('40% quiz score'));
    });

    test('returns empty list when all lessons are completed', () {
      final allDone = LearningRecommendationData.sampleLessons()
          .map((l) => l.copyWith(isCompleted: true))
          .toList();

      final recs = RecommendationEngine.recommend(
        lessons: allDone,
        quizScores: LearningRecommendationData.sampleQuizScores(),
        savedInterests: LearningRecommendationData.defaultSavedInterests(),
      );

      expect(recs, isEmpty);
    });
  });

  group('LearningRecommendationsScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: const LearningRecommendationsScreen(),
      );
    }

    testWidgets(
      'renders progress, quiz scores, saved interests, and recommendations',
      (WidgetTester tester) async {
        await tester.pumpWidget(wrapScreen());

        expect(find.text('Recommended Learning'), findsOneWidget);
        expect(find.text('1 of 6 lessons completed'), findsOneWidget);
        expect(find.text('Deposits & Rent: 40%'), findsOneWidget);
        expect(
          find.text('Security Deposit Deductions & Refund Timelines'),
          findsOneWidget,
        );
      },
    );

    testWidgets('completes a lesson and updates progress & recommendations', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final completeBtn = find.byKey(
        const Key('complete_lesson_les_deposit_rules'),
      );
      await tester.scrollUntilVisible(
        completeBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(completeBtn);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('2 of 6 lessons completed'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('2 of 6 lessons completed'), findsOneWidget);
    });

    testWidgets('toggles saved interest chips dynamically', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final maintChip = find.byKey(
        const Key('interest_chip_maintenanceAndRepairs'),
      );
      await tester.ensureVisible(maintChip);
      await tester.pumpAndSettle();
      await tester.tap(maintChip);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Matches your saved interest: Maintenance'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Matches your saved interest: Maintenance'),
        findsOneWidget,
      );
    });
  });

  testWidgets('KnowledgeLibraryScreen opens Recommended Learning from AppBar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AgreementTheme.light,
        home: const KnowledgeLibraryScreen(),
      ),
    );

    await tester.tap(find.byKey(const Key('open_recommendations_button')));
    await tester.pumpAndSettle();

    expect(find.text('Recommended Learning'), findsOneWidget);
    expect(find.text('Recommended For You'), findsOneWidget);
  });
}
