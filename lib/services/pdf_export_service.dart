import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../data/agreement_checklist_data.dart';
import '../data/expense_analytics_data.dart';
import '../data/payment_reminder_data.dart';
import '../data/rental_agreement_data.dart';
import '../models/agreement_checklist.dart';
import '../models/agreement_expiry.dart';
import '../models/expense_analytics.dart';
import '../models/payment_reminder.dart';
import '../models/rental_export.dart';

class _PdfLine {
  const _PdfLine({
    required this.text,
    this.isHeading = false,
    this.isTitle = false,
  });

  final String text;
  final bool isHeading;
  final bool isTitle;
}

class PdfDocumentBuilder {
  final List<_PdfLine> _lines = [];

  void addTitle(String text) {
    _lines.add(_PdfLine(text: text, isTitle: true));
  }

  void addHeading(String text) {
    _lines.add(_PdfLine(text: text, isHeading: true));
  }

  void addLine(String text) {
    _lines.add(_PdfLine(text: text));
  }

  void addBlankLine() {
    _lines.add(const _PdfLine(text: ''));
  }

  int get lineCount => _lines.length;

  List<String> get previewLines =>
      _lines.map((l) => l.text).where((t) => t.isNotEmpty).toList();

  static String _sanitizeAscii(String input) {
    final normalized = input
        .replaceAll('₹', 'INR ')
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('•', '|');
    final buffer = StringBuffer();
    for (final code in normalized.codeUnits) {
      if (code >= 32 && code <= 126) {
        final char = String.fromCharCode(code);
        if (char == r'\' || char == '(' || char == ')') {
          buffer.write('\\$char');
        } else {
          buffer.write(char);
        }
      } else {
        buffer.write(' ');
      }
    }
    return buffer.toString();
  }

  ({Uint8List bytes, int pageCount}) build() {
    const linesPerPage = 44;
    final pages = <List<_PdfLine>>[];
    for (var i = 0; i < _lines.length; i += linesPerPage) {
      final end =
          (i + linesPerPage > _lines.length) ? _lines.length : i + linesPerPage;
      pages.add(_lines.sublist(i, end));
    }
    if (pages.isEmpty) {
      pages.add([const _PdfLine(text: 'Empty Document')]);
    }

    final pageCount = pages.length;
    // Object layout:
    // 1: Catalog
    // 2: Pages
    // 3: Font Helvetica
    // 4: Font Helvetica-Bold
    // 5..4+pageCount: Page objects
    // 5+pageCount..4+2*pageCount: Content stream objects
    final objects = <String>[];

    objects.add('1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');

    final kidsRefs = List.generate(
      pageCount,
      (i) => '${5 + i} 0 R',
    ).join(' ');
    objects.add(
      '2 0 obj\n<< /Type /Pages /Kids [$kidsRefs] /Count $pageCount >>\nendobj\n',
    );

    objects.add(
      '3 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
    );
    objects.add(
      '4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>\nendobj\n',
    );

    for (var i = 0; i < pageCount; i++) {
      final pageObjNum = 5 + i;
      final contentObjNum = 5 + pageCount + i;
      objects.add(
        '$pageObjNum 0 obj\n'
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
        '/Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> '
        '/Contents $contentObjNum 0 R >>\nendobj\n',
      );
    }

    for (var i = 0; i < pageCount; i++) {
      final contentObjNum = 5 + pageCount + i;
      final stream = StringBuffer();
      stream.writeln('BT');
      var y = 750;

      for (final line in pages[i]) {
        final safeText = _sanitizeAscii(line.text);
        if (safeText.isNotEmpty) {
          final font = (line.isTitle || line.isHeading) ? '/F2' : '/F1';
          final size = line.isTitle ? 15 : (line.isHeading ? 12 : 10);
          stream.writeln('$font $size Tf');
          stream.writeln('1 0 0 1 48 $y Tm');
          stream.writeln('($safeText) Tj');
        }
        y -= line.isTitle ? 22 : (line.isHeading ? 18 : 15);
      }

      stream.writeln('/F1 9 Tf');
      stream.writeln('1 0 0 1 48 30 Tm');
      stream.writeln('(Page ${i + 1} of $pageCount) Tj');
      stream.writeln('ET');

      final streamStr = stream.toString();
      final streamLen = utf8.encode(streamStr).length;
      objects.add(
        '$contentObjNum 0 obj\n'
        '<< /Length $streamLen >>\n'
        'stream\n$streamStr'
        'endstream\nendobj\n',
      );
    }

    final out = BytesBuilder();
    void writeAscii(String s) => out.add(latin1.encode(s));

    writeAscii('%PDF-1.4\n');
    final offsets = <int>[0];
    for (final obj in objects) {
      offsets.add(out.length);
      writeAscii(obj);
    }

    final xrefOffset = out.length;
    writeAscii('xref\n0 ${objects.length + 1}\n');
    writeAscii('0000000000 65535 f \n');
    for (var i = 1; i < offsets.length; i++) {
      final padded = offsets[i].toString().padLeft(10, '0');
      writeAscii('$padded 00000 n \n');
    }

    writeAscii(
      'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
      'startxref\n$xrefOffset\n%%EOF\n',
    );

    return (bytes: out.toBytes(), pageCount: pageCount);
  }
}

abstract final class RentalPdfExportService {
  static ExportReportResult generatePdf({
    required Set<ExportSectionType> sections,
    String propertyName = 'Green Meadow Apartment 4B',
    DateTime? referenceDate,
    List<RentPayment>? payments,
    List<MonthlyExpenseBreakdown>? expenseMonths,
    List<ChecklistItem>? checklistItems,
  }) {
    final now = referenceDate ?? DateTime.now();
    final builder = PdfDocumentBuilder();

    builder.addTitle('Rental Management Report - $propertyName');
    builder.addLine('Generated on: ${formatAgreementDate(now)}');
    builder.addLine(
      'Sections: ${sections.map((s) => s.label).join(', ')}',
    );
    builder.addBlankLine();

    if (sections.contains(ExportSectionType.rentalSummary)) {
      const content = RentalAgreementData.content;
      builder.addHeading('1. Rental Summary');
      builder.addLine('Standard Term: ${content.durationInfo.standardTerm}');
      builder.addLine('Lock-In Period: ${content.durationInfo.lockInPeriod}');
      builder.addLine('Notice Period: ${content.durationInfo.noticePeriod}');
      builder.addLine('Rent Escalation: ${content.durationInfo.escalationRate}');
      builder.addLine(
        'Key Clauses (${content.importantClauses.length}): ${content.importantClauses.map((c) => c.title).join(', ')}',
      );
      builder.addBlankLine();
    }

    if (sections.contains(ExportSectionType.paymentHistory)) {
      final paymentList =
          payments ?? PaymentReminderData.samplePayments(now);
      builder.addHeading('2. Payment History');
      builder.addLine(
        'Paid Total: ${formatPaymentAmount(paymentList.totalPaidAmount)} | Pending Total: ${formatPaymentAmount(paymentList.totalPendingAmount)}',
      );
      for (final p in paymentList) {
        builder.addLine(
          '- ${formatAgreementDate(p.dueDate)} | ${p.title} | ${formatPaymentAmount(p.amount)} | ${p.status.label} (${p.paymentMethod})',
        );
      }
      builder.addBlankLine();
    }

    if (sections.contains(ExportSectionType.expenseRecords)) {
      final months = expenseMonths ?? ExpenseAnalyticsData.sampleMonths();
      final summary = ExpenseAnalyticsSummary(months: months);
      builder.addHeading('3. Expense Records');
      builder.addLine(
        'Total Spent: ${formatPaymentAmount(summary.totalSpent)} | Utilities: ${formatPaymentAmount(summary.totalUtilities)} | Monthly Avg: ${formatPaymentAmount(summary.averageMonthlyExpense)}',
      );
      for (final m in months) {
        builder.addLine(
          '- ${formatCalendarMonth(m.month)}: Total ${formatPaymentAmount(m.totalExpense)} (Rent ${formatPaymentAmount(m.rent)}, Util ${formatPaymentAmount(m.utilities)}, Maint ${formatPaymentAmount(m.maintenance)})',
        );
      }
      builder.addBlankLine();
    }

    if (sections.contains(ExportSectionType.checklists)) {
      final items = checklistItems ?? AgreementChecklistData.defaultItems();
      builder.addHeading('4. Rental Agreement Checklist');
      builder.addLine(
        'Progress: ${items.completedCount}/${items.length} completed (Required: ${items.completedRequiredCount}/${items.requiredCount})',
      );
      for (final item in items) {
        final mark = item.isCompleted ? '[x]' : '[ ]';
        builder.addLine('$mark ${item.section.label}: ${item.title}');
      }
      builder.addBlankLine();
    }

    final built = builder.build();
    final safeSlug = propertyName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final fileName =
        '${safeSlug.isEmpty ? 'rental_report' : safeSlug}_export.pdf';

    return ExportReportResult(
      fileName: fileName,
      title: 'Rental Management Report - $propertyName',
      generatedAt: now,
      includedSections: Set<ExportSectionType>.from(sections),
      pdfBytes: built.bytes,
      pageCount: built.pageCount,
      previewLines: builder.previewLines,
    );
  }

  static Future<File> saveToDirectory(
    ExportReportResult result,
    Directory directory,
  ) async {
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    final file = File('${directory.path}${Platform.pathSeparator}${result.fileName}');
    return file.writeAsBytes(result.pdfBytes, flush: true);
  }
}
