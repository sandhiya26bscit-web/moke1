enum EmergencySectionFilter {
  contacts,
  propertyInfo,
  safetyProcedures,
  supportResources,
}

extension EmergencySectionFilterX on EmergencySectionFilter {
  String get label {
    switch (this) {
      case EmergencySectionFilter.contacts:
        return 'Contacts';
      case EmergencySectionFilter.propertyInfo:
        return 'Property Info';
      case EmergencySectionFilter.safetyProcedures:
        return 'Safety';
      case EmergencySectionFilter.supportResources:
        return 'Resources';
    }
  }
}

class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.availability,
    this.isCritical = false,
  });

  final String id;
  final String name;
  final String role;
  final String phone;
  final String availability;
  final bool isCritical;
}

class PropertySafetyDetail {
  const PropertySafetyDetail({
    required this.id,
    required this.label,
    required this.value,
    this.notes = '',
  });

  final String id;
  final String label;
  final String value;
  final String notes;
}

class SafetyProcedure {
  const SafetyProcedure({
    required this.id,
    required this.title,
    required this.summary,
    required this.steps,
    this.isUrgent = true,
  });

  final String id;
  final String title;
  final String summary;
  final List<String> steps;
  final bool isUrgent;
}

class SupportResource {
  const SupportResource({
    required this.id,
    required this.title,
    required this.category,
    required this.contactOrReference,
    required this.description,
  });

  final String id;
  final String title;
  final String category;
  final String contactOrReference;
  final String description;
}

class TenantEmergencyInfo {
  const TenantEmergencyInfo({
    required this.propertyAddress,
    required this.contacts,
    required this.propertyDetails,
    required this.safetyProcedures,
    required this.supportResources,
  });

  final String propertyAddress;
  final List<EmergencyContact> contacts;
  final List<PropertySafetyDetail> propertyDetails;
  final List<SafetyProcedure> safetyProcedures;
  final List<SupportResource> supportResources;
}
