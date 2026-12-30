import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/l10n/app_localizations.dart';
import 'package:moke1/main.dart';

void main() {
  group('LocaleController and AppStrings unit tests', () {
    test('notifies listeners when language changes', () {
      final controller = LocaleController();
      var notifyCount = 0;
      controller.addListener(() => notifyCount++);

      expect(controller.language, AppLanguage.english);
      controller.setLanguage(AppLanguage.english);
      expect(notifyCount, 0);

      controller.setLanguage(AppLanguage.tamil);
      expect(controller.language, AppLanguage.tamil);
      expect(notifyCount, 1);

      controller.setLanguage(AppLanguage.hindi);
      expect(controller.language, AppLanguage.hindi);
      expect(notifyCount, 2);
    });

    test('provides distinct translations for English, Tamil, and Hindi', () {
      const en = AppStrings(AppLanguage.english);
      const ta = AppStrings(AppLanguage.tamil);
      const hi = AppStrings(AppLanguage.hindi);

      expect(en.rentalAgreementTitle, 'Rental Agreement');
      expect(ta.rentalAgreementTitle, 'வாடகை ஒப்பந்தம்');
      expect(hi.rentalAgreementTitle, 'किराया अनुबंध');

      expect(en.tabAgreement, 'Agreement');
      expect(ta.tabAgreement, 'ஒப்பந்தம்');
      expect(hi.tabAgreement, 'अनुबंध');

      expect(en.tabRepairs, 'Repairs');
      expect(ta.tabRepairs, 'பழுதுபார்ப்பு');
      expect(hi.tabRepairs, 'मरम्मत');
    });
  });

  group('Multi-language widget switching tests', () {
    testWidgets(
      'switches between English, Tamil, and Hindi via LanguageSelectorButton',
      (WidgetTester tester) async {
        await tester.pumpWidget(const RentalAgreementApp());

        expect(find.text('Rental Agreement'), findsOneWidget);
        expect(find.text('Agreement'), findsOneWidget);
        expect(find.text('Expiry'), findsOneWidget);
        expect(find.text('Inspection'), findsOneWidget);
        expect(find.text('Complaints'), findsOneWidget);
        expect(find.text('Repairs'), findsOneWidget);

        // Switch to Tamil
        await tester.tap(find.byKey(const Key('language_selector_button')));
        await tester.pumpAndSettle();

        expect(find.text('Select Language'), findsOneWidget);
        await tester.tap(find.byKey(const Key('language_option_tamil')));
        await tester.pumpAndSettle();

        expect(find.text('வாடகை ஒப்பந்தம்'), findsOneWidget);
        expect(find.text('ஒப்பந்தம்'), findsOneWidget);
        expect(find.text('காலாவதி'), findsOneWidget);
        expect(find.text('ஆய்வு'), findsOneWidget);
        expect(find.text('புகார்கள்'), findsOneWidget);
        expect(find.text('பழுதுபார்ப்பு'), findsOneWidget);
        expect(find.text('விதிகள்'), findsOneWidget);

        // Switch to Hindi
        await tester.tap(find.byKey(const Key('language_selector_button')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('language_option_hindi')));
        await tester.pumpAndSettle();

        expect(find.text('किराया अनुबंध'), findsOneWidget);
        expect(find.text('अनुबंध'), findsOneWidget);
        expect(find.text('समाप्ति'), findsOneWidget);
        expect(find.text('निरीक्षण'), findsOneWidget);
        expect(find.text('शिकायतें'), findsOneWidget);
        expect(find.text('मरम्मत'), findsOneWidget);
        expect(find.text('शर्तें'), findsOneWidget);

        // Switch back to English
        await tester.tap(find.byKey(const Key('language_selector_button')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('language_option_english')));
        await tester.pumpAndSettle();

        expect(find.text('Rental Agreement'), findsOneWidget);
        expect(find.text('Agreement'), findsOneWidget);
      },
    );

    testWidgets('navigates tabs and renders translated screen titles', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const RentalAgreementApp(initialLanguage: AppLanguage.tamil),
      );

      await tester.tap(find.text('பழுதுபார்ப்பு'));
      await tester.pumpAndSettle();

      expect(find.text('பழுதுபார்ப்பு வரலாறு'), findsOneWidget);
      expect(find.text('பழுது சேர்'), findsOneWidget);
    });
  });
}
