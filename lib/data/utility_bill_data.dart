import '../models/utility_bill.dart';

abstract final class UtilityBillData {
  static List<UtilityBill> sampleBills() {
    return [
      UtilityBill(
        id: 'bill_elec_dec',
        utilityType: UtilityType.electricity,
        providerName: 'BESCOM Power',
        amount: 2450,
        billingDate: DateTime(2026, 12, 1),
        dueDate: DateTime(2026, 12, 18),
        status: BillPaymentStatus.overdue,
        unitsOrPlan: '295 kWh',
      ),
      UtilityBill(
        id: 'bill_water_dec',
        utilityType: UtilityType.water,
        providerName: 'Metro Water Board',
        amount: 680,
        billingDate: DateTime(2026, 12, 3),
        dueDate: DateTime(2026, 12, 22),
        paidDate: DateTime(2026, 12, 19),
        status: BillPaymentStatus.paid,
        unitsOrPlan: '14 kL',
      ),
      UtilityBill(
        id: 'bill_net_dec',
        utilityType: UtilityType.internet,
        providerName: 'ACT Fibernet',
        amount: 1179,
        billingDate: DateTime(2026, 12, 5),
        dueDate: DateTime(2027, 1, 4),
        status: BillPaymentStatus.pending,
        unitsOrPlan: '300 Mbps Unlimited',
      ),
      UtilityBill(
        id: 'bill_gas_dec',
        utilityType: UtilityType.gas,
        providerName: 'Indane Piped Gas',
        amount: 840,
        billingDate: DateTime(2026, 12, 7),
        dueDate: DateTime(2026, 12, 28),
        paidDate: DateTime(2026, 12, 24),
        status: BillPaymentStatus.paid,
        unitsOrPlan: '18 SCM',
      ),
      UtilityBill(
        id: 'bill_elec_nov',
        utilityType: UtilityType.electricity,
        providerName: 'BESCOM Power',
        amount: 2180,
        billingDate: DateTime(2026, 11, 1),
        dueDate: DateTime(2026, 11, 18),
        paidDate: DateTime(2026, 11, 15),
        status: BillPaymentStatus.paid,
        unitsOrPlan: '262 kWh',
      ),
      UtilityBill(
        id: 'bill_net_nov',
        utilityType: UtilityType.internet,
        providerName: 'ACT Fibernet',
        amount: 1179,
        billingDate: DateTime(2026, 11, 5),
        dueDate: DateTime(2026, 11, 20),
        paidDate: DateTime(2026, 11, 17),
        status: BillPaymentStatus.paid,
        unitsOrPlan: '300 Mbps Unlimited',
      ),
    ];
  }
}
