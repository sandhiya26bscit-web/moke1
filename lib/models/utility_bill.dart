enum UtilityType {
  electricity,
  water,
  internet,
  gas,
}

extension UtilityTypeX on UtilityType {
  String get label {
    switch (this) {
      case UtilityType.electricity:
        return 'Electricity';
      case UtilityType.water:
        return 'Water';
      case UtilityType.internet:
        return 'Internet';
      case UtilityType.gas:
        return 'Gas';
    }
  }
}

enum BillPaymentStatus {
  pending,
  overdue,
  paid,
}

extension BillPaymentStatusX on BillPaymentStatus {
  String get label {
    switch (this) {
      case BillPaymentStatus.pending:
        return 'Pending';
      case BillPaymentStatus.overdue:
        return 'Overdue';
      case BillPaymentStatus.paid:
        return 'Paid';
    }
  }
}

class UtilityBill {
  const UtilityBill({
    required this.id,
    required this.utilityType,
    required this.providerName,
    required this.amount,
    required this.billingDate,
    required this.dueDate,
    this.paidDate,
    required this.status,
    this.unitsOrPlan = '',
  });

  final String id;
  final UtilityType utilityType;
  final String providerName;
  final double amount;
  final DateTime billingDate;
  final DateTime dueDate;
  final DateTime? paidDate;
  final BillPaymentStatus status;
  final String unitsOrPlan;

  DateTime get billingMonth => DateTime(billingDate.year, billingDate.month, 1);

  UtilityBill copyWith({
    DateTime? paidDate,
    bool clearPaidDate = false,
    BillPaymentStatus? status,
  }) {
    return UtilityBill(
      id: id,
      utilityType: utilityType,
      providerName: providerName,
      amount: amount,
      billingDate: billingDate,
      dueDate: dueDate,
      paidDate: clearPaidDate ? null : (paidDate ?? this.paidDate),
      status: status ?? this.status,
      unitsOrPlan: unitsOrPlan,
    );
  }
}

extension UtilityBillListX on List<UtilityBill> {
  double get totalAmount => fold(0, (sum, bill) => sum + bill.amount);

  double get paidAmount => where(
        (bill) => bill.status == BillPaymentStatus.paid,
      ).fold(0, (sum, bill) => sum + bill.amount);

  double get unpaidAmount => where(
        (bill) => bill.status != BillPaymentStatus.paid,
      ).fold(0, (sum, bill) => sum + bill.amount);

  int get pendingCount =>
      where((bill) => bill.status == BillPaymentStatus.pending).length;

  int get overdueCount =>
      where((bill) => bill.status == BillPaymentStatus.overdue).length;

  int get paidCount =>
      where((bill) => bill.status == BillPaymentStatus.paid).length;

  Map<DateTime, List<UtilityBill>> groupedByMonth() {
    final sorted = List<UtilityBill>.from(this)
      ..sort((a, b) => b.billingDate.compareTo(a.billingDate));
    final map = <DateTime, List<UtilityBill>>{};
    for (final bill in sorted) {
      map.putIfAbsent(bill.billingMonth, () => []).add(bill);
    }
    return map;
  }
}
