enum PaymentStatus {
  upcoming,
  pending,
  paid,
}

extension PaymentStatusX on PaymentStatus {
  String get label {
    switch (this) {
      case PaymentStatus.upcoming:
        return 'Upcoming';
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.paid:
        return 'Paid';
    }
  }
}

const List<String> _fullMonthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String formatCalendarMonth(DateTime date) {
  return '${_fullMonthNames[date.month - 1]} ${date.year}';
}

String formatPaymentAmount(double amount) {
  final rounded = amount.round();
  final digits = rounded.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    buffer.write(digits[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buffer.write(',');
    }
  }
  return '₹$buffer';
}

bool isSameCalendarDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

class RentPayment {
  const RentPayment({
    required this.id,
    required this.title,
    required this.amount,
    required this.dueDate,
    this.paidDate,
    required this.status,
    this.paymentMethod = 'Bank Transfer',
    this.reminderDaysBefore = 3,
    this.reminderEnabled = true,
  });

  final String id;
  final String title;
  final double amount;
  final DateTime dueDate;
  final DateTime? paidDate;
  final PaymentStatus status;
  final String paymentMethod;
  final int reminderDaysBefore;
  final bool reminderEnabled;

  DateTime get reminderDate =>
      DateTime(dueDate.year, dueDate.month, dueDate.day)
          .subtract(Duration(days: reminderDaysBefore));

  RentPayment copyWith({
    DateTime? paidDate,
    bool clearPaidDate = false,
    PaymentStatus? status,
    int? reminderDaysBefore,
    bool? reminderEnabled,
  }) {
    return RentPayment(
      id: id,
      title: title,
      amount: amount,
      dueDate: dueDate,
      paidDate: clearPaidDate ? null : (paidDate ?? this.paidDate),
      status: status ?? this.status,
      paymentMethod: paymentMethod,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }
}

extension RentPaymentListX on List<RentPayment> {
  List<RentPayment> get upcomingPayments =>
      where((p) => p.status == PaymentStatus.upcoming).toList();

  List<RentPayment> get pendingPayments =>
      where((p) => p.status == PaymentStatus.pending).toList();

  List<RentPayment> get paidPayments =>
      where((p) => p.status == PaymentStatus.paid).toList();

  double get totalPendingAmount =>
      pendingPayments.fold(0, (sum, p) => sum + p.amount);

  double get totalPaidAmount =>
      paidPayments.fold(0, (sum, p) => sum + p.amount);

  List<RentPayment> paymentsOnDay(DateTime day) {
    return where((p) => isSameCalendarDay(p.dueDate, day)).toList();
  }

  List<RentPayment> paymentsInMonth(int year, int month) {
    return where(
      (p) => p.dueDate.year == year && p.dueDate.month == month,
    ).toList();
  }
}
