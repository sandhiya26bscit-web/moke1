enum AgreementCategory {
  importantClauses,
  tenantResponsibilities,
  durationAndRenewal,
  documentation,
}

extension AgreementCategoryX on AgreementCategory {
  String get label {
    switch (this) {
      case AgreementCategory.importantClauses:
        return 'Clauses';
      case AgreementCategory.tenantResponsibilities:
        return 'Responsibilities';
      case AgreementCategory.durationAndRenewal:
        return 'Duration';
      case AgreementCategory.documentation:
        return 'Documents';
    }
  }

  String get fullTitle {
    switch (this) {
      case AgreementCategory.importantClauses:
        return 'Important Clauses';
      case AgreementCategory.tenantResponsibilities:
        return 'Tenant Responsibilities';
      case AgreementCategory.durationAndRenewal:
        return 'Agreement Duration & Renewal';
      case AgreementCategory.documentation:
        return 'Required Documentation';
    }
  }
}

class AgreementItem {
  const AgreementItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.details,
    required this.category,
    this.isMandatory = true,
    this.keyPoints = const [],
  });

  final String id;
  final String title;
  final String summary;
  final String details;
  final AgreementCategory category;
  final bool isMandatory;
  final List<String> keyPoints;
}

class AgreementDurationInfo {
  const AgreementDurationInfo({
    required this.standardTerm,
    required this.lockInPeriod,
    required this.noticePeriod,
    required this.escalationRate,
    required this.renewalPolicy,
    required this.earlyTerminationSummary,
    required this.holdoverPolicy,
  });

  final String standardTerm;
  final String lockInPeriod;
  final String noticePeriod;
  final String escalationRate;
  final String renewalPolicy;
  final String earlyTerminationSummary;
  final String holdoverPolicy;
}

class RentalAgreementContent {
  const RentalAgreementContent({
    required this.title,
    required this.subtitle,
    required this.durationInfo,
    required this.importantClauses,
    required this.tenantResponsibilities,
    required this.durationTerms,
    required this.requiredDocuments,
    required this.disclaimer,
  });

  final String title;
  final String subtitle;
  final AgreementDurationInfo durationInfo;
  final List<AgreementItem> importantClauses;
  final List<AgreementItem> tenantResponsibilities;
  final List<AgreementItem> durationTerms;
  final List<AgreementItem> requiredDocuments;
  final String disclaimer;

  List<AgreementItem> get allItems => [
        ...importantClauses,
        ...tenantResponsibilities,
        ...durationTerms,
        ...requiredDocuments,
      ];
}
