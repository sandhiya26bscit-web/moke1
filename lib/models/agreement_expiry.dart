enum AgreementStatus {
  active,
  expiringSoon,
  expired,
  renewed,
}

extension AgreementStatusX on AgreementStatus {
  String get label {
    switch (this) {
      case AgreementStatus.active:
        return 'Active';
      case AgreementStatus.expiringSoon:
        return 'Expiring Soon';
      case AgreementStatus.expired:
        return 'Expired';
      case AgreementStatus.renewed:
        return 'Renewed';
    }
  }
}

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatAgreementDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = _monthNames[date.month - 1];
  return '$day $month ${date.year}';
}

DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

class TrackedAgreement {
  const TrackedAgreement({
    required this.id,
    required this.propertyName,
    required this.tenantName,
    required this.startDate,
    required this.expiryDate,
    this.reminderDaysBefore = 30,
    this.reminderEnabled = true,
    this.isRenewed = false,
  });

  final String id;
  final String propertyName;
  final String tenantName;
  final DateTime startDate;
  final DateTime expiryDate;
  final int reminderDaysBefore;
  final bool reminderEnabled;
  final bool isRenewed;

  int get totalDurationDays {
    final days = _dateOnly(expiryDate).difference(_dateOnly(startDate)).inDays;
    return days < 1 ? 1 : days;
  }

  DateTime get reminderDate =>
      _dateOnly(expiryDate).subtract(Duration(days: reminderDaysBefore));

  int daysRemaining(DateTime referenceDate) {
    return _dateOnly(expiryDate).difference(_dateOnly(referenceDate)).inDays;
  }

  double elapsedProgress(DateTime referenceDate) {
    final elapsed =
        _dateOnly(referenceDate).difference(_dateOnly(startDate)).inDays;
    final ratio = elapsed / totalDurationDays;
    if (ratio < 0) return 0;
    if (ratio > 1) return 1;
    return ratio;
  }

  AgreementStatus statusAt(DateTime referenceDate) {
    if (isRenewed) return AgreementStatus.renewed;
    final remaining = daysRemaining(referenceDate);
    if (remaining < 0) return AgreementStatus.expired;
    if (remaining <= reminderDaysBefore) return AgreementStatus.expiringSoon;
    return AgreementStatus.active;
  }

  bool shouldShowReminder(DateTime referenceDate) {
    if (!reminderEnabled || isRenewed) return false;
    final remaining = daysRemaining(referenceDate);
    return remaining >= 0 && remaining <= reminderDaysBefore;
  }

  String remainingSummary(DateTime referenceDate) {
    if (isRenewed) return 'Renewed for next term';
    final remaining = daysRemaining(referenceDate);
    if (remaining < 0) {
      final overdue = remaining.abs();
      return overdue == 1 ? 'Expired 1 day ago' : 'Expired $overdue days ago';
    }
    if (remaining == 0) return 'Expires today';
    if (remaining == 1) return '1 day remaining';
    return '$remaining days remaining';
  }

  TrackedAgreement copyWith({
    String? id,
    String? propertyName,
    String? tenantName,
    DateTime? startDate,
    DateTime? expiryDate,
    int? reminderDaysBefore,
    bool? reminderEnabled,
    bool? isRenewed,
  }) {
    return TrackedAgreement(
      id: id ?? this.id,
      propertyName: propertyName ?? this.propertyName,
      tenantName: tenantName ?? this.tenantName,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      isRenewed: isRenewed ?? this.isRenewed,
    );
  }
}
