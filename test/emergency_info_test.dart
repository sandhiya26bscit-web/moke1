import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/emergency_info_data.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/emergency_info.dart';
import 'package:moke1/screens/emergency_info_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('EmergencyInfoData unit tests', () {
    test('provides contacts, property info, safety procedures, and resources', () {
      const info = EmergencyInfoData.defaultInfo;

      expect(info.propertyAddress, isNotEmpty);
      expect(info.contacts.length, 4);
      expect(info.propertyDetails.length, 4);
      expect(info.safetyProcedures.length, 3);
      expect(info.supportResources.length, 3);
      expect(info.contacts.where((c) => c.isCritical).length, 2);
      expect(EmergencySectionFilter.safetyProcedures.label, 'Safety');
      for (final proc in info.safetyProcedures) {
        expect(proc.steps, isNotEmpty);
      }
    });
  });

  group('EmergencyInfoScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: const EmergencyInfoScreen(),
      );
    }

    testWidgets(
      'renders property address, emergency contacts, property info, safety, and resources',
      (WidgetTester tester) async {
        await tester.pumpWidget(wrapScreen());

        expect(find.text('Emergency Information'), findsOneWidget);
        expect(
          find.text(EmergencyInfoData.defaultInfo.propertyAddress),
          findsOneWidget,
        );
        expect(find.text('National Emergency Helpline'), findsOneWidget);
        expect(find.text('Critical'), findsWidgets);

        await tester.scrollUntilVisible(
          find.text('Main Water Shutoff Valve'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Main Water Shutoff Valve'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Gas Leak Response'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Gas Leak Response'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('BESCOM Power Helpline'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('BESCOM Power Helpline'), findsOneWidget);
      },
    );

    testWidgets('filters sections by chip and search query', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('emergency_filter_propertyInfo')));
      await tester.pumpAndSettle();

      expect(find.text('Main Water Shutoff Valve'), findsOneWidget);
      expect(find.text('National Emergency Helpline'), findsNothing);

      await tester.tap(find.byKey(const Key('emergency_filter_all')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('emergency_search_field')),
        'Fire & Smoke',
      );
      await tester.pumpAndSettle();

      expect(find.text('Fire & Smoke Evacuation'), findsOneWidget);
      expect(find.text('National Emergency Helpline'), findsNothing);

      await tester.tap(find.byKey(const Key('emergency_search_clear')));
      await tester.pumpAndSettle();

      expect(find.text('National Emergency Helpline'), findsOneWidget);
    });

    testWidgets('copies contact phone and expands safety procedure steps', (
      WidgetTester tester,
    ) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(wrapScreen());

      await tester.tap(
        find.byKey(const Key('copy_contact_cnt_emergency_helpline')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Copied: 112'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('emergency_filter_safetyProcedures')),
      );
      await tester.pumpAndSettle();

      final fireTile = find.byKey(const Key('procedure_tile_proc_fire'));
      await tester.ensureVisible(fireTile);
      await tester.pumpAndSettle();
      await tester.tap(fireTile);
      await tester.pumpAndSettle();

      expect(
        find.text('Activate the nearest corridor fire alarm call point.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('RentalAgreementScreen opens Emergency Info from AppBar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    await tester.tap(find.byKey(const Key('open_emergency_info_button')));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Information'), findsOneWidget);
    expect(find.text('National Emergency Helpline'), findsOneWidget);
  });
}
