import '../models/rental_timeline.dart';

abstract final class RentalTimelineData {
  static List<RentalTimelineEvent> sampleEvents(DateTime referenceDate) {
    final today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );

    return [
      RentalTimelineEvent(
        id: 'tl_lease_expiry',
        title: '11-Month Lease Expiry',
        description:
            'Agreement term ends unless renewed or extended via signed addendum.',
        date: today.add(const Duration(days: 45)),
        type: TimelineEventType.agreement,
        status: TimelineEventStatus.upcoming,
        referenceLabel: 'Green Meadow 4B',
      ),
      RentalTimelineEvent(
        id: 'tl_rent_due_jan',
        title: 'Monthly Rent Due',
        description: 'Monthly rent installment of ₹22,000 via bank transfer.',
        date: today.add(const Duration(days: 6)),
        type: TimelineEventType.payment,
        status: TimelineEventStatus.dueSoon,
        referenceLabel: '₹22,000',
      ),
      RentalTimelineEvent(
        id: 'tl_tap_repair',
        title: 'Bathroom Tap Washer Replacement',
        description:
            'Scheduled plumber visit to fix washbasin cold water tap drip.',
        date: today.add(const Duration(days: 2)),
        type: TimelineEventType.maintenance,
        status: TimelineEventStatus.dueSoon,
        referenceLabel: 'Work Order #104',
      ),
      RentalTimelineEvent(
        id: 'tl_move_in_inspection',
        title: 'Joint Move-In Inspection Completed',
        description:
            'Recorded 4 rooms, 9 furniture items, and 5 photographic records.',
        date: today.subtract(const Duration(days: 2)),
        type: TimelineEventType.inspection,
        status: TimelineEventStatus.completed,
        referenceLabel: 'Signed Checklist',
      ),
      RentalTimelineEvent(
        id: 'tl_key_handover',
        title: 'Keys & Access Cards Handover',
        description:
            'Received 2 main door sets, 1 mailbox key, and 2 gate fobs.',
        date: today.subtract(const Duration(days: 3)),
        type: TimelineEventType.activity,
        status: TimelineEventStatus.completed,
        referenceLabel: 'Move-In Pack',
      ),
      RentalTimelineEvent(
        id: 'tl_agreement_signed',
        title: 'Rental Agreement Executed',
        description:
            'Signed 11-month agreement on e-stamp paper with two witnesses.',
        date: today.subtract(const Duration(days: 10)),
        type: TimelineEventType.agreement,
        status: TimelineEventStatus.completed,
        referenceLabel: 'E-Stamp #8821',
      ),
    ];
  }
}
