import 'dart:typed_data';

enum ExportSectionType {
  rentalSummary,
  paymentHistory,
  expenseRecords,
  checklists,
}

extension ExportSectionTypeX on ExportSectionType {
  String get label {
    switch (this) {
      case ExportSectionType.rentalSummary:
        return 'Rental Summary';
      case ExportSectionType.paymentHistory:
        return 'Payment History';
      case ExportSectionType.expenseRecords:
        return 'Expense Records';
      case ExportSectionType.checklists:
        return 'Checklists';
    }
  }

  String get description {
    switch (this) {
      case ExportSectionType.rentalSummary:
        return 'Property details, tenure terms, lock-in, notice, and key clauses';
      case ExportSectionType.paymentHistory:
        return 'Rent due dates, payment methods, paid records, and pending dues';
      case ExportSectionType.expenseRecords:
        return 'Monthly rent, utility costs, maintenance spend, and totals';
      case ExportSectionType.checklists:
        return 'Document verification, payment terms, signatures, and renewal items';
    }
  }
}

class ExportReportResult {
  const ExportReportResult({
    required this.fileName,
    required this.title,
    required this.generatedAt,
    required this.includedSections,
    required this.pdfBytes,
    required this.pageCount,
    required this.previewLines,
  });

  final String fileName;
  final String title;
  final DateTime generatedAt;
  final Set<ExportSectionType> includedSections;
  final Uint8List pdfBytes;
  final int pageCount;
  final List<String> previewLines;

  int get byteSize => pdfBytes.length;

  String get formattedSize {
    if (byteSize < 1024) return '$byteSize B';
    return '${(byteSize / 1024).toStringAsFixed(1)} KB';
  }
}
