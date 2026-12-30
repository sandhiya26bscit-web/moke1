import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moke1/models/rental_export.dart';
import 'package:moke1/screens/expense_analytics_screen.dart';
import 'package:moke1/screens/rental_export_screen.dart';
import 'package:moke1/services/pdf_export_service.dart';
import 'package:moke1/theme/app_theme.dart';

void main() {
  final referenceDate = DateTime(2026, 12, 30);

  group('RentalPdfExportService unit tests', () {
    test('generates valid multi-section PDF bytes and saves to file', () async {
      final result = RentalPdfExportService.generatePdf(
        sections: ExportSectionType.values.toSet(),
        propertyName: 'Green Meadow Apartment 4B',
        referenceDate: referenceDate,
      );

      final pdfString = latin1.decode(result.pdfBytes);
      expect(pdfString.startsWith('%PDF-1.4\n'), isTrue);
      expect(pdfString.trimRight().endsWith('%%EOF'), isTrue);
      expect(pdfString.contains('xref'), isTrue);
      expect(pdfString.contains('1. Rental Summary'), isTrue);
      expect(pdfString.contains('2. Payment History'), isTrue);
      expect(pdfString.contains('3. Expense Records'), isTrue);
      expect(pdfString.contains('4. Rental Agreement Checklist'), isTrue);
      expect(result.pageCount, greaterThanOrEqualTo(1));
      expect(result.fileName, 'green_meadow_apartment_4b_export.pdf');

      final tempDir = await Directory.systemTemp.createTemp('moke1_pdf_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final savedFile = await RentalPdfExportService.saveToDirectory(
        result,
        tempDir,
      );
      expect(await savedFile.exists(), isTrue);
      expect(await savedFile.length(), result.byteSize);
    });

    test('exports only selected sections when filtered', () {
      final result = RentalPdfExportService.generatePdf(
        sections: {ExportSectionType.paymentHistory},
        propertyName: 'Oakridge Villa 12',
        referenceDate: referenceDate,
      );

      final pdfString = latin1.decode(result.pdfBytes);
      expect(pdfString.contains('2. Payment History'), isTrue);
      expect(pdfString.contains('1. Rental Summary'), isFalse);
      expect(pdfString.contains('3. Expense Records'), isFalse);
      expect(pdfString.contains('4. Rental Agreement Checklist'), isFalse);
    });

    test('sanitizes special PDF characters and handles empty builder', () {
      final emptyBuilder = PdfDocumentBuilder();
      final emptyBuilt = emptyBuilder.build();
      expect(emptyBuilt.pageCount, 1);
      expect(latin1.decode(emptyBuilt.bytes), contains('Empty Document'));

      final special = PdfDocumentBuilder()
        ..addTitle(r'Rent (Apt 4B) \ ₹24,000');
      final built = special.build();
      final raw = latin1.decode(built.bytes);
      expect(raw, contains(r'Rent \(Apt 4B\) \\ INR 24,000'));
    });
  });

  group('RentalExportScreen widget tests', () {
    Widget wrapScreen() {
      return MaterialApp(
        theme: AgreementTheme.light,
        home: RentalExportScreen(referenceDate: referenceDate),
      );
    }

    testWidgets('validates empty selection and generates PDF preview card', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapScreen());

      expect(find.text('Export Rental Data'), findsOneWidget);

      await tester.tap(find.byKey(const Key('export_clear_all_button')));
      await tester.pumpAndSettle();

      final generateBtn = find.byKey(const Key('generate_pdf_button'));
      await tester.scrollUntilVisible(
        generateBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(generateBtn);
      await tester.pumpAndSettle();

      expect(
        find.text('Select at least one section to export.'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('export_select_all_button')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('export_select_all_button')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        generateBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(generateBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byKey(const Key('pdf_preview_card')), findsOneWidget);
      expect(
        find.text('green_meadow_apartment_4b_export.pdf'),
        findsOneWidget,
      );
      expect(find.text('PDF Content Preview'), findsOneWidget);
    });
  });

  testWidgets('ExpenseAnalyticsScreen opens Rental Export from AppBar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AgreementTheme.light,
        home: const ExpenseAnalyticsScreen(),
      ),
    );

    await tester.tap(find.byKey(const Key('open_rental_export_button')));
    await tester.pumpAndSettle();

    expect(find.text('Export Rental Data'), findsOneWidget);
    expect(find.text('Generate PDF Document'), findsOneWidget);
  });
}
