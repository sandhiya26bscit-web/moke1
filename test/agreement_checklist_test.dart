import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/agreement_checklist_data.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/agreement_checklist.dart';
import 'package:moke1/screens/agreement_checklist_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('ChecklistItemList unit tests', () {
    test('calculates section counts, progress, and readiness accurately', () {
      final items = AgreementChecklistData.defaultItems();

      expect(items.length, 18);
      expect(items.completedCount, 0);
      expect(items.requiredCount, 16);
      expect(items.isReadyToFinalize, isFalse);
      expect(items.forSection(ChecklistSection.documentVerification).length, 4);
      expect(items.forSection(ChecklistSection.paymentConditions).length, 4);
      expect(items.forSection(ChecklistSection.importantClauses).length, 4);
      expect(items.forSection(ChecklistSection.signatures).length, 3);
      expect(items.forSection(ChecklistSection.renewalDetails).length, 3);

      final allRequiredDone = items
          .map((item) => item.isRequired ? item.copyWith(isCompleted: true) : item)
          .toList();
      expect(allRequiredDone.completedRequiredCount, 16);
      expect(allRequiredDone.isReadyToFinalize, isTrue);
    });
  });

  group('RentalAgreementChecklistScreen widget tests', () {
    Widget wrapScreen({List<ChecklistItem>? items}) {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: RentalAgreementChecklistScreen(initialItems: items),
      );
    }

    testWidgets('renders progress header and all 5 checklist sections', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      expect(find.text('Agreement Checklist'), findsOneWidget);
      expect(find.text('0 of 18 items completed'), findsOneWidget);
      expect(find.text('Required: 0/16'), findsOneWidget);
      expect(find.text('Document Verification'), findsWidgets);
    });

    testWidgets('toggles items, updates progress, and resets checklist', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('checklist_tile_chk_doc_id')));
      await tester.pumpAndSettle();

      expect(find.text('1 of 18 items completed'), findsOneWidget);
      expect(find.text('Required: 1/16'), findsOneWidget);

      await tester.tap(find.byKey(const Key('reset_checklist_button')));
      await tester.pumpAndSettle();

      expect(find.text('0 of 18 items completed'), findsOneWidget);
      expect(find.text('Required: 0/16'), findsOneWidget);
    });

    testWidgets('filters checklist by section chip', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final sigFilter = find.byKey(const Key('checklist_filter_signatures'));
      await tester.scrollUntilVisible(
        sigFilter,
        200,
        scrollable: find.byType(Scrollable).at(1),
      );
      await tester.pumpAndSettle();
      await tester.tap(sigFilter);
      await tester.pumpAndSettle();

      expect(find.text('Execute on required stamp paper'), findsOneWidget);
      expect(find.text('Verify landlord & tenant photo IDs'), findsNothing);
    });

    testWidgets('shows Ready to finalize badge when all required items checked', (
      WidgetTester tester,
    ) async {
      const miniItems = [
        ChecklistItem(
          id: 'req_1',
          title: 'Required check',
          description: 'Must be completed.',
          section: ChecklistSection.signatures,
          isRequired: true,
        ),
        ChecklistItem(
          id: 'opt_1',
          title: 'Optional check',
          description: 'Nice to have.',
          section: ChecklistSection.renewalDetails,
          isRequired: false,
        ),
      ];

      await tester.pumpWidget(wrapScreen(items: miniItems));
      expect(find.text('Ready to finalize'), findsNothing);

      await tester.tap(find.byKey(const Key('checklist_tile_req_1')));
      await tester.pumpAndSettle();

      expect(find.text('Ready to finalize'), findsOneWidget);
    });
  });

  testWidgets('RentalAgreementScreen opens checklist from AppBar button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    await tester.tap(find.byKey(const Key('open_checklist_button')));
    await tester.pumpAndSettle();

    expect(find.text('Agreement Checklist'), findsOneWidget);
    expect(find.text('0 of 18 items completed'), findsOneWidget);
  });
}
