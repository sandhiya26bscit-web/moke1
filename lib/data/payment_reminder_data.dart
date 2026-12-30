import '../models/payment_reminder.dart';

abstract final class PaymentReminderData {
  static List<RentPayment> samplePayments(DateTime referenceDate) {
    final year = referenceDate.year;
    final month = referenceDate.month;

    return [
      RentPayment(
        id: 'pay_prev_2',
        title: 'Monthly Rent',
        amount: 22000,
        dueDate: DateTime(year, month - 2, 5),
        paidDate: DateTime(year, month - 2, 4),
        status: PaymentStatus.paid,
        paymentMethod: 'UPI',
      ),
      RentPayment(
        id: 'pay_prev_1',
        title: 'Monthly Rent',
        amount: 22000,
        dueDate: DateTime(year, month - 1, 5),
        paidDate: DateTime(year, month - 1, 5),
        status: PaymentStatus.paid,
        paymentMethod: 'Bank Transfer',
      ),
      RentPayment(
        id: 'pay_current_maint',
        title: 'Maintenance Charge',
        amount: 2500,
        dueDate: DateTime(year, month, 15),
        status: PaymentStatus.pending,
        paymentMethod: 'UPI',
        reminderDaysBefore: 3,
      ),
      RentPayment(
        id: 'pay_next_1',
        title: 'Monthly Rent',
        amount: 22000,
        dueDate: DateTime(year, month + 1, 5),
        status: PaymentStatus.upcoming,
        paymentMethod: 'Bank Transfer',
        reminderDaysBefore: 5,
      ),
      RentPayment(
        id: 'pay_next_2',
        title: 'Monthly Rent',
        amount: 22000,
        dueDate: DateTime(year, month + 2, 5),
        status: PaymentStatus.upcoming,
        paymentMethod: 'Bank Transfer',
        reminderDaysBefore: 3,
      ),
    ];
  }
}
