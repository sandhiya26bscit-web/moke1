enum DocumentCategory {
  agreementRenewal,
  insuranceRecord,
  identityVerification,
  permitAndPass,
}

extension DocumentCategoryX on DocumentCategory {
  String get label {
    switch (this) {
      case DocumentCategory.agreementRenewal:
        return 'Agreement Renewal';
      case DocumentCategory.insuranceRecord:
        return 'Insurance';
      case DocumentCategory.identityVerification:
        return 'ID & Verification';
      case DocumentCategory.permitAndPass:
        return 'Permits';
    }
  }
}

enum DocumentExpiryStatus {
  valid,
  expiringSoon,
  expired,
}

extension DocumentExpiryStatusX on DocumentExpiryStatus {
  String get label {
    switch (this) {
      case DocumentExpiryStatus.valid:
        return 'Valid';
      case DocumentExpiryStatus.expiringSoon:
        return 'Expiring Soon';
      case DocumentExpiryStatus.expired:
        return 'Expired';
    }
  }
}

class NotificationSettings {
  const NotificationSettings({
    this.pushAlertsEnabled = true,
    this.emailDigestEnabled = true,
    this.defaultLeadDays = 30,
  });

  final bool pushAlertsEnabled;
  final bool emailDigestEnabled;
  final int defaultLeadDays;

  NotificationSettings copyWith({
    bool? pushAlertsEnabled,
    bool? emailDigestEnabled,
    int? defaultLeadDays,
  }) {
    return NotificationSettings(
      pushAlertsEnabled: pushAlertsEnabled ?? this.pushAlertsEnabled,
      emailDigestEnabled: emailDigestEnabled ?? this.emailDigestEnabled,
      defaultLeadDays: defaultLeadDays ?? this.defaultLeadDays,
    );
  }
}

DateTime _onlyDate(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

class TrackedDocument {
  const TrackedDocument({
    required this.id,
    required this.title,
    required this.category,
    required this.referenceNumber,
    required this.issuedDate,
    required this.expiryDate,
    this.reminderDaysBefore = 30,
    this.reminderEnabled = true,
  });

  final String id;
  final String title;
  final DocumentCategory category;
  final String referenceNumber;
  final DateTime issuedDate;
  final DateTime expiryDate;
  final int reminderDaysBefore;
  final bool reminderEnabled;

  DateTime get reminderDate =>
      _onlyDate(expiryDate).subtract(Duration(days: reminderDaysBefore));

  int daysRemaining(DateTime referenceDate) {
    return _onlyDate(expiryDate).difference(_onlyDate(referenceDate)).inDays;
  }

  DocumentExpiryStatus statusAt(DateTime referenceDate) {
    final remaining = daysRemaining(referenceDate);
    if (remaining < 0) return DocumentExpiryStatus.expired;
    if (remaining <= reminderDaysBefore) {
      return DocumentExpiryStatus.expiringSoon;
    }
    return DocumentExpiryStatus.valid;
  }

  bool shouldNotify(DateTime referenceDate) {
    if (!reminderEnabled) return false;
    final remaining = daysRemaining(referenceDate);
    return remaining >= 0 && remaining <= reminderDaysBefore;
  }

  String remainingLabel(DateTime referenceDate) {
    final remaining = daysRemaining(referenceDate);
    if (remaining < 0) {
      final days = remaining.abs();
      return days == 1 ? 'Expired 1 day ago' : 'Expired $days days ago';
    }
    if (remaining == 0) return 'Expires today';
    if (remaining == 1) return '1 day left';
    return '$remaining days left';
  }

  TrackedDocument copyWith({
    int? reminderDaysBefore,
    bool? reminderEnabled,
  }) {
    return TrackedDocument(
      id: id,
      title: title,
      category: category,
      referenceNumber: referenceNumber,
      issuedDate: issuedDate,
      expiryDate: expiryDate,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }
}

extension TrackedDocumentListX on List<TrackedDocument> {
  int expiringSoonCount(DateTime ref) =>
      where((d) => d.statusAt(ref) == DocumentExpiryStatus.expiringSoon).length;

  int expiredCount(DateTime ref) =>
      where((d) => d.statusAt(ref) == DocumentExpiryStatus.expired).length;

  int dueNotificationsCount(DateTime ref) =>
      where((d) => d.shouldNotify(ref)).length;
}
