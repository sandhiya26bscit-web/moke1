enum TimelineEventType {
  agreement,
  payment,
  inspection,
  maintenance,
  activity,
}

extension TimelineEventTypeX on TimelineEventType {
  String get label {
    switch (this) {
      case TimelineEventType.agreement:
        return 'Agreement';
      case TimelineEventType.payment:
        return 'Payment';
      case TimelineEventType.inspection:
        return 'Inspection';
      case TimelineEventType.maintenance:
        return 'Maintenance';
      case TimelineEventType.activity:
        return 'Activity';
    }
  }
}

enum TimelineEventStatus {
  completed,
  upcoming,
  dueSoon,
}

extension TimelineEventStatusX on TimelineEventStatus {
  String get label {
    switch (this) {
      case TimelineEventStatus.completed:
        return 'Completed';
      case TimelineEventStatus.upcoming:
        return 'Upcoming';
      case TimelineEventStatus.dueSoon:
        return 'Due Soon';
    }
  }
}

class RentalTimelineEvent {
  const RentalTimelineEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.type,
    required this.status,
    this.referenceLabel = '',
  });

  final String id;
  final String title;
  final String description;
  final DateTime date;
  final TimelineEventType type;
  final TimelineEventStatus status;
  final String referenceLabel;

  RentalTimelineEvent copyWith({TimelineEventStatus? status}) {
    return RentalTimelineEvent(
      id: id,
      title: title,
      description: description,
      date: date,
      type: type,
      status: status ?? this.status,
      referenceLabel: referenceLabel,
    );
  }

  bool matchesQuery(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    return title.toLowerCase().contains(query) ||
        description.toLowerCase().contains(query) ||
        referenceLabel.toLowerCase().contains(query) ||
        type.label.toLowerCase().contains(query);
  }
}

extension RentalTimelineListX on List<RentalTimelineEvent> {
  List<RentalTimelineEvent> filterAndSort({
    TimelineEventType? type,
    String query = '',
  }) {
    final list = where((event) {
      if (type != null && event.type != type) return false;
      return event.matchesQuery(query);
    }).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  int get completedCount =>
      where((e) => e.status == TimelineEventStatus.completed).length;

  int get upcomingCount =>
      where((e) => e.status != TimelineEventStatus.completed).length;
}
