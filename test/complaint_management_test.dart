import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/complaint_data.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/complaint.dart';
import 'package:moke1/screens/complaint_management_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('PropertyComplaint unit tests', () {
    test('copyWith updates status and notes without mutating original', () {
      final original = ComplaintData.sampleComplaints().first;
      final updatedAt = DateTime(2026, 12, 30);
      final newNote = ComplaintNote(
        id: 'note_new',
        author: 'Landlord',
        text: 'Plumber booked for 4 PM.',
        createdAt: updatedAt,
      );

      final updated = original.copyWith(
        status: ComplaintStatus.inProgress,
        updatedAt: updatedAt,
        notes: [...original.notes, newNote],
      );

      expect(original.status, ComplaintStatus.open);
      expect(original.notes.length, 1);
      expect(updated.status, ComplaintStatus.inProgress);
      expect(updated.notes.length, 2);
      expect(updated.updatedAt, updatedAt);
    });

    test('provides readable labels for categories, priorities, and statuses', () {
      expect(ComplaintCategory.plumbing.label, 'Plumbing');
      expect(ComplaintCategory.electrical.label, 'Electrical');
      expect(ComplaintPriority.high.label, 'High');
      expect(ComplaintStatus.inProgress.label, 'In Progress');
      expect(ComplaintStatus.closed.label, 'Closed');
    });
  });

  group('ComplaintManagementScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: ComplaintManagementScreen(
          initialComplaints: ComplaintData.sampleComplaints(),
        ),
      );
    }

    testWidgets('renders summary counts and expanded first complaint', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      expect(find.text('Complaints'), findsOneWidget);
      expect(find.text('Washbasin tap leaking'), findsOneWidget);
      expect(find.text('Track Status'), findsOneWidget);
      expect(
        find.text('Reported with photo reference from move-in inspection.'),
        findsOneWidget,
      );
    });

    testWidgets('filters complaints by status chip and search query', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('complaint_filter_resolved')));
      await tester.pumpAndSettle();

      expect(find.text('Balcony LED bulb flickering'), findsOneWidget);
      expect(find.text('Washbasin tap leaking'), findsNothing);

      await tester.tap(find.byKey(const Key('complaint_filter_all')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('complaint_search_field')),
        'hinge',
      );
      await tester.pumpAndSettle();

      expect(find.text('Loose overhead cabinet hinge'), findsOneWidget);
      expect(find.text('Washbasin tap leaking'), findsNothing);

      await tester.tap(find.byKey(const Key('complaint_search_clear')));
      await tester.pumpAndSettle();

      expect(find.text('Washbasin tap leaking'), findsOneWidget);
    });

    testWidgets('validates and submits a new complaint', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('submit_complaint_fab')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('save_complaint_button')));
      await tester.pumpAndSettle();

      expect(find.text('Enter an issue title.'), findsOneWidget);
      expect(find.text('Enter the affected location.'), findsOneWidget);
      expect(find.text('Enter issue details.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('complaint_title_field')),
        'Water heater not heating',
      );
      await tester.enterText(
        find.byKey(const Key('complaint_location_field')),
        'Master Bathroom',
      );
      await tester.enterText(
        find.byKey(const Key('complaint_description_field')),
        'Power indicator turns on but water stays cold.',
      );
      await tester.tap(find.byKey(const Key('save_complaint_button')));
      await tester.pumpAndSettle();

      expect(find.text('Water heater not heating'), findsOneWidget);
      expect(find.text('Master Bathroom'), findsOneWidget);
    });

    testWidgets('attaches a note and updates complaint status', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final addNoteButton = find.byKey(const Key('add_note_cmp_tap_leak'));
      await tester.scrollUntilVisible(
        addNoteButton,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(addNoteButton);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('complaint_note_text_field')),
        'Plumber confirmed visit for 5 PM.',
      );
      await tester.tap(find.byKey(const Key('save_complaint_note_button')));
      await tester.pumpAndSettle();

      expect(find.text('Plumber confirmed visit for 5 PM.'), findsOneWidget);

      final inProgressChip = find.byKey(
        const Key('complaint_status_cmp_tap_leak_inProgress'),
      );
      await tester.ensureVisible(inProgressChip);
      await tester.pumpAndSettle();
      await tester.tap(inProgressChip);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('complaint_filter_inProgress')),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('complaint_filter_inProgress')));
      await tester.pumpAndSettle();

      expect(find.text('Washbasin tap leaking'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Loose overhead cabinet hinge'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Loose overhead cabinet hinge'), findsOneWidget);
    });
  });

  testWidgets('AppShell navigates to Complaints tab', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    await tester.tap(find.text('Complaints'));
    await tester.pumpAndSettle();

    expect(find.text('Submit Complaint'), findsOneWidget);
    expect(find.text('Washbasin tap leaking'), findsOneWidget);
  });
}
