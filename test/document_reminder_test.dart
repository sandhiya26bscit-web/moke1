import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/document_reminder_data.dart';
import 'package:moke1/models/document_reminder.dart';
import 'package:moke1/screens/agreement_checklist_screen.dart';
import 'package:moke1/screens/document_reminder_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  final referenceDate = DateTime(2026, 12, 30);

  group('TrackedDocument unit tests', () {
    test('calculates status, remaining days, reminder date, and counts', () {
      final docs = DocumentReminderData.sampleDocuments(referenceDate);

      expect(docs.length, 4);
      expect(docs.expiringSoonCount(referenceDate), 2);
      expect(docs.expiredCount(referenceDate), 1);
      expect(docs.dueNotificationsCount(referenceDate), 2);

      final lease = docs.first;
      expect(lease.daysRemaining(referenceDate), 12);
      expect(lease.statusAt(referenceDate), DocumentExpiryStatus.expiringSoon);
      expect(lease.shouldNotify(referenceDate), isTrue);
      expect(lease.reminderDate, DateTime(2026, 12, 12));

      final insurance = docs[1];
      expect(insurance.statusAt(referenceDate), DocumentExpiryStatus.valid);
      expect(insurance.shouldNotify(referenceDate), isFalse);

      final permit = docs[3];
      expect(permit.statusAt(referenceDate), DocumentExpiryStatus.expired);
      expect(permit.remainingLabel(referenceDate), 'Expired 10 days ago');

      final dueToday = TrackedDocument(
        id: 'due_today',
        title: 'Today Doc',
        category: DocumentCategory.permitAndPass,
        referenceNumber: 'REF-0',
        issuedDate: referenceDate.subtract(const Duration(days: 30)),
        expiryDate: referenceDate,
      );
      expect(dueToday.remainingLabel(referenceDate), 'Expires today');
      expect(
        dueToday.remainingLabel(referenceDate.subtract(const Duration(days: 1))),
        '1 day left',
      );
      expect(
        dueToday.remainingLabel(referenceDate.add(const Duration(days: 1))),
        'Expired 1 day ago',
      );
    });
  });

  group('DocumentReminderScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: DocumentReminderScreen(
          initialDocuments: DocumentReminderData.sampleDocuments(referenceDate),
          referenceDate: referenceDate,
        ),
      );
    }

    testWidgets(
      'renders document reminders, insurance records, and notification settings',
      (WidgetTester tester) async {
        await tester.pumpWidget(wrapScreen());

        expect(find.text('Document Reminders'), findsOneWidget);
        expect(find.byKey(const Key('doc_alerts_banner')), findsOneWidget);
        expect(find.text('2 document reminders are active.'), findsOneWidget);
        expect(find.text('Notification Settings'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('11-Month Lease Renewal'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('11-Month Lease Renewal'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Renter Contents Insurance'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Renter Contents Insurance'), findsOneWidget);
      },
    );

    testWidgets('toggles global notification settings and per-document alert', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('setting_push_alerts_switch')));
      await tester.pumpAndSettle();

      final leaseSwitch = find.byKey(
        const Key('doc_reminder_switch_doc_lease_renewal'),
      );
      await tester.scrollUntilVisible(
        leaseSwitch,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(leaseSwitch);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('doc_alerts_banner')),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('1 document reminder is active.'), findsOneWidget);
    });

    testWidgets('filters by category and adds a new document reminder', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final insuranceFilter = find.byKey(
        const Key('doc_filter_insuranceRecord'),
      );
      await tester.scrollUntilVisible(
        insuranceFilter,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(insuranceFilter);
      await tester.pumpAndSettle();

      expect(find.text('Renter Contents Insurance'), findsOneWidget);
      expect(find.text('11-Month Lease Renewal'), findsNothing);

      await tester.tap(find.byKey(const Key('add_document_reminder_fab')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('save_document_button')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a document name.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('doc_title_field')),
        'Home Appliance Policy',
      );
      await tester.enterText(
        find.byKey(const Key('doc_reference_field')),
        'POL-2027-01',
      );
      await tester.tap(find.byKey(const Key('save_document_button')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Home Appliance Policy'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Home Appliance Policy'), findsOneWidget);
    });
  });

  testWidgets('RentalAgreementChecklistScreen opens Document Reminders', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AgreementTheme.light,
        home: const RentalAgreementChecklistScreen(),
      ),
    );

    await tester.tap(find.byKey(const Key('open_document_reminders_button')));
    await tester.pumpAndSettle();

    expect(find.text('Document Reminders'), findsOneWidget);
    expect(find.text('Notification Settings'), findsOneWidget);
  });
}
