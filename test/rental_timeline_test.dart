import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/rental_timeline_data.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/rental_timeline.dart';
import 'package:moke1/screens/rental_timeline_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  final referenceDate = DateTime(2026, 12, 30);

  group('RentalTimelineList unit tests', () {
    test('counts statuses and filters/sorts events accurately', () {
      final events = RentalTimelineData.sampleEvents(referenceDate);

      expect(events.length, 6);
      expect(events.completedCount, 3);
      expect(events.upcomingCount, 3);

      final agreementEvents = events.filterAndSort(
        type: TimelineEventType.agreement,
      );
      expect(agreementEvents.length, 2);
      expect(agreementEvents.first.id, 'tl_lease_expiry');
      expect(agreementEvents.last.id, 'tl_agreement_signed');

      final searchMatches = events.filterAndSort(query: 'inspection');
      expect(searchMatches.length, 1);
      expect(searchMatches.first.id, 'tl_move_in_inspection');
      expect(TimelineEventType.maintenance.label, 'Maintenance');
      expect(TimelineEventStatus.dueSoon.label, 'Due Soon');

      final reopened = searchMatches.first.copyWith(
        status: TimelineEventStatus.upcoming,
      );
      expect(reopened.status, TimelineEventStatus.upcoming);
    });
  });

  group('RentalTimelineScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: RentalTimelineScreen(
          initialEvents: RentalTimelineData.sampleEvents(referenceDate),
          referenceDate: referenceDate,
        ),
      );
    }

    testWidgets(
      'renders summary stats and chronological rental events',
      (WidgetTester tester) async {
        await tester.pumpWidget(wrapScreen());

        expect(find.text('Rental Timeline'), findsOneWidget);
        expect(find.text('11-Month Lease Expiry'), findsOneWidget);
        expect(find.text('Monthly Rent Due'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Rental Agreement Executed'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Rental Agreement Executed'), findsOneWidget);
      },
    );

    testWidgets('filters by event type chip and search query', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('timeline_filter_maintenance')));
      await tester.pumpAndSettle();

      expect(find.text('Bathroom Tap Washer Replacement'), findsOneWidget);
      expect(find.text('Monthly Rent Due'), findsNothing);

      await tester.tap(find.byKey(const Key('timeline_filter_all')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('timeline_search_field')),
        'Keys & Access',
      );
      await tester.pumpAndSettle();

      expect(find.text('Keys & Access Cards Handover'), findsOneWidget);
      expect(find.text('Monthly Rent Due'), findsNothing);

      await tester.tap(find.byKey(const Key('timeline_search_clear')));
      await tester.pumpAndSettle();

      expect(find.text('11-Month Lease Expiry'), findsOneWidget);
    });

    testWidgets('toggles event completion and adds a new timeline event', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final toggleRent = find.byKey(const Key('toggle_timeline_tl_rent_due_jan'));
      await tester.ensureVisible(toggleRent);
      await tester.pumpAndSettle();
      await tester.tap(toggleRent);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('add_timeline_event_fab')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('save_timeline_event_button')));
      await tester.pumpAndSettle();

      expect(find.text('Enter an event title.'), findsOneWidget);
      expect(find.text('Enter a description.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('timeline_title_field')),
        'Society Move-In Permit',
      );
      await tester.enterText(
        find.byKey(const Key('timeline_description_field')),
        'Approved lift slot from 10 AM to 1 PM.',
      );
      await tester.enterText(
        find.byKey(const Key('timeline_reference_field')),
        'Permit #42',
      );
      await tester.tap(find.byKey(const Key('save_timeline_event_button')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Society Move-In Permit'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Society Move-In Permit'), findsOneWidget);
    });
  });

  testWidgets('ExpiryTrackerScreen opens Rental Timeline from AppBar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    await tester.tap(find.text('Expiry'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_rental_timeline_button')));
    await tester.pumpAndSettle();

    expect(find.text('Rental Timeline'), findsOneWidget);
    expect(find.text('11-Month Lease Expiry'), findsOneWidget);
  });
}
