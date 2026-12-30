enum RepairStatus {
  pending,
  inProgress,
  completed,
}

extension RepairStatusX on RepairStatus {
  String get label {
    switch (this) {
      case RepairStatus.pending:
        return 'Pending';
      case RepairStatus.inProgress:
        return 'In Progress';
      case RepairStatus.completed:
        return 'Completed';
    }
  }
}

enum RepairPaidBy {
  landlord,
  tenant,
  shared,
}

extension RepairPaidByX on RepairPaidBy {
  String get label {
    switch (this) {
      case RepairPaidBy.landlord:
        return 'Landlord';
      case RepairPaidBy.tenant:
        return 'Tenant';
      case RepairPaidBy.shared:
        return 'Shared';
    }
  }
}

String formatRepairExpense(double amount) {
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

class RepairRecord {
  const RepairRecord({
    required this.id,
    required this.problemTitle,
    required this.description,
    required this.area,
    required this.reportedDate,
    this.repairDate,
    required this.expenseAmount,
    required this.paidBy,
    required this.status,
    this.workSummary = '',
  });

  final String id;
  final String problemTitle;
  final String description;
  final String area;
  final DateTime reportedDate;
  final DateTime? repairDate;
  final double expenseAmount;
  final RepairPaidBy paidBy;
  final RepairStatus status;
  final String workSummary;

  RepairRecord copyWith({
    DateTime? repairDate,
    bool clearRepairDate = false,
    double? expenseAmount,
    RepairStatus? status,
    String? workSummary,
  }) {
    return RepairRecord(
      id: id,
      problemTitle: problemTitle,
      description: description,
      area: area,
      reportedDate: reportedDate,
      repairDate: clearRepairDate ? null : (repairDate ?? this.repairDate),
      expenseAmount: expenseAmount ?? this.expenseAmount,
      paidBy: paidBy,
      status: status ?? this.status,
      workSummary: workSummary ?? this.workSummary,
    );
  }
}

extension RepairRecordListX on List<RepairRecord> {
  double get totalExpenses =>
      fold(0, (sum, record) => sum + record.expenseAmount);

  double get completedExpenses => where(
        (record) => record.status == RepairStatus.completed,
      ).fold(0, (sum, record) => sum + record.expenseAmount);

  int get pendingCount =>
      where((record) => record.status == RepairStatus.pending).length;

  int get inProgressCount =>
      where((record) => record.status == RepairStatus.inProgress).length;

  int get completedCount =>
      where((record) => record.status == RepairStatus.completed).length;
}
