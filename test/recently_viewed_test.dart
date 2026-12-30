import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/recent_topic.dart';
import 'package:moke1/screens/rental_agreement_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('RecentTopicsController unit tests', () {
    test('records most-recent-first, deduplicates, and caps history', () {
      final controller = RecentTopicsController(maxItems: 2);

      controller.recordView(
        id: 't1',
        title: 'Rent & Payment Schedule',
        subtitle: 'Monthly rent rules',
        sourceType: TopicSourceType.agreementClause,
      );
      controller.recordView(
        id: 't2',
        title: 'Lock-In Period',
        subtitle: 'Minimum commitment',
        sourceType: TopicSourceType.durationTerm,
      );

      expect(controller.topics.length, 2);
      expect(controller.topics.first.id, 't2');

      // Re-viewing t1 moves it to the top without duplicating
      controller.recordView(
        id: 't1',
        title: 'Rent & Payment Schedule',
        subtitle: 'Monthly rent rules',
        sourceType: TopicSourceType.agreementClause,
      );
      expect(controller.topics.length, 2);
      expect(controller.topics.first.id, 't1');

      // Adding a 3rd item drops the oldest when maxItems = 2
      controller.recordView(
        id: 't3',
        title: 'Holdover Tenancy',
        subtitle: 'Post-expiry occupancy',
        sourceType: TopicSourceType.knowledgeLibrary,
      );
      expect(controller.topics.length, 2);
      expect(controller.topics.map((t) => t.id), ['t3', 't1']);

      controller.removeTopic('t3');
      expect(controller.topics.map((t) => t.id), ['t1']);

      controller.clearHistory();
      expect(controller.topics, isEmpty);
    });
  });

  group('RecentlyViewedSection widget tests', () {
    testWidgets(
      'records viewed agreement clause and clears history',
      (WidgetTester tester) async {
        final controller = RecentTopicsController();
        await tester.pumpWidget(
          MaterialApp(
            theme: AgreementTheme.light,
            home: RentalAgreementScreen(recentTopicsController: controller),
          ),
        );

        expect(
          find.byKey(const Key('recently_viewed_section')),
          findsNothing,
        );

        await tester.tap(find.text('Rent & Payment Schedule'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('recently_viewed_section')),
          findsOneWidget,
        );
        expect(find.text('Recently Viewed (1)'), findsOneWidget);
        expect(
          find.byKey(const Key('recent_topic_clause_rent_payment')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('clear_recent_topics_button')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('recently_viewed_section')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'records Knowledge Library view and opens it on quick access tap',
      (WidgetTester tester) async {
        await tester.pumpWidget(const RentalAgreementApp());

        await tester.tap(find.byKey(const Key('open_knowledge_library_button')));
        await tester.pumpAndSettle();

        final noticeCard = find.byKey(
          const Key('knowledge_card_faq_notice_period'),
        );
        await tester.ensureVisible(noticeCard);
        await tester.pumpAndSettle();
        await tester.tap(noticeCard);
        await tester.pumpAndSettle();

        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('recently_viewed_section')),
          findsOneWidget,
        );
        final quickAccess = find.byKey(
          const Key('recent_topic_faq_notice_period'),
        );
        expect(quickAccess, findsOneWidget);

        await tester.tap(quickAccess);
        await tester.pumpAndSettle();

        expect(find.text('Knowledge Library'), findsOneWidget);
        expect(
          find.text(
            'Check whether your agreement allows early release if you help find a replacement tenant.',
          ),
          findsOneWidget,
        );
      },
    );
  });
}
