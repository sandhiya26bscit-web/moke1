import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/tenant_feedback_data.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/tenant_feedback.dart';
import 'package:moke1/screens/tenant_feedback_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('TenantFeedbackList unit tests', () {
    test('calculates average rating and category counts accurately', () {
      final entries = TenantFeedbackData.sampleFeedback();

      expect(entries.length, 2);
      expect(entries.averageRating, 4.5);
      expect(entries.countByCategory(FeedbackCategory.appExperience), 1);
      expect(entries.countByCategory(FeedbackCategory.featureSuggestion), 1);
      expect(entries.countByCategory(FeedbackCategory.bugOrIssue), 0);
      expect(<TenantFeedbackEntry>[].averageRating, 0);
      expect(FeedbackCategory.contentQuality.label, 'Content Quality');
    });
  });

  group('TenantFeedbackScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: TenantFeedbackScreen(
          initialFeedback: TenantFeedbackData.sampleFeedback(),
        ),
      );
    }

    testWidgets(
      'renders average rating summary, form, and sample feedback entries',
      (WidgetTester tester) async {
        await tester.pumpWidget(wrapScreen());

        expect(find.text('Tenant Feedback'), findsOneWidget);
        expect(find.text('4.5 / 5.0 Average Rating'), findsOneWidget);
        expect(
          find.text('Based on 2 feedback submissions'),
          findsOneWidget,
        );
        expect(find.text('Share Your Feedback'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Arjun Nair • 28 Dec 2026'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Arjun Nair • 28 Dec 2026'), findsOneWidget);
      },
    );

    testWidgets('validates empty comment and submits rated feedback', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final submitBtn = find.byKey(const Key('submit_feedback_button'));
      await tester.scrollUntilVisible(
        submitBtn,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Please enter your feedback comment.'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('feedback_star_4')),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('feedback_star_4')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('feedback_author_field')),
        'Priya Sharma',
      );
      await tester.enterText(
        find.byKey(const Key('feedback_comment_field')),
        'Great layout for tracking rent and repairs.',
      );
      await tester.enterText(
        find.byKey(const Key('feedback_suggestion_field')),
        'Add dark mode theme.',
      );

      await tester.scrollUntilVisible(
        submitBtn,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(
        find.text('Thank you! Your feedback has been submitted.'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('Great layout for tracking rent and repairs.'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Great layout for tracking rent and repairs.'),
        findsOneWidget,
      );
      expect(find.text('Suggestion: Add dark mode theme.'), findsOneWidget);
    });

    testWidgets('filters submitted feedback by category chip', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final featureChip = find.byKey(
        const Key('feedback_filter_featureSuggestion'),
      );
      await tester.scrollUntilVisible(
        featureChip,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(featureChip);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Meera Krishnan • 25 Dec 2026'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Meera Krishnan • 25 Dec 2026'), findsOneWidget);
      expect(find.text('Arjun Nair • 28 Dec 2026'), findsNothing);
    });
  });

  testWidgets('ComplaintManagementScreen opens Tenant Feedback from AppBar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    await tester.tap(find.text('Complaints'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_tenant_feedback_button')));
    await tester.pumpAndSettle();

    expect(find.text('Tenant Feedback'), findsOneWidget);
    expect(find.text('Share Your Feedback'), findsOneWidget);
  });
}
