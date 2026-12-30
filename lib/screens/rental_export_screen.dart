import 'package:material_ui/material_ui.dart';

import '../models/rental_export.dart';
import '../services/pdf_export_service.dart';
import '../theme/app_theme.dart';

class RentalExportScreen extends StatefulWidget {
  const RentalExportScreen({
    super.key,
    this.referenceDate,
  });

  final DateTime? referenceDate;

  @override
  State<RentalExportScreen> createState() => _RentalExportScreenState();
}

class _RentalExportScreenState extends State<RentalExportScreen> {
  final TextEditingController _propertyController = TextEditingController(
    text: 'Green Meadow Apartment 4B',
  );
  final Set<ExportSectionType> _selectedSections = {
    ExportSectionType.rentalSummary,
    ExportSectionType.paymentHistory,
    ExportSectionType.expenseRecords,
    ExportSectionType.checklists,
  };
  ExportReportResult? _generatedReport;
  String? _validationError;

  @override
  void dispose() {
    _propertyController.dispose();
    super.dispose();
  }

  void _toggleSection(ExportSectionType section, bool selected) {
    setState(() {
      if (selected) {
        _selectedSections.add(section);
      } else {
        _selectedSections.remove(section);
      }
      _validationError = null;
    });
  }

  void _selectAll() {
    setState(() {
      _selectedSections.addAll(ExportSectionType.values);
      _validationError = null;
    });
  }

  void _clearAll() {
    setState(() {
      _selectedSections.clear();
    });
  }

  void _generatePdf() {
    if (_selectedSections.isEmpty) {
      setState(() {
        _validationError = 'Select at least one section to export.';
      });
      return;
    }

    final propertyName = _propertyController.text.trim().isEmpty
        ? 'Green Meadow Apartment 4B'
        : _propertyController.text.trim();

    final result = RentalPdfExportService.generatePdf(
      sections: _selectedSections,
      propertyName: propertyName,
      referenceDate: widget.referenceDate,
    );

    setState(() {
      _generatedReport = result;
      _validationError = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'PDF ready: ${result.fileName} (${result.pageCount} pages)',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final report = _generatedReport;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Rental Data'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Report Details',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AgreementColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('export_property_field'),
                    controller: _propertyController,
                    decoration: const InputDecoration(
                      labelText: 'Property / report title',
                      hintText: 'e.g. Green Meadow Apartment 4B',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Include Sections',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AgreementColors.primary,
                        ),
                      ),
                      Row(
                        children: [
                          TextButton(
                            key: const Key('export_select_all_button'),
                            onPressed: _selectAll,
                            child: const Text('Select All'),
                          ),
                          TextButton(
                            key: const Key('export_clear_all_button'),
                            onPressed: _clearAll,
                            child: const Text('Clear'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  for (final section in ExportSectionType.values)
                    CheckboxListTile(
                      key: Key('export_section_${section.name}'),
                      contentPadding: EdgeInsets.zero,
                      value: _selectedSections.contains(section),
                      onChanged: (v) => _toggleSection(section, v ?? false),
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: AgreementColors.accent,
                      title: Text(
                        section.label,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AgreementColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        section.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AgreementColors.textSecondary,
                        ),
                      ),
                    ),
                  if (_validationError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _validationError!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('generate_pdf_button'),
                      onPressed: _generatePdf,
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: const Text('Generate PDF Document'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (report != null) ...[
            const SizedBox(height: 14),
            Card(
              key: const Key('pdf_preview_card'),
              color: AgreementColors.accentSoft,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.description_outlined,
                          color: AgreementColors.accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            report.fileName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AgreementColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${report.pageCount} ${report.pageCount == 1 ? 'page' : 'pages'} • ${report.formattedSize} • ${report.includedSections.length} sections',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AgreementColors.accent,
                      ),
                    ),
                    const Divider(height: 18, color: AgreementColors.border),
                    const Text(
                      'PDF Content Preview',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AgreementColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AgreementColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AgreementColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: report.previewLines
                            .take(12)
                            .map(
                              (line) => Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: Text(
                                  line,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AgreementColors.textPrimary,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
