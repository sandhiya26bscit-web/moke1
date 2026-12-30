import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/data/property_comparison_data.dart';
import 'package:moke1/main.dart';
import 'package:moke1/models/property_comparison.dart';
import 'package:moke1/screens/property_comparison_screen.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  group('RentalPropertyOption unit tests', () {
    test('calculates monthly expense, upfront cost, and best value', () {
      final props = PropertyComparisonData.sampleProperties();

      expect(props.selectedProperties.length, 2);
      expect(props[0].totalMonthlyExpense, 29700);
      expect(props[0].upfrontMoveInCost, 144000);
      expect(props[1].totalMonthlyExpense, 34000);
      expect(props[1].upfrontMoveInCost, 127500);

      expect(props.lowestMonthlyOutlay?.id, 'prop_green_meadow');
      expect(props.lowestDeposit?.id, 'prop_oakridge');
      expect(props.mostFacilities?.id, 'prop_oakridge');
    });

    test('returns null highlights when no properties are selected', () {
      final noneSelected = PropertyComparisonData.sampleProperties()
          .map((p) => p.copyWith(isSelected: false))
          .toList();

      expect(noneSelected.selectedProperties, isEmpty);
      expect(noneSelected.lowestMonthlyOutlay, isNull);
      expect(noneSelected.lowestDeposit, isNull);
      expect(noneSelected.mostFacilities, isNull);
    });
  });

  group('PropertyComparisonScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: PropertyComparisonScreen(
          initialProperties: PropertyComparisonData.sampleProperties(),
        ),
      );
    }

    testWidgets(
      'renders highlights, rent, deposits, location, and facilities',
      (WidgetTester tester) async {
        await tester.pumpWidget(wrapScreen());

        expect(find.text('Property Comparison'), findsOneWidget);
        expect(find.text('Comparison Highlights'), findsOneWidget);
        expect(
          find.text('Lowest monthly expense: Green Meadow 4B (₹29,700/mo)'),
          findsOneWidget,
        );
        expect(
          find.text('Lowest security deposit: Oakridge Villa 12 (₹100,000)'),
          findsOneWidget,
        );
        expect(find.text('Best Value'), findsOneWidget);
        expect(find.text('₹24,000'), findsOneWidget);
        expect(find.text('₹120,000'), findsOneWidget);
      },
    );

    testWidgets('toggles property selection chips dynamically', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('compare_chip_prop_silver_oak')));
      await tester.pumpAndSettle();

      expect(
        find.text('Lowest monthly expense: Silver Oak 2A (₹22,400/mo)'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('compare_chip_prop_green_meadow')));
      await tester.tap(find.byKey(const Key('compare_chip_prop_oakridge')));
      await tester.tap(find.byKey(const Key('compare_chip_prop_silver_oak')));
      await tester.pumpAndSettle();

      expect(
        find.text('Select at least one property above to view comparison.'),
        findsOneWidget,
      );
    });

    testWidgets('validates and adds a new property to compare', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      await tester.tap(find.byKey(const Key('add_property_option_fab')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('save_property_option_button')));
      await tester.pumpAndSettle();

      expect(find.text('Enter a property name.'), findsOneWidget);
      expect(find.text('Enter the locality.'), findsOneWidget);
      expect(find.text('Enter a valid monthly rent.'), findsOneWidget);
      expect(find.text('Enter a valid deposit amount.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('comp_name_field')),
        'Maple Heights 3A',
      );
      await tester.enterText(
        find.byKey(const Key('comp_locality_field')),
        'Whitefield Main Road',
      );
      await tester.enterText(
        find.byKey(const Key('comp_rent_field')),
        '20000',
      );
      await tester.enterText(
        find.byKey(const Key('comp_deposit_field')),
        '80000',
      );
      await tester.enterText(
        find.byKey(const Key('comp_maintenance_field')),
        '2000',
      );
      await tester.enterText(
        find.byKey(const Key('comp_utilities_field')),
        '2500',
      );
      await tester.enterText(
        find.byKey(const Key('comp_facilities_field')),
        'Parking, Lift',
      );
      await tester.tap(find.byKey(const Key('save_property_option_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Lowest monthly expense: Maple Heights 3A (₹24,500/mo)'),
        findsOneWidget,
      );
    });
  });

  testWidgets('RentalAgreementScreen opens Property Comparison from AppBar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RentalAgreementApp());

    await tester.tap(find.byKey(const Key('open_property_comparison_button')));
    await tester.pumpAndSettle();

    expect(find.text('Property Comparison'), findsOneWidget);
    expect(find.text('Comparison Highlights'), findsOneWidget);
  });
}
