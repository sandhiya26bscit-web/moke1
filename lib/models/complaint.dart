enum ComplaintCategory {
  plumbing,
  electrical,
  appliance,
  structural,
  security,
  other,
}

extension ComplaintCategoryX on ComplaintCategory {
  String get label {
    switch (this) {
      case ComplaintCategory.plumbing:
        return 'Plumbing';
      case ComplaintCategory.electrical:
        return 'Electrical';
      case ComplaintCategory.appliance:
        return 'Appliance';
      case ComplaintCategory.structural:
        return 'Structural';
      case ComplaintCategory.security:
        return 'Security';
      case ComplaintCategory.other:
        return 'Other';
    }
  }
}

enum ComplaintPriority {
  low,
  medium,
  high,
}

extension ComplaintPriorityX on ComplaintPriority {
  String get label {
    switch (this) {
      case ComplaintPriority.low:
        return 'Low';
      case ComplaintPriority.medium:
        return 'Medium';
      case ComplaintPriority.high:
        return 'High';
    }
  }
}

enum ComplaintStatus {
  open,
  inProgress,
  resolved,
  closed,
}

extension ComplaintStatusX on ComplaintStatus {
  String get label {
    switch (this) {
      case ComplaintStatus.open:
        return 'Open';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.resolved:
        return 'Resolved';
      case ComplaintStatus.closed:
        return 'Closed';
    }
  }
}

class ComplaintNote {
  const ComplaintNote({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String author;
  final String text;
  final DateTime createdAt;
}

class PropertyComplaint {
  const PropertyComplaint({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.location,
    required this.createdAt,
    required this.updatedAt,
    this.notes = const [],
  });

  final String id;
  final String title;
  final String description;
  final ComplaintCategory category;
  final ComplaintPriority priority;
  final ComplaintStatus status;
  final String location;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ComplaintNote> notes;

  PropertyComplaint copyWith({
    ComplaintStatus? status,
    DateTime? updatedAt,
    List<ComplaintNote>? notes,
  }) {
    return PropertyComplaint(
      id: id,
      title: title,
      description: description,
      category: category,
      priority: priority,
      status: status ?? this.status,
      location: location,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
    );
  }
}
