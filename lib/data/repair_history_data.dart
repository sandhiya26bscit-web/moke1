import '../models/repair_record.dart';

abstract final class RepairHistoryData {
  static List<RepairRecord> sampleRecords() {
    return [
      RepairRecord(
        id: 'rep_tap_washer',
        problemTitle: 'Washbasin cold tap drip',
        description:
            'Slow continuous leak from bathroom sink tap causing water waste.',
        area: 'Bathroom',
        reportedDate: DateTime(2026, 12, 26),
        expenseAmount: 650,
        paidBy: RepairPaidBy.landlord,
        status: RepairStatus.pending,
        workSummary: 'Awaiting plumber visit to replace tap washer.',
      ),
      RepairRecord(
        id: 'rep_cabinet_hinge',
        problemTitle: 'Overhead kitchen cabinet hinge',
        description: 'Top-left cabinet door misaligned and stiff to close.',
        area: 'Kitchen',
        reportedDate: DateTime(2026, 12, 20),
        repairDate: DateTime(2026, 12, 28),
        expenseAmount: 900,
        paidBy: RepairPaidBy.landlord,
        status: RepairStatus.inProgress,
        workSummary: 'Replacement soft-close hinge ordered; fitting scheduled.',
      ),
      RepairRecord(
        id: 'rep_balcony_led',
        problemTitle: 'Balcony LED driver replacement',
        description: 'Outdoor balcony light fixture flickered after sunset.',
        area: 'Balcony',
        reportedDate: DateTime(2026, 12, 10),
        repairDate: DateTime(2026, 12, 13),
        expenseAmount: 1200,
        paidBy: RepairPaidBy.landlord,
        status: RepairStatus.completed,
        workSummary: 'Replaced LED driver module and tested wiring insulation.',
      ),
      RepairRecord(
        id: 'rep_ac_service',
        problemTitle: 'Master bedroom AC servicing',
        description: 'Routine filter cleaning and gas pressure check.',
        area: 'Master Bedroom',
        reportedDate: DateTime(2026, 11, 18),
        repairDate: DateTime(2026, 11, 20),
        expenseAmount: 1500,
        paidBy: RepairPaidBy.tenant,
        status: RepairStatus.completed,
        workSummary: 'Cleaned indoor coil, washed filters, verified cooling.',
      ),
    ];
  }
}
