import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/agreement_expiry.dart';
import 'package:moke1/screens/expiry_tracker_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  final referenceDate = DateTime(2026, 12, 30);

  List<TrackedAgreement> buildSample() => [
        TrackedAgreement(
          id: 'exp_soon',
          propertyName: 'Cedar Heights 5A',
          tenantName: 'Ananya Rao',
          startDate: DateTime(2026, 2, 1),
          expiryDate: DateTime(2027, 1, 14),
          reminderDaysBefore: 30,
        ),
        TrackedAgreement(
          id: 'active_one',
          propertyName: 'Pine Crest 9B',
          tenantName: 'Vikram Menon',
          startDate: DateTime(2026, 7, 1),
          expiryDate: DateTime(2027, 6, 30),
          reminderDaysBefore: 30,
        ),
        TrackedAgreement(
          id: 'expired_one',
          propertyName: 'Elm Court 1D',
          tenantName: 'Sneha Patel',
          startDate: DateTime(2025, 12, 15),
          expiryDate: DateTime(2026, 12, 15),
          reminderDaysBefore: 30,
        ),
        TrackedAgreement(
          id: 'renewed_one',
          propertyName: 'Birch View 3C',
          tenantName: 'Rohan Das',
          startDate: DateTime(2026, 1, 1),
          expiryDate: DateTime(2027, 2, 10),
          reminderDaysBefore: 30,
          isRenewed: true,
        ),
      ];

  group('TrackedAgreement unit tests', () {
    test('calculates status, remaining days, and reminder date correctly', () {
      final items = buildSample();
      final expiringSoon = items[0];
      final active = items[1];
      final expired = items[2];
      final renewed = items[3];

      expect(expiringSoon.daysRemaining(referenceDate), 15);
      expect(expiringSoon.statusAt(referenceDate), AgreementStatus.expiringSoon);
      expect(expiringSoon.shouldShowReminder(referenceDate), isTrue);
      expect(expiringSoon.reminderDate, DateTime(2026, 12, 15));
      expect(formatAgreementDate(expiringSoon.expiryDate), '14 Jan 2027');

      expect(active.statusAt(referenceDate), AgreementStatus.active);
      expect(active.shouldShowReminder(referenceDate), isFalse);

      expect(expired.statusAt(referenceDate), AgreementStatus.expired);
      expect(expired.daysRemaining(referenceDate), -15);
      expect(expired.remainingSummary(referenceDate), 'Expired 15 days ago');
      expect(expired.shouldShowReminder(referenceDate), isFalse);

      expect(renewed.statusAt(referenceDate), AgreementStatus.renewed);
      expect(renewed.shouldShowReminder(referenceDate), isFalse);
      expect(renewed.remainingSummary(referenceDate), 'Renewed for next term');
    });
  });

  group('ExpiryTrackerScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: ExpiryTrackerScreen(
          initialAgreements: buildSample(),
          referenceDate: referenceDate,
        ),
      );
    }

    testWidgets('renders dates, statuses, and renewal reminder banner', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      expect(find.text('Expiry Tracker'), findsOneWidget);
      expect(
        find.byKey(const Key('renewal_reminders_banner')),
        findsOneWidget,
      );
      expect(
        find.text('1 renewal reminder requires attention.'),
        findsOneWidget,
      );
      expect(find.text('Elm Court 1D'), findsOneWidget);
      expect(find.text('Cedar Heights 5A'), findsOneWidget);
      expect(find.text('15 Dec 2026'), findsWidgets);
      expect(find.text('14 Jan 2027'), findsOneWidget);
    });

    testWidgets('filters agreements by status chips', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('filter_chip_expired')));
      await tester.pumpAndSettle();

      expect(find.text('Elm Court 1D'), findsOneWidget);
      expect(find.text('Cedar Heights 5A'), findsNothing);
      expect(find.text('Pine Crest 9B'), findsNothing);

      await tester.tap(find.byKey(const Key('filter_chip_all')));
      await tester.pumpAndSettle();

      expect(find.text('Cedar Heights 5A'), findsOneWidget);
    });

    testWidgets('toggles renewal reminder and hides banner', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      expect(
        find.byKey(const Key('renewal_reminders_banner')),
        findsOneWidget,
      );

      final reminderSwitch = find.byKey(const Key('reminder_switch_exp_soon'));
      await tester.ensureVisible(reminderSwitch);
      await tester.pumpAndSettle();
      await tester.tap(reminderSwitch);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('renewal_reminders_banner')),
        findsNothing,
      );
    });

    testWidgets('marks agreement as renewed and updates status', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final renewButton = find.byKey(const Key('renew_agreement_exp_soon'));
      await tester.ensureVisible(renewButton);
      await tester.pumpAndSettle();
      await tester.tap(renewButton);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('renewal_reminders_banner')),
        findsNothing,
      );

      final renewedChip = find.byKey(const Key('filter_chip_renewed'));
      await tester.scrollUntilVisible(
        renewedChip,
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(renewedChip);
      await tester.pumpAndSettle();

      expect(find.text('Cedar Heights 5A'), findsOneWidget);
      expect(find.text('Birch View 3C'), findsOneWidget);
    });

    testWidgets('validates and adds a new agreement', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('add_agreement_fab')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('save_agreement_button')));
      await tester.pumpAndSettle();

      expect(find.text('Enter a property name.'), findsOneWidget);
      expect(find.text('Enter a tenant name.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('add_property_field')),
        'Lotus Park 8F',
      );
      await tester.enterText(
        find.byKey(const Key('add_tenant_field')),
        'Divya Subramanian',
      );
      await tester.tap(find.byKey(const Key('save_agreement_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('filter_chip_active')));
      await tester.pumpAndSettle();

      final added = find.text('Lotus Park 8F');
      await tester.scrollUntilVisible(
        added,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(added, findsOneWidget);
      expect(find.text('Tenant: Divya Subramanian'), findsOneWidget);
    });
  });

  testWidgets('AppShell navigates between Agreement Guide and Expiry Tracker', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    expect(find.text('Agreement Guide'), findsOneWidget);
    expect(find.text('Expiry Tracker'), findsOneWidget);
    expect(find.text('Rental Agreement'), findsOneWidget);

    await tester.tap(find.text('Expiry Tracker'));
    await tester.pumpAndSettle();

    expect(find.text('Add Agreement'), findsOneWidget);
    expect(find.text('Silver Oak Studio 2A'), findsOneWidget);
  });
}
