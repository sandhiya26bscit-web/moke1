import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/knowledge_library_data.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/knowledge_library.dart';
import 'package:moke1/screens/knowledge_library_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('KnowledgeEntryList unit tests', () {
    test('counts categories and filters by query and type accurately', () {
      const entries = KnowledgeLibraryData.entries;

      expect(entries.length, 9);
      expect(entries.countByType(KnowledgeEntryType.faq), 2);
      expect(entries.countByType(KnowledgeEntryType.practicalExample), 2);
      expect(entries.countByType(KnowledgeEntryType.glossary), 3);
      expect(entries.countByType(KnowledgeEntryType.explanation), 2);

      final glossaryMatches = entries.filterEntries(
        query: 'holdover',
        type: KnowledgeEntryType.glossary,
      );
      expect(glossaryMatches.length, 1);
      expect(glossaryMatches.first.id, 'gls_holdover');
      expect(KnowledgeEntryType.practicalExample.badgeLabel, 'Example');
      expect(entries.filterEntries(query: 'INSPECTION'), isNotEmpty);
    });
  });

  group('KnowledgeLibraryScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: const KnowledgeLibraryScreen(),
      );
    }

    testWidgets(
      'renders summary badges, expanded first FAQ, and practical tip',
      (WidgetTester tester) async {
        await tester.pumpWidget(wrapScreen());

        expect(find.text('Knowledge Library'), findsOneWidget);
        expect(find.text('2 FAQs'), findsOneWidget);
        expect(find.text('2 Examples'), findsOneWidget);
        expect(find.text('3 Glossary'), findsOneWidget);
        expect(find.text('2 Guides'), findsOneWidget);

        expect(
          find.text('When must the landlord refund my security deposit?'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Request a written move-out acknowledgment signed by both parties on handover day.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('filters by category chip and expands glossary entry', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('knowledge_filter_glossary')));
      await tester.pumpAndSettle();

      expect(find.text('Lock-In Period'), findsOneWidget);
      expect(
        find.text('When must the landlord refund my security deposit?'),
        findsNothing,
      );

      await tester.tap(find.byKey(const Key('knowledge_card_gls_lock_in')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'A contractual window (commonly 3 to 6 months) during which neither landlord nor tenant can terminate the lease without facing agreed compensation or forfeiting notice/deposit terms.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('searches across entries and clears search', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.enterText(
        find.byKey(const Key('knowledge_search_field')),
        '11 Months',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Why Many Residential Agreements Use 11 Months'),
        findsOneWidget,
      );
      expect(find.text('Lock-In Period'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('knowledge_search_field')),
        'nonexistent-term-xyz',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('No knowledge entries match your search.'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('knowledge_search_clear')));
      await tester.pumpAndSettle();

      expect(
        find.text('When must the landlord refund my security deposit?'),
        findsOneWidget,
      );
    });
  });

  testWidgets('RentalAgreementScreen opens Knowledge Library from AppBar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    await tester.tap(find.byKey(const Key('open_knowledge_library_button')));
    await tester.pumpAndSettle();

    expect(find.text('Knowledge Library'), findsOneWidget);
    expect(find.text('2 FAQs'), findsOneWidget);
  });
}
