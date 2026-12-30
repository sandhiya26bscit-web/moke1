import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/house_inspection_data.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/house_inspection.dart';
import 'package:moke1/screens/house_inspection_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('HouseInspectionReport unit tests', () {
    test('calculates summary totals accurately', () {
      final report = HouseInspectionData.sampleReport();

      expect(report.rooms.length, 4);
      expect(report.totalFurniture, 9);
      expect(report.totalDamages, 3);
      expect(report.totalPhotos, 5);
      expect(report.roomsNeedingRepair, 1);
    });

    test('exposes condition, severity, and photo tag labels', () {
      expect(ConditionRating.good.label, 'Good');
      expect(ConditionRating.fair.label, 'Fair');
      expect(ConditionRating.needsRepair.label, 'Needs Repair');
      expect(DamageSeverity.high.label, 'High');
      expect(PhotoTag.meterReading.label, 'Meter');
    });
  });

  group('HouseInspectionScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: HouseInspectionScreen(
          initialReport: HouseInspectionData.sampleReport(),
        ),
      );
    }

    testWidgets(
      'renders report summary and first expanded room details',
      (WidgetTester tester) async {
        await tester.pumpWidget(wrapScreen());

        expect(find.text('House Inspection Report'), findsOneWidget);
        expect(find.text('Green Meadow Apartment 4B'), findsOneWidget);
        expect(find.text('4 rooms'), findsOneWidget);
        expect(find.text('9 furniture'), findsOneWidget);
        expect(find.text('3 damages'), findsOneWidget);
        expect(find.text('5 photos'), findsOneWidget);

        expect(find.text('Living Room'), findsOneWidget);
        expect(find.text('3-Seater Fabric Sofa'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Living room wide view'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Living room wide view'), findsOneWidget);
        expect(
          find.text('Minor scuff mark near balcony sliding door frame'),
          findsOneWidget,
        );
      },
    );

    testWidgets('filters rooms by condition chip', (WidgetTester tester) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('inspection_filter_needsRepair')));
      await tester.pumpAndSettle();

      expect(find.text('Bathroom'), findsOneWidget);
      expect(find.text('Living Room'), findsNothing);
      expect(find.text('Kitchen'), findsNothing);

      await tester.tap(find.byKey(const Key('inspection_filter_all')));
      await tester.pumpAndSettle();

      expect(find.text('Living Room'), findsOneWidget);
    });

    testWidgets('adds a new damage record and updates total count', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final addDamageButton = find.byKey(const Key('add_damage_room_living'));
      await tester.scrollUntilVisible(
        addDamageButton,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(addDamageButton);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('save_damage_button')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a damage description.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('damage_description_field')),
        'Small dent on front entrance door',
      );
      await tester.tap(find.byKey(const Key('save_damage_button')));
      await tester.pumpAndSettle();

      expect(find.text('Small dent on front entrance door'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('4 damages'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('4 damages'), findsOneWidget);
    });

    testWidgets('adds a photographic record and updates photo count', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      final addPhotoButton = find.byKey(const Key('add_photo_room_living'));
      await tester.scrollUntilVisible(
        addPhotoButton,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(addPhotoButton);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('photo_caption_field')),
        'Window latch close-up',
      );
      await tester.enterText(
        find.byKey(const Key('photo_fileref_field')),
        'IMG_window_latch.jpg',
      );
      await tester.tap(find.byKey(const Key('save_photo_button')));
      await tester.pumpAndSettle();

      expect(find.text('Window latch close-up'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('6 photos'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('6 photos'), findsOneWidget);
    });

    testWidgets('edits room inspection notes', (WidgetTester tester) async {
      await tester.pumpWidget(wrapScreen());

      final editNotesButton = find.byKey(const Key('edit_notes_room_living'));
      await tester.scrollUntilVisible(
        editNotesButton,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(editNotesButton);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('room_notes_field')),
        'Repainted east wall before handover.',
      );
      await tester.tap(find.byKey(const Key('save_room_notes_button')));
      await tester.pumpAndSettle();

      expect(find.text('Repainted east wall before handover.'), findsOneWidget);
    });
  });

  testWidgets('AppShell navigates to Inspection tab', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    expect(find.text('Inspection'), findsOneWidget);

    await tester.tap(find.text('Inspection'));
    await tester.pumpAndSettle();

    expect(find.text('House Inspection Report'), findsOneWidget);
    expect(find.text('Living Room'), findsOneWidget);
  });
}
