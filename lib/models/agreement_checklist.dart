enum ChecklistSection {
  documentVerification,
  paymentConditions,
  importantClauses,
  signatures,
  renewalDetails,
}

extension ChecklistSectionX on ChecklistSection {
  String get label {
    switch (this) {
      case ChecklistSection.documentVerification:
        return 'Document Verification';
      case ChecklistSection.paymentConditions:
        return 'Payment Conditions';
      case ChecklistSection.importantClauses:
        return 'Important Clauses';
      case ChecklistSection.signatures:
        return 'Signatures';
      case ChecklistSection.renewalDetails:
        return 'Renewal Details';
    }
  }
}

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    required this.description,
    required this.section,
    this.isRequired = true,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final ChecklistSection section;
  final bool isRequired;
  final bool isCompleted;

  ChecklistItem copyWith({bool? isCompleted}) {
    return ChecklistItem(
      id: id,
      title: title,
      description: description,
      section: section,
      isRequired: isRequired,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

extension ChecklistItemListX on List<ChecklistItem> {
  int get completedCount => where((item) => item.isCompleted).length;

  int get requiredCount => where((item) => item.isRequired).length;

  int get completedRequiredCount =>
      where((item) => item.isRequired && item.isCompleted).length;

  double get progress => isEmpty ? 0 : completedCount / length;

  bool get isReadyToFinalize =>
      requiredCount > 0 && completedRequiredCount == requiredCount;

  List<ChecklistItem> forSection(ChecklistSection section) {
    return where((item) => item.section == section).toList();
  }
}
